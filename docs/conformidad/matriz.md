# Matriz de conformidad — InstinctRust (F7-01)

Una fila por **afirmación normativa** de las secciones 2.1–4.1 de `docs/instinct.md`
(no por función). Estados del contrato compartido de fase F7:

- `covered`: el requisito tiene test/scenario enlazado que lo verifica.
- `missing`: no hay evidencia de prueba; debe asignarse a F7-02 o F7-03.
- `deviation`: el comportamiento documentado difiere del enunciado; asignado a F7-02/F7-03.
- `not_applicable`: fuera de alcance de esta base (requiere justificación).

**Entrada:** `docs/instinct.md` §2.1–4.1 y anexo; `docs/ambiguedades.md` (A1–A16);
`examples/README.md` (scenarios S01–S55); suites `instinct-core/tests/bank/`,
`instinct-cli/tests/cli_bank/`, `instinct-cli/tests/cli_annex/`.

| ID | Requisito (afirmación normativa) | Fuente / sección | Scenario / evidencia | Test enlazado | Estado | Desviación asociada |
|----|----------------------------------|------------------|----------------------|---------------|--------|---------------------|

## Sección 2 — El lenguaje Instinct

### 2.1 Ejemplo completo

| M-01 | Un archivo .ins tiene cabecera + cuerpo; primera línea no vacía `creature Name`; claves `faction`, `health`, `vision`, `lifespan` en cualquier orden | §2.2 | `check` de `examples/creatures/*.ins`; `missing_creature`, `missing_start` | `compile::header::*`; `cli_check::*` | covered | — |

### 2.2 Cabecera

| M-02 | `health N` debe ser mayor que 0; valor inválido es error de compilación con línea | §2.2 | `test_header_zero_health_reports_on_its_line`, `test_header_negative_value_reports_on_its_line` | `compile::header::*` | covered | — |
| M-03 | `vision N` debe ser mayor o igual que 1 | §2.2 | `test_header_vision_zero_reports_on_its_line` | `compile::header::*` | covered | — |
| M-04 | `lifespan N` debe ser mayor que 0 | §2.2 | `test_header_lifespan_zero_reports_on_its_line` | `compile::header::*` | covered | — |
| M-05 | Faltante de cualquiera de las 5 claves → el archivo no compila, error con línea | §2.2 | `missing_creature.ins:1` | `cli_bank::traps::check_rejects_every_trap_with_line` | covered | — |
| M-06 | Todas las criaturas ocupan exactamente una casilla | §2.2 | `world.place_creature` / `tests/world/place.rs` | `world::place::*` | covered | — |
| M-07 | `faction`: dos criaturas aliadas si misma cadena de texto; enemigas en otro caso; varias especies pueden compartir facción | §2.2 | `world_perceptions_count_others` (total_allies/total_enemies) | `bank::perceptions::world_perceptions_count_others` | covered | — |

### 2.3 Cuerpo

| M-08 | El cuerpo empieza en la etiqueta obligatoria `start:` | §2.3 | `missing_start.ins:1` | `cli_bank::traps::check_rejects_every_trap_with_line` | covered | — |
| M-09 | Línea `# text`: comentario, se ignora; también al final de cualquier línea | §2.3 | `empty_comment`, `lexer` comentarios | `lexer::empty_comment`, `lexer::texts` | covered | — |
| M-10 | Línea `name:`: etiqueta, marca un punto de salto, no consume turno | §2.3 | `goto` a etiqueta | `interp::if_goto::*` | covered | — |
| M-11 | Línea `goto name`: salto incondicional a la etiqueta | §2.3 | `goto` válido e inválido | `compile::labels::*`, `interp::if_goto::*` | covered | — |
| M-12 | Línea `if expr goto name`: salto condicional si expresión verdadera | §2.3 | `if_goto_true_jumps`, `if_goto_false_falls_through` | `interp::if_goto::*` | covered | — |
| M-13 | Línea `name = expr`: asignación, crea variable si no existía; no se puede asignar a percepción ni constante | §2.3 | `assign_perception`, `assign_constant` | `cli_bank::traps::*`, `compile::names::*` | covered | — |
| M-14 | Línea `action(arg, ...)`: una acción sola en su línea | §2.3 | `unrecognized line: 'hola mundo'` | `cli_bank::traps::*` | covered | — |
| M-15 | Palabras reservadas: `if`, `goto`, `and`, `or`, `not`; todo lo demás se resuelve contra catálogo | §2.3 | `unknown_action`, `unknown_function` | `cli_bank::traps::*`, `compile::names::*` | covered | — |
| M-16 | Nombres empiezan por letra o guion bajo; siguen con letras, dígitos o guiones bajos; se distingue mayúsculas/minúsculas | §2.3 | `test_lex_name`, `test_lex_keywords` | `lexer::names_keywords` | covered | — |
| M-17 | La indentación es libre y no significa nada | §2.3 | `body_all_line_forms` | `compile::body::*` | covered | — |

### 2.4 Las acciones básicas

| M-18 | `wait(n)`: no hace nada durante n turnos; si n < 1 cuenta como 1 | §2.4 | `wait(0)` actúa cada tick; `wait(3)` duerme 2, actúa en el 3 | `cli_bank::movement::wait_sleeps_two_turns`, `bank::turns::line_limit_*` | deviation | S07/AC7: `say` se etiqueta en el tick de transición (documentado en examples/README.md). Evidencia reproducible: `cli_bank::movement::wait_sleeps_two_turns` (`--seed 1`, S07) verifica que Napper duerme ticks 1-2 y habla en `[tick 3]`; escenario repetible por semilla. |
| M-19 | `move(dx,dy,speed)`: avanza hasta speed casillas, una a una, se detiene antes de la primera casilla no pisable; consume un solo turno | §2.4 | S01–S05 | `bank::movement::sprinter_position_after_tick`, `bank::movement::*` | covered | — |
| M-20 | `attack(dx,dy,damage)`: golpea casilla adyacente (dx,dy ∈ {-1,0,1}); criatura pierde vida, objeto pierde reserva, terreno pierde reserva; (0,0) = terreno propio; siempre cuerpo a cuerpo distancia 1 | §2.4 | S09–S13 | `cli_bank::combat::*`, `bank::combat::*` | covered | — |
| M-21 | `consume(dx,dy,damage,heal)`: como attack, y la criatura gana heal puntos sin tope | §2.4 | S15 | `bank::combat::consume_heals_above_header_health` | covered | — |
| M-22 | `reproduce(dx,dy,health)`: cría misma especie/facción en casilla adyacente solo terreno; madre requiere > health de vida; madre pierde health, cría nace con esa vida, edad 0, sin variables, programa en start:; destino ocupado/objeto/fuera → aborto natural | §2.4 | S18–S22 | `bank::turns::birth_*`, `bank::turns::reproduce_aborts_*`, `cli_bank::turns::*` | covered | — |
| M-23 | `roar(value)`: emite rugido; criaturas que lo oyen leen su texto al tick siguiente; interfaz debe mostrarlo | §2.4 | S42–S43, S50–S51 | `cli_bank::roars::*`, `bank::roars::*` | covered | — |
| M-24 | `say(value)`: muestra texto; es la única acción que no consume turno | §2.4 | S44 | `cli_bank::roars::say_does_not_consume_turn` | deviation | AC8: `say` se ejecuta al turno siguiente al `move` (documentado en examples/README.md). Evidencia reproducible: `cli_bank::roars::say_does_not_consume_turn` y `cli_bank::turns::pacer_one_action_per_turn` (`--seed 1`, S44) verifican que `say` no consume turno y que Pacer dice "paso" en el turno siguiente al `move`; escenario repetible por semilla. |
| M-25 | Toda acción salvo `say` consume el turno, tenga éxito o no | §2.4 | `pacer` (move consume turno, say al siguiente) | `bank::turns::pacer_moves_then_says_next_tick` | covered | — |
| M-26 | Cantidades (damage, heal, speed, health) son decisión de quien programa; el lenguaje no impone límites | §2.4 | `consume_heals_above_header_health` | `bank::combat::consume_heals_above_header_health` | covered | — |

### 2.5 Expresiones

| M-27 | Tipos: números (enteros) y texto | §2.5 | `text_order`, `mixer`, `truths` | `expr::*`, `cli_bank::expressions::*` | covered | — |
| M-28 | Literales enteros: 0, 42, -7 | §2.5 | `calculator` (precedencia) | `bank::expressions::precedence_matches_enunciado` | covered | — |
| M-29 | Literales de texto entre comillas dobles: "grass", "AWOOO", "" | §2.5 | `textorder`, `mixer` | `bank::expressions::text_order_comparison_dies` | covered | — |
| M-30 | Variables, percepciones y constantes | §2.5 | `variables_persist_across_turns`, `self_perceptions_match_placement` | `bank::turns::*`, `bank::perceptions::*` | covered | — |
| M-31 | Llamadas a funciones reservadas `see(x,y)` y `name(x,y)` | §2.5 | S29–S32 | `bank::perceptions::see_*`, `name_*` | covered | — |
| M-32 | Aritmética: +, -, *, / (división entera //), % (resto), menos unario, paréntesis | §2.5 | `divider` (piso), `calculator` | `bank::expressions::division_and_remainder_floor`, `bank::expressions::precedence_matches_enunciado` | covered | — |
| M-33 | Comparaciones: <, <=, >, >=, ==, !=; valen 1 ciertas, 0 falsas | §2.5 | `calculator`, `truths` | `bank::expressions::precedence_matches_enunciado`, `bank::expressions::truthiness_*` | covered | — |
| M-34 | Lógica: and, or, not; devuelven 0 o 1 | §2.5 | `truths`: `not 0`=1, `"" or 0`=0 | `bank::expressions::truthiness_of_numbers_and_texts` | covered | — |
| M-35 | Precedencia: paréntesis/llamadas, menos unario y not, luego * / %, luego + -, luego comparaciones, luego and, luego or | §2.5 | `calculator` | `bank::expressions::precedence_matches_enunciado` | covered | — |
| M-36 | Una variable guarda entero o texto; puede cambiar de tipo al reasignar | §2.5 | `variables_assign_read_and_retype` | `bank::perceptions::variables::*` | covered | — |
| M-37 | Operadores (salvo lógicos) requieren mismos dos lados o error de ejecución; texto solo == y !=; aritmética y orden solo números | §2.5 | `textorder`, `mixer` | `bank::expressions::text_order_comparison_dies`, `bank::expressions::mixed_types_die_with_line` | covered | — |
| M-38 | Lógicos son falsos el entero 0 y el texto "", y verdadero todo lo demás; tragan cualquier combinación de tipos | §2.5 | `truths` | `bank::expressions::truthiness_of_numbers_and_texts` | covered | — |
| M-39 | Acciones que esperan números dan error de ejecución si reciben texto; roar y say aceptan cualquier valor | §2.5 | `wordy` (texto como dx), `roar` número | `bank::expressions::text_argument_and_bad_direction_die`, `actions::roar::test_roar_number_as_text` | covered | — |

### 2.6 Percepciones, constantes y funciones see y name

| M-40 | `see(x,y)` devuelve NONE (-1) fuera del radio; compruébase antes que todo | §2.6 | S29 | `bank::perceptions::see_returns_the_five_constants` | covered | — |
| M-41 | `see(x,y)` devuelve GROUND (0) si solo hay terreno; OBJECT (1) si hay objeto o borde fuera del mapa | §2.6 | S29 | `bank::perceptions::see_returns_the_five_constants` | covered | — |
| M-42 | `see(x,y)` devuelve ALLY (2) misma facción (incluye propia casilla); ENEMY (3) otra facción | §2.6 | S30–S31 | `bank::perceptions::see_returns_the_five_constants` | covered | — |
| M-43 | Coordenadas fuera del mapa pero dentro del radio devuelven OBJECT (borde = muro indestructible) | §2.6 | S29 `see(-1,4)` = OBJECT | `bank::perceptions::see_returns_the_five_constants` | covered | — |
| M-44 | `name(x,y)` devuelve nombre de especie si criatura, del objeto si objeto, del terreno si nada; "" si fuera del radio o del mapa | §2.6 | S32 | `bank::perceptions::name_returns_species_object_terrain_or_empty` | covered | — |
| M-45 | Percepción `health`: vida actual | §2.6 | S25 | `bank::perceptions::self_perceptions_match_placement` | covered | — |
| M-46 | Percepción `age`, `lifespan`: edad en ticks y esperanza; edad nunca menor que 0 | §2.6 | S25 | `bank::perceptions::self_perceptions_match_placement` | covered | — |
| M-47 | Percepción `vision`: el atributo de la cabecera | §2.6 | S25 | `bank::perceptions::self_perceptions_match_placement` | covered | — |
| M-48 | Percepción `species`, `faction`: texto | §2.6 | S25 | `bank::perceptions::self_perceptions_match_placement` | covered | — |
| M-49 | Percepción `x`, `y`: posición; superior izquierda (0,0), x derecha, y abajo | §2.6 | S25 | `bank::perceptions::self_perceptions_match_placement` | covered | — |
| M-50 | Percepción `terrain_here`, `reserve_here`: nombre y reserva del terreno bajo la criatura | §2.6 | S25 | `bank::perceptions::self_perceptions_match_placement` | covered | — |
| M-51 | Percepción `width`, `height`: tamaño del mapa | §2.6 | S25 | `bank::perceptions::self_perceptions_match_placement` | covered | — |
| M-52 | Percepción `tick`: número del tick actual | §2.6 | S25 | `bank::perceptions::self_perceptions_match_placement` | covered | — |
| M-53 | Percepción `total_creatures`, `total_allies`, `total_enemies`: cuántas hay vivas sin contarse a sí misma | §2.6 | S26 | `bank::perceptions::world_perceptions_count_others` | covered | — |
| M-54 | Percepción `random`: entero entre 0 y 99, distinto cada vez que se lee; única fuente de aleatoriedad | §2.6 | S33 | `bank::perceptions::random_is_in_range_and_advances` | covered | — |
| M-55 | Toda la aleatoriedad (percepción `random` y sorteo de orden de turnos) sale de un mismo generador con semilla | §2.6 | determinismo misma semilla → misma historia | `sim::determinism::test_same_seed_same_history`, `cli_annex::test_cli_annex_is_deterministic` | covered | — |
| M-56 | Percepciones cercanía `allies_near`, `enemies_near`, `objects_near`: cuántos dentro del radio de visión | §2.6 | S27 | `bank::perceptions::near_counts_exclude_own_cell` | covered | — |
| M-57 | `enemy_dist`, `enemy_dx`, `enemy_dy` (y ally/object análogos): sin objetivo dist=-1 y dirs 0; con objetivo dist y dirs en {-1,0,1}; varios candidatos a misma distancia elige uno estable hasta que cambie | §2.6 | S28, A15 | `bank::perceptions::nearest_directions_and_distance`, `bank::perceptions::nearest_is_stable_on_ties` | covered | A15: empate resuelto por recorrido fijo (id ascendente) — pregunta A15 pendiente |
| M-58 | `roars_near`: cuántas criaturas rugieron en el tick anterior dentro del radio | §2.6 | S43, S50 | `bank::roars::*`, `cli_bank::roars::*` | covered | — |
| M-59 | `last_roar`: texto del último rugido oído, o "" si ninguno | §2.6 | S43, S50 | `bank::roars::roar_tick_0_is_readable_next_tick` | covered | — |

### 2.7 Cómo se ejecuta una criatura

| M-60 | El mundo avanza en ticks; en cada tick cada criatura viva recibe un turno; el orden se sortea al azar en cada tick | §2.7 | `sim::determinism::test_seed_changes_turn_order` | `sim::determinism::*` | covered | — |
| M-61 | Al comenzar su turno, el simulador actualiza todas las percepciones de la criatura | §2.7 | percepciones rellenadas cada turno | `perceptions::creature_state::*` | covered | — |
| M-62 | La criatura ejecuta instrucciones desde donde se quedó (primera vez desde `start:`); asignaciones, saltos, etiquetas y `say` son gratis (no consumen turno) | §2.7 | `pacer`, `singer`, `counter` | `bank::turns::pacer_moves_then_says_next_tick`, `bank::turns::variables_persist_across_turns` | covered | — |
| M-63 | El turno termina al ejecutar una acción (salvo `say`); la criatura recuerda en qué instrucción se quedó; `wait(n)` deja pasar los siguientes n-1 turnos; dormir no protege de nada | §2.7 | S06–S08 | `cli_bank::movement::wait_sleeps_two_turns`, `cli_bank::movement::pacer_one_action_per_turn` | covered | — |
| M-64 | Una criatura ejecuta como máximo 100 líneas por turno; si llega sin acción, el turno termina como wait(1) (ciclo mal escrito no congela) | §2.7 | S23 `spinner` | `bank::turns::line_limit_caps_counter_per_turn` | covered | — |
| M-65 | Al llegar al final del archivo, continúa desde `start:` en el próximo turno | §2.7 | S24 `counter` | `bank::turns::variables_persist_across_turns` | covered | — |
| M-66 | Las variables propias conservan su valor entre turnos | §2.7 | S24 `counter` | `bank::turns::variables_persist_across_turns` | covered | — |
| M-67 | Una criatura recién nacida recibe su primer turno en el tick siguiente al de su nacimiento | §2.7 | S19 | `cli_bank::turns::offspring_first_turn_next_tick` | covered | — |

### 2.8 Errores

| M-68 | Errores de compilación: línea no válida, etiqueta usada inexistente, duplicada, falta clave de cabecera o start:, valor inválido, expresión mal formada, asignación a percepción/constante, acción/función desconocida, aridad distinta; se rechaza con archivo y línea y la aplicación sigue con las demás | §2.8 | traps 11 trampas + `check` | `cli_bank::traps::check_rejects_every_trap_with_line` | covered | — |
| M-69 | Errores de ejecución: división por cero, variable leída antes de asignarse, dx/dy fuera de {-1,0,1}, mezclar entero y texto, texto donde se espera número; la criatura muere con mensaje y línea en logs | §2.8 | S37–S41 | `expressions::*_die_*`, `cli_bank::expressions::*` | covered | — |
| M-70 | El error de compilación se calcula sin simular nada | §2.8 | `check <file.ins>` exit 1 sin simular | `cli_check::*` | covered | — |
| M-71 | Base obligatoria del lenguaje: cabecera 5 claves, formas de línea, 7 acciones, expresiones enteros/texto, see/name, 5 constantes, todas las percepciones, modelo de turnos, tratamiento de errores | §2.8 (cierre) | annex_examples compilan y determinismo | `annex_examples::test_annex_creatures_compile`, `annex_examples::determinism::test_annex_seed7_sequence_unchanged` | covered | — |

## Sección 3 — El mundo

### 3.1 Casillas, terreno, objetos y criaturas

| M-72 | Mundo plano, rejilla rectangular; cada casilla tiene siempre terreno y sobre él un objeto o una criatura, nunca los dos a la vez | §3.1 | `World::from_map`, `place_creature` | `world::place::*`, `world::render::*` | covered | — |
| M-73 | Terreno: se pisa, reserva empieza llena y se regenera regen por tick hasta resource_max; al llegar a 0 nada, sigue con reserva 0 | §3.1 | S12, S16 | `bank::combat::attack_reduces_terrain_reserve`, `bank::combat::end_of_tick_laws` | covered | — |
| M-74 | Objeto: no se pisa, reserva empieza en resource_max y no se regenera; al llegar a 0 desaparece y la casilla queda solo terreno | §3.1 | S11, S16 | `bank::combat::attack_reduces_object_reserve`, `bank::combat::end_of_tick_laws` | covered | — |
| M-75 | Criatura: no se pisa, reserva = su vida; al llegar a 0 muere y desaparece | §3.1 | S09 | `cli_bank::combat::attack_kills_and_frees_cell` | covered | — |

### 3.2 Terrenos y objetos

| M-76 | Terreno y objeto no están fijados en el código; se definen en archivos que la aplicación carga al arrancar | §3.2 | `load_resources` lee terrains/, objects/, maps/, creatures/ | `resources::resources::*`, `resources::folder::*` | covered | — |
| M-77 | Terreno: declara `resource_max` y `regen` (archivo .te en terrains/) | §3.2 | `grass.te`, `sand.te` | `resources::terrain::test_load_terrain_example` | covered | — |
| M-78 | Objeto: declara solo `resource_max` (archivo .ob en objects/) | §3.2 | `rock.ob`, `crystal.ob` | `resources::object::test_load_object_example` | covered | — |
| M-79 | `char` es el carácter en mapas de consola; distinto para cada terreno y objeto cargado | §3.2 | `char` único por recurso | `resources::validation::*` | covered | — |
| M-80 | Base: hierba y roca con valores resource_max 100, regen 2 (hierba) | §3.2 | anexo | `annex_examples::*` | covered | — |

### 3.3 Los mapas

| M-81 | Mapa: primera línea nombre, siguientes filas de casillas mismo largo; cada char es el de un terreno u objeto (objeto sobre el primer terreno declarado) | §3.3 | `plain.map` (nombre "Plain with rocks") | `resources::map::test_load_map_example` | covered | — |
| M-82 | Char no declarado por ningún terreno/objeto → mapa rechazado con mensaje del char y la línea; la aplicación sigue con los demás | §3.3 | `unknown_char.map` | **deviation** | S53 / 3.3: el mapa se conserva, la casilla X se resuelve al primer terreno; el diagnostico se emite una sola vez al cargar (ya no se duplica al construir el mundo, corregido en F7-02 D-03); Q-03 sigue vigente: "se rechaza" = abortar carga o descartar casilla, sin respuesta humana aun |
| M-83 | Fila irregular (ancho distinto) → diagnóstico con línea, se salta al cargar | §3.3 | `ragged.map` | `cli_bank::traps_maps::ragged_row_reports_line` | covered | — |

### 3.4 Reglas de la simulación

| M-84 | Objetivo de attack/consume/reproduce siempre casilla adyacente (diagonales incluidas); fuera del mapa no hay a quién darle: no-op | §3.4 | S14 (fuera del mapa) | `cli_bank::combat::attack_out_of_map_is_silent`, `bank::combat::consume_out_of_map_changes_nothing` | covered | — |
| M-85 | Attack/consume que deja criatura con vida 0 o menos: muere en el acto y su casilla pasa a ser solo el terreno de debajo | §3.4 | S09 | `cli_bank::combat::attack_kills_and_frees_cell` | covered | — |
| M-86 | Al final de cada tick: toda criatura viva pierde 1 vida y suma 1 edad | §3.4 | S16 | `bank::combat::end_of_tick_laws` | covered | — |
| M-87 | Edad nunca baja de 0 | §3.4 | `end_of_tick_creatures` (checked_add) | `world::robustness::test_end_of_tick_min_health_no_panic` | covered | — |
| M-88 | Criatura con vida <= 0 o edad >= lifespan muere y desaparece | §3.4 | S16 | `bank::combat::end_of_tick_laws`, `sim::death::*` | covered | — |
| M-89 | Todo terreno recupera su regen de reserva, sin pasar de resource_max | §3.4 | S12, S16 | `bank::combat::attack_reduces_terrain_reserve` (90→92) | covered | — |
| M-90 | Objeto con reserva 0 o menos desaparece | §3.4 | S11, S16 | `bank::combat::attack_reduces_object_reserve` | covered | — |

## Sección 4 — La aplicación

### 4.1 Flujo de uso

| M-91 | Al arrancar lee .te de terrains/, .ob de objects/, .map de maps/ y .ins de creatures/, en ese orden; lo que carga bien queda disponible; lo que no se reporta con error y línea y la aplicación sigue | §4.1 | `examples/traps/` carga conserva `Valid` y emite diagnósticos | `cli_bank::traps::load_traps_root_keeps_valid_creature`, `bank::traps::load_traps_resources_tolerates_invalid_creatures` | covered | — |
| M-92 | El usuario escoge un mapa y coloca criaturas; puede colocar varias de la misma especie y quitar las erróneas; no se puede colocar sobre un objeto ni sobre otra criatura | §4.1 | `session::catalogs`, `prep` tests de colocación/rechazo | `instinct-gui tests/session/*, prep/*` | covered | — |
| M-93 | Play: la única influencia es la velocidad del tiempo (pausa, avanzar un tick, al menos 3 velocidades); no se pueden añadir/quitar/tocar criaturas durante la simulación | §4.1 | `instinct-gui tests/time/*` | `gui tests/time::*` | covered | — |
| M-94 | Reiniciar: un botón devuelve a la fase de preparación | §4.1 | `reinicio` tests | `gui tests/reinicio::*` | covered | — |
| M-95 | Registro (logs) con errores de carga al arrancar, errores de ejecución y lo que se quiera mostrar | §4.1 | `instinct-gui tests/log/*` | `gui tests/log::*` | covered | — |

## Resumen cuantitativo

| Estado | Filas | Notas |
|--------|-------|-------|
| `covered` | 92 (M-01..M-95 salvo M-18, M-24, M-82) | Enlazado a test/scenario |
| `missing` | 0 | Ninguna afirmación sin evidencia en esta base |
| `deviation` | 3 | M-18 (S07/AC7 `wait`), M-24 (AC8 `say`), M-82 (S53/3.3 char desconocido) |
| `not_applicable` | 0 | Ninguna; todo el alcance 2.1–4.1 es aplicable |

Total afirmaciones normativas inventariadas: 95 (M-01 a M-95). Recuento: 92 `covered` + 3 `deviation` = 95 filas.

## Notas de alcance y preguntas humanas abiertas

- **not_applicable**: no se usa ninguna fila; la fase F7 exige que `not_applicable` justifiquese y nunca sirva para omitir requisitos.
- **Pregunta humana abierta (A15, §2.6 / M-57):** en empate de "más cercano" a misma distancia, ¿gana el primero del recorrido fijo (criaturas por id ascendente, objetos por filas/columnas ascendentes) o un orden aleatorio/por semilla? Documentado en `docs/ambiguedades.md` A15; la implementación actual usa recorrido fijo estable.
- **Pregunta humana abierta (S53 / 3.3, M-82):** "se rechaza" para un mapa con carácter desconocido — ¿significa abortar la carga del mapa o solo descartar la casilla inválida? Deferido a F7; comportamiento actual = conserva el mapa, resuelve la casilla al primer terreno y emite el diagnóstico una vez al cargar.
- **Pregunta humana abierta (A1, §2.2 / orden de lectura dentro de carpeta):** alfabético vs fecha de modificación para definir el "primer terreno". Documentado en `docs/ambiguedades.md` A1.
