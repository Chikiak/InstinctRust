# Banco de medición — docs/medicion/ (F7-01)

Este directorio contiene el banco de medición de rendimiento de InstinctRust y
sus resultados crudos.

## Archivos

- `medir.sh`: arnés de medición. Ejecuta cada escenario `N` repeticiones con el
  binario `release` de `instinct-cli`, mide tiempo total (wall-clock) y memoria
  pico (VmHWM de `/proc/<pid>/status`), e imprime estadísticas (media, mín,
  máx, p50, p90) por escenario.
- `resultados/resultados-crudos.tsv`: TSV con los resultados del banco.
- `mapas/arena100.map`: mapa de estrés 100x100 usado por el escenario
  `estres-100x100-24c-500t` (copia a un `root` temporal; no toca `examples/`).
- `umbral.md`: propuesta de umbral de rendimiento (pendiente de validación
  humana).

## Entorno de medición

| Campo | Valor |
|-------|-------|
| Fecha | lun 30 nov 2026 20:18:04 UTC |
| Kernel | Linux adrian-hplaptop15dy2xxx 7.3.6-3-garuda #1 SMP PREEMPT_DYNAMIC x86_64 |
| CPU | 11th Gen Intel(R) Core(TM) i7-1165G7 @ 2.80GHz, 8 CPUs |
| Memoria | ~15 GB RAM (15627 MB) |
| Toolchain | rustc 1.100.0 / cargo 1.100.0 |
| Binario | `target/release/instinct-cli` (perfil `release`, opt-level 3) |

## Comando exacto

```bash
bash docs/medicion/medir.sh [reps]
```

- `reps`: repeticiones por escenario (por defecto `3`).
- Se ejecuta desde la raíz del worktree; el script hace
  `cd "$(dirname "$0")/../.."` para situarse en la raíz.

## Semillas

Todos los escenarios usan semilla fija **`--seed 7`**. No se cambian escenarios
ni semillas respecto de la línea base de F7-01. No se modifica nada bajo
`examples/`.

## Escenarios medidos

1. `estres-100x100-24c-500t`: mapa grande 100x100, 24 criaturas de 4 especies,
   500 ticks, `root` temporal construido a partir de `examples/` más
   `arena100.map`.
2. `anexo-uruk-300t`, `anexo-hobbit-300t`, `anexo-ent-300t`, `anexo-dwarf-300t`:
   ejemplos del anexo (mapa `Arena` 9x9), 300 ticks, una criatura cada uno.
3. `mixed-multiespecie-300t`: mapa `Mixed`, 4 especies, 300 ticks.

## Formato del TSV

Cabecera (17 columnas):

`scenario map ticks places reps t_mean_ns t_min_ns t_max_ns t_p50_ns t_p90_ns tps_approx m_mean_kB m_min_kB m_max_kB m_p50_kB m_p90_kB exit_code`

Una fila por escenario. La columna `exit_code` es el código de salida del
binario (0 = éxito).

### Nota sobre la memoria

Algunas repeticiones muy rápidas reportan `m_*_kB = 0`: el muestreo de
`VmHWM` puede no capturar el pico si el proceso termina antes de la primera
lectura. Es una limitación del arnés en escenarios breves, no un error del
binario.

## Historia de corrección (F7-01)

El `printf` de datos y de cabecera usaban 16 especificadores `%s` con 17
argumentos: el 17º (`$ec` / `"exit_code"`) desbordaba y partía cada fila del
TSV en dos, dejando `exit_code` vacío. Se añadió el 17º especificador en
ambos `printf` para que `exit_code` sea la columna 17 y cada fila quede en una
sola línea.
