# Inventario de desviaciones y fallos preexistentes — F7-01

Este inventario consolida todas las desviaciones y fallos conocidos sobre la
base real (commit `19dc2b3`, origen `origin/main`). Cada entrada está
asignada a **F7-02** (conformidad del lenguaje, recursos y diagnósticos) o a
**F7-03** (conformidad del mundo, ciclo de turnos y aplicación). Ninguna se
oculta ni se borra por preexistir.

## Origen de las entradas

- `examples/README.md` · sección "## Desviaciones frente al enunciado"
- `docs/ambiguedades.md` · A1–A16 (decisiones tomadas, pendientes de confirmar)
- Puertas de F7-01: `cargo test --workspace`, `cargo clippy ...`, `cargo fmt ...`, smoke
- Lectura directa de fuentes del núcleo (`crates/instinct-core/src/`)

## Desviaciones documentadas frente al enunciado (docs/instinct.md)

| ID | Requisito (sección) | Qué dice el enunciado | Qué hace la implementación actual | Gravedad | Dueño | Justificación / nota |
|----|---------------------|-----------------------|-----------------------------------|----------|-------|----------------------|
| D-01 | §2.4 `wait` / AC8 (S07) | `wait(3)` "actúa en el 3" | `say("despierto")` se etiqueta `[tick 3]` durante la transición a tick 4; semántica de `wait` (duerme n-1, actúa en el n-ésimo) respestada | Baja | F7-03 | Documentado en examples/README.md; el kernel no se modifica en F7. Pasos reproducibles: S07 de examples/README.md, `--seed 1`, prueba `cli_bank::movement::wait_sleeps_two_turns`; escenario repetible por semilla. Cerrado con decisión explícita (baja severidad). |
| D-02 | §2.4 `say` / AC8 (S44) | Pacer dice "paso" en el mismo tick que avanza | `move` consume el turno y `say` se ejecuta en el turno siguiente | Baja | F7-03 | Documentado en examples/README.md; el kernel no se modifica en F7. Pasos reproducibles: S44 de examples/README.md, `--seed 1`, pruebas `cli_bank::roars::say_does_not_consume_turn` y `cli_bank::turns::pacer_one_action_per_turn`; escenario repetible por semilla. Cerrado con decisión explícita (baja severidad). |
| D-03 | §3.3 mapa con carácter desconocido (S53) | "el mapa se rechaza" con mensaje del char y la línea | El mapa `unknown_char.map` se conserva; la casilla `X` se resuelve al primer terreno; el diagnóstico se emite una sola vez al cargar (F7-02 eliminó el duplicado en `World::from_map`); Q-03 sigue abierta: ¿"se rechaza" = abortar carga o descartar casilla? Sin respuesta humana, no se inventa el contrato | Media | F7-02 | Corregido el duplicado inequívoco; el contrato de "rechazar" queda como pregunta humana Q-03 |

## Fallos preexistentes de las puertas globales (estado en la base real)

| ID | Puerta | Comando | Resultado (salida real, rama `feat/f7-01-linea-base-matriz`) | Dueño | Nota |
|----|--------|---------|-------------------------------------------------------------|-------|------|
| P-01 | `cargo test --workspace` | todas las suites | **exit 0**; 463 tests pasan, 0 fallados, 0 ignorados; 36 suites/binarios (instinct-core, instinct-cli, instinct-gui). Todas las suites reportan `test result: ok`. | — | Base verde; ningún fallo preexistente |
| P-02 | `cargo clippy --workspace --all-targets -- -D warnings` | todas las crates | **exit 0**; sin advertencias. Última línea: `Finished dev profile [unoptimized + debuginfo] target(s)`. | — | Base verde |
| P-03 | `cargo fmt --all --check` | todo el workspace | **exit 0**; sin diferencias de formato (salida vacía). | — | Véase nota de fmt más abajo |
| P-04 | smoke (`run --root examples --map "Plain with rocks" --place Dwarf@1,1 --ticks 5`) | CLI | **exit 0**; pinta ticks 0..5 con el enano en (1,1) sobre el mapa `Plain with rocks` (salida completa en `/tmp/opencode/smoke.log` de la sesión de corrección). | — | Base verde |

**Nota sobre fmt (P-03):** `examples/README.md:1702` cita un fallo preexistente de fmt en `crates/instinct-gui/src/ui/mod.rs` (447 líneas). La medición real en esta rama da **exit 0, limpio**: `cargo fmt --all --check` no reporta diferencias en ningún archivo, incluido `ui/mod.rs`. Ese fallo preexistente **no es reproducible** aquí (o ya fue corregido en una rama anterior); la afirmación de `examples/README.md:1702` es por tanto inexacta frente al estado real y se mantiene citada solo como referencia histórica, no como estado vigente.

**Conclusión:** en la base real no hay fallos preexistentes en las puertas globales. Las desviaciones D-01..D-03 son de comportamiento documentado, no fallos de puerta.

## Ambigüedades sin contrato (pregunta humana explícita)

| ID | Tema (ambigüedad) | Decisión tomada en la implementación | Alternativa considerada | Confirmar con |
|----|-------------------|--------------------------------------|-------------------------|---------------|
| Q-01 | A1 — Orden de lectura dentro de una carpeta | Alfabético; define cuál es el "primer terreno" | Fecha de modificación | Profesores |
| Q-02 | A15 — Empate en "más cercano" a misma distancia | Primero del recorrido fijo (id ascendente / filas-columnas ascendentes) | Orden aleatorio o por semilla | Profesores |
| Q-03 | S53 / 3.3 — Mapa con carácter desconocido | Conserva el mapa, descarta la casilla inválida, diagnóstico una vez al cargar | Rechazar/abortar la carga del mapa | Profesores |

## Asignación funcional a los issues hermanos

| Entrada | Dueño | Bloque del issue hermano |
|---------|-------|--------------------------|
| D-01 (`wait` etiquetado) | F7-03 | Ciclo de turnos (sección 3) |
| D-02 (`say` no consume turno junto a movimiento) | F7-03 | Ciclo de turnos (sección 3) |
| D-03 (mapa char desconocido) | F7-02 | Recursos y diagnósticos (sección 2) |
| Q-01, Q-02, Q-03 (ambigüedades) | F7-02 / F7-03 | Pendiente de respuesta humana; no se inventa contrato |

## Criterios de salida aplicables a este inventario

- Cada desviación queda asignada a F7-02 o F7-03 (hecho arriba).
- Cada ambigüedad sin contrato queda como pregunta humana explícita (Q-01..Q-03).
- Ninguna desviación se corrige en F7-01; solo se registra y asigna.
