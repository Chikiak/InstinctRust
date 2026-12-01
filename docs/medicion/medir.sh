#!/bin/bash
# medir.sh — Banco de medición de rendimiento de InstinctRust (F7-01).
#
# Ejecuta cada escenario N repeticiones con el binario release de instinct-cli,
# mide tiempo total (wall-clock, nanosegundos vía date +%s%N) y memoria pico
# (VmHWM de /proc/<pid>/status, kB), e imprime estadísticas (media, mín, máx,
# p50, p90) por escenario.
#
# Uso:
#   ./medir.sh [reps]          # reps por defecto 3
#
# Todos los escenarios usan semilla fija (--seed 7) y no dependen de datos
# fuera del repositorio. El escenario de estrés construye un root temporal a
# partir de examples/ más un mapa grande (docs/medicion/mapas/arena100.map),
# sin modificar el banco de referencia examples/.
set -u

cd "$(dirname "$0")/../.."   # raíz del worktree (wt-f7-01): docs/medicion/../..
REPS="${1:-3}"
BIN="$(pwd)/target/release/instinct-cli"
OUT="docs/medicion/resultados/resultados-crudos.tsv"
mkdir -p docs/medicion/resultados

# ----- helpers -----
now_ns() { date +%s%N; }

peak_memory_kb() {
  local pid="$1" peak=0 vmhwm
  while kill -0 "$pid" 2>/dev/null; do
    if [ -r "/proc/$pid/status" ]; then
      vmhwm=$(awk '/^VmHWM:/{print $2}' "/proc/$pid/status" 2>/dev/null)
      if [ -n "$vmhwm" ] && [ "$vmhwm" -gt "$peak" ] 2>/dev/null; then
        peak="$vmhwm"
      fi
    fi
  done
  echo "$peak"
}

run_cmd() {
  local start end pid peak ec
  start=$(now_ns)
  "$@" >/tmp/medir-stdout.log 2>/tmp/medir-stderr.log &
  pid=$!
  peak=$(peak_memory_kb "$pid")
  wait "$pid"
  ec=$?
  end=$(now_ns)
  echo "$((end - start)) $peak $ec"
}

stats() {
  local n=$#
  if [ "$n" -eq 0 ]; then echo "0 0 0 0 0"; return; fi
  local sorted sum=0 v
  sorted=$(printf '%s\n' "$@" | sort -n)
  for v in $sorted; do sum=$((sum + v)); done
  local mean=$((sum / n))
  local min
  min=$(printf '%s\n' "$sorted" | head -1)
  local max
  max=$(printf '%s\n' "$sorted" | tail -1)
  local p50_idx=$(( (50 * n + 99) / 100 - 1 ))
  local p90_idx=$(( (90 * n + 99) / 100 - 1 ))
  [ "$p50_idx" -lt 0 ] && p50_idx=0
  [ "$p90_idx" -lt 0 ] && p90_idx=0
  [ "$p50_idx" -ge "$n" ] && p50_idx=$((n - 1))
  [ "$p90_idx" -ge "$n" ] && p90_idx=$((n - 1))
  local p50 p90
  p50=$(printf '%s\n' "$sorted" | sed -n "$((p50_idx + 1))p")
  p90=$(printf '%s\n' "$sorted" | sed -n "$((p90_idx + 1))p")
  echo "$mean $min $max $p50 $p90"
}

# scenario <nombre> <root> <mapa> <ticks> <places...>
# places: "Especie@x,y"
scenario() {
  local name="$1" root="$2" map="$3" ticks="$4"; shift 4
  local places=("$@")
  local cmd=("$BIN" "run" "--root" "$root" "--map" "$map" "--seed" "7" "--ticks" "$ticks" "--every" "1")
  for p in "${places[@]}"; do cmd+=("--place" "$p"); done

  echo ">>> $name : root=$root map=$map --ticks $ticks places=${places[*]} (reps=$REPS)" >&2
  local times=() mems=() ec=0
  local i
  for ((i=1; i<=REPS; i++)); do
    local res t m c
    res=$(run_cmd "${cmd[@]}")
    t=$(printf '%s' "$res" | cut -d' ' -f1)
    m=$(printf '%s' "$res" | cut -d' ' -f2)
    c=$(printf '%s' "$res" | cut -d' ' -f3)
    times+=("$t"); mems+=("$m")
    [ "$c" != "0" ] && ec=1
    echo "    rep $i: t=${t}ns mem=${m}kB exit=$c" >&2
  done

  local ts ms
  ts=$(stats "${times[@]}")
  ms=$(stats "${mems[@]}")
  local t_mean t_min t_max t_p50 t_p90
  read -r t_mean t_min t_max t_p50 t_p90 <<< "$ts"
  local m_mean m_min m_max m_p50 m_p90
  read -r m_mean m_min m_max m_p50 m_p90 <<< "$ms"
  local tps=0
  if [ "$t_mean" -gt 0 ]; then tps=$(( ticks * 1000000000 / t_mean )); fi

  printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
    "$name" "$map" "$ticks" "${places[*]}" "$REPS" \
    "$t_mean" "$t_min" "$t_max" "$t_p50" "$t_p90" "$tps" \
    "$m_mean" "$m_min" "$m_max" "$m_p50" "$m_p90" \
    "$ec" >> "$OUT"
}

# ----- cabecera -----
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' \
  "scenario" "map" "ticks" "places" "reps" \
  "t_mean_ns" "t_min_ns" "t_max_ns" "t_p50_ns" "t_p90_ns" "tps_approx" \
  "m_mean_kB" "m_min_kB" "m_max_kB" "m_p50_kB" "m_p90_kB" \
  "exit_code" > "$OUT"

# ----- escenarios de línea base -----
# 1. Estrés: mapa grande 100x100, muchas criaturas, 500 ticks.
#    Root temporal = examples/ + mapa grande (no toca examples/).
STRESS_ROOT=$(mktemp -d)
cp -r examples "$STRESS_ROOT/examples"
cp docs/medicion/mapas/arena100.map "$STRESS_ROOT/examples/maps/arena100.map"
# el mapa lleva cabecera "Stress100"
scenario "estres-100x100-24c-500t" "$STRESS_ROOT/examples" "Stress100" 500 \
  Dwarf@10,10 Dwarf@20,80 Dwarf@80,20 Dwarf@90,90 \
  Hobbit@50,50 Ent@30,70 Uruk@70,30 \
  Dwarf@15,60 Hobbit@60,15 Ent@85,10 Uruk@10,85 \
  Dwarf@40,40 Hobbit@40,60 Ent@60,40 Uruk@60,60 \
  Dwarf@25,25 Hobbit@25,75 Ent@75,25 Uruk@75,75
rm -rf "$STRESS_ROOT"

# 2. Ejemplos del anexo (arena 9x9), 300 ticks cada uno
scenario "anexo-uruk-300t" "examples" "Arena" 300 Uruk@2,2
scenario "anexo-hobbit-300t" "examples" "Arena" 300 Hobbit@2,2
scenario "anexo-ent-300t" "examples" "Arena" 300 Ent@2,2
scenario "anexo-dwarf-300t" "examples" "Arena" 300 Dwarf@1,1

# 3. Mapa mixto con varias especies, 300 ticks
scenario "mixed-multiespecie-300t" "examples" "Mixed" 300 \
  Scout@2,2 Companion@5,5 Stranger@7,7 Myope@5,4

echo "=== RESULTADOS CRUDOS ==="
cat "$OUT"
