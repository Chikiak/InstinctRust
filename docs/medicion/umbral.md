# Umbral de rendimiento — propuesta F7-01 (pendiente de aprobación humana)

Este documento **propone** un umbral de rendimiento para InstinctRust. No es un
criterio aceptado todavía: queda pendiente de validación humana.

## Mediciones reales (línea base F7-01, rama `feat/f7-01-linea-base-matriz`)

Banco `docs/medicion/medir.sh`, binario `release`, semilla fija `--seed 7`,
3 repeticiones por escenario, dos ejecuciones consecutivas (ambas consistentes).

### Escenario de estrés: 100x100, 24 criaturas, 500 ticks

| Métrica | Ejecución 1 | Ejecución 2 (commiteada en TSV) |
|---------|-------------|---------------------------------|
| `t_mean_ns` | 129 413 136 | 136 268 238 |
| `t_p50_ns` | 125 762 167 | 141 440 828 |
| `t_p90_ns` | 136 737 203 | 142 259 770 |
| `tps_approx` | 3 863 | 3 669 |
| `m_mean_kB` | 3 280 | 3 274 |
| `exit_code` | 0 | 0 |

Tiempo por tick (estrés): ~0,26–0,27 ms/tick (136 ms / 500 ticks en la ejecución 2).

### Ejemplos del anexo (mapa Arena 9x9, 300 ticks, 1 criatura)

| Escenario | `t_mean_ns` (ejec. 2) | ms/tick | `exit_code` |
|-----------|----------------------|---------|-------------|
| anexo-uruk-300t | 6 297 916 | ~0,021 | 0 |
| anexo-hobbit-300t | 7 835 257 | ~0,026 | 0 |
| anexo-ent-300t | 7 309 449 | ~0,024 | 0 |
| anexo-dwarf-300t | 10 180 704 | ~0,034 | 0 |
| mixed-multiespecie-300t | 7 855 224 | ~0,026 | 0 |

Memoria pico en ejemplos: ~2,8–2,9 MB. Salida de entorno: `docs/medicion/README.md`.

## Referencia: velocidad máxima del control de tiempo de la GUI

`crates/instinct-gui/src/app/time.rs` define exactamente tres velocidades
(`Speed::T2`, `Speed::T10`, `Speed::T30`) = **2 / 10 / 30 ticks por segundo**.
La velocidad máxima es **30 tps**, con un intervalo de **33 ms por tick**
(`ms_per_tick() = 33`). El módulo `TimeControl` es puro y headless
(sin eframe/egui), testeable sin ventana; estos valores se leen del código,
no de un bucle gráfico ejecutado.

## Umbral propuesto

| Criterio | Umbral propuesto | Justificación |
|----------|------------------|---------------|
| Tiempo por tick, escenario de estrés | ≤ **3,3 ms/tick** | La GUI corre como máximo a 30 tps (33 ms/tick de presupuesto). Exigir ≤ 3,3 ms/tick da un margen de **10×** para que la simulación nunca sea el cuello de botella al ritmo máximo de la GUI, con holgura para crecimiento de mapa/criaturas. |
| Throughput equivalente, estrés | ≥ **300 tps** | 3,3 ms/tick ≙ ~303 tps. Se redondea a ≥ 300 tps para umbral entero. |
| Memoria pico, estrés | ≤ **8 MB** | Medido ~3,3 MB; 8 MB da margen >2×. |
| Ejemplos del anexo (300 ticks) | ≤ **1 ms/tick** cada uno | Medido ~0,02–0,03 ms/tick; 1 ms/tick es margen >30×. |

## Resultado de la línea base frente al umbral propuesto

| Escenario | ms/tick medido | Umbral | ¿Cumple? |
|-----------|----------------|--------|----------|
| estrés-100x100-24c-500t | ~0,27 | ≤ 3,3 | **Sí** (~12× por debajo) |
| anexo-* / mixed (300 ticks) | ~0,02–0,03 | ≤ 1 | **Sí** (~40–50× por debajo) |

La línea base cumple el umbral propuesto con amplio margen en todos los escenarios.

## Estado

**PROPUESTA PENDIENTE DE APROBACIÓN HUMANA.** Este umbral no se aplica como
criterio de aceptación hasta que una persona lo revise y apruebe. Si se ajusta,
actualizar este documento y el umbral de la puerta de rendimiento correspondiente.
