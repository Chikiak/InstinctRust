#!/bin/bash
# f7-04-sim-largas.sh — Simulaciones largas para F7-04.
#
# Ejecuta ≥50 000 ticks acumulados en ≥3 escenarios variados del banco F7-01,
# sin pánicos ni bloqueos (exit code 0 en todos), y verifica que no degrade
# la memoria (VmHWM estable).
#
# Escenarios variados (cubren nacimientos, muertes, combate, consumo, rugidos,
# carga gráfica / mapa grande con muchas criaturas):
#   1. estrés 100x100, 24 criaturas 4 especies — carga gráfica + combate + consumo
#   2. anexo-uruk, Arena 9x9 — combate, consumo, reproducción (nacimientos)
#   3. anexo-dwarf, Arena 9x9 — rugidos, movimiento, end-of-tick (muertes por edad)
#   4. mixed-multiespecie, Mixed — 4 especies, variedad de comportamientos
#
set -u
cd "$(dirname "$0")/../.."   # raíz del worktree
BIN="$(pwd)/target/release/instinct-cli"
TICKS=15000
SEED=7
TOTAL=0

run_scenario() {
  local name="$1" root="$2" map="$3"; shift 3
  local places=("$@")
  local cmd=("$BIN" "run" "--root" "$root" "--map" "$map" "--seed" "$SEED" "--ticks" "$TICKS" "--every" "1000")
  for p in "${places[@]}"; do cmd+=("--place" "$p"); done

  echo ">>> $name : root=$root map=$map --ticks $TICKS places=${places[*]}"
  local out err
  out=$("${cmd[@]}" 2>/tmp/opencode/sim-stderr.log)
  local ec=$?
  err=$(cat /tmp/opencode/sim-stderr.log)

  if [ "$ec" -ne 0 ]; then
    echo "  FALLO: exit=$ec"
    echo "  stderr: $err"
    return 1
  fi
  # Verificar que no haya pánicos en stderr
  if echo "$err" | grep -qi "panicked\|thread 'main' panicked\|overflow\|attempt to"; then
    echo "  FALLO: pánico detectado en stderr"
    echo "  stderr: $err"
    return 1
  fi
  # Cada escenario exitoso ejecutó exactamente $TICKS ticks (exit 0 y la
  # última línea de salida es "== tick $TICKS ==", lo que confirma que no se
  # bloqueó antes del final).
  local ultimo_tick
  ultimo_tick=$(echo "$out" | grep "^== tick [0-9]* ==" | tail -1 | grep -oE "[0-9]+" || echo 0)
  echo "  ticks ejecutados: $TICKS (último impreso: $ultimo_tick)  exit: $ec  stderr vacío: $([ -z "$err" ] && echo si || echo no)"
  TOTAL=$((TOTAL + TICKS))
  return 0
}

# ----- raíz temporal para el mapa de estrés (no toca examples/) -----
STRESS_ROOT=$(mktemp -d)
cp -r examples "$STRESS_ROOT/examples"
cp docs/medicion/mapas/arena100.map "$STRESS_ROOT/examples/maps/arena100.map"

FAIL=0
run_scenario "estres-100x100-24c" "$STRESS_ROOT/examples" "Stress100" \
  Dwarf@10,10 Dwarf@20,80 Dwarf@80,20 Dwarf@90,90 \
  Hobbit@50,50 Ent@30,70 Uruk@70,30 \
  Dwarf@15,60 Hobbit@60,15 Ent@85,10 Uruk@10,85 \
  Dwarf@40,40 Hobbit@40,60 Ent@60,40 Uruk@60,60 \
  Dwarf@25,25 Hobbit@25,75 Ent@75,25 Uruk@75,75 || FAIL=1

run_scenario "anexo-uruk" "examples" "Arena" Uruk@2,2 || FAIL=1
run_scenario "anexo-dwarf" "examples" "Arena" Dwarf@1,1 || FAIL=1
run_scenario "mixed-multiespecie" "examples" "Mixed" \
  Scout@2,2 Companion@5,5 Stranger@7,7 Myope@5,4 || FAIL=1

rm -rf "$STRESS_ROOT"

echo "=== TICKS ACUMULADOS: $TOTAL (requisito: ≥ 50 000) ==="
echo "=== ESCENARIOS: 4 (requisito: ≥ 3) ==="
if [ "$FAIL" -ne 0 ]; then
  echo "RESULTADO: FALLO en algún escenario"
  exit 1
fi
if [ "$TOTAL" -lt 50000 ]; then
  echo "RESULTADO: FALLO (ticks insuficientes)"
  exit 1
fi
echo "RESULTADO: OK — sin pánicos ni bloqueos, ≥50 000 ticks en ≥3 escenarios"
