//! Map drawing tests: test_draw_example_map,
//! test_unknown_character_not_duplicated_in_from_map.
//! Bodies copied verbatim from tests/world_tests.rs; no Spanish comments here.

use super::common::*;

#[test]
fn test_draw_example_map() {
    let map = Map {
        name: "Plain with rocks".to_string(),
        rows: vec![
            "....................".chars().collect(),
            "...##...............".chars().collect(),
        ],
    };
    let terrains = vec![terrain_grass()];
    let objects = vec![object_rock()];
    let world = World::from_map(&map, &terrains, &objects);
    assert!(world.diagnostics.is_empty(), "{:?}", world.diagnostics);
    let drawing = world.draw().unwrap();
    let lines: Vec<&str> = drawing.lines().collect();
    assert_eq!(lines.len(), 2);
    assert_eq!(lines[0], "....................");
    assert_eq!(lines[1], "...##...............");
}

// D-03 / M-82 (F7-02): el diagnostico de caracter desconocido se emite una
// sola vez, al cargar el mapa (resources::map::load_map). Al construir el
// mundo con `from_map` no se duplica: la casilla invalida se resuelve al
// primer terreno y `from_map` no agrega diagnostico alguno.
// (Q-03 sigue abierta: "se rechaza" = abortar carga o descartar casilla; no
// se inventa ese contrato, solo se elimina el duplicado inequivoco.)
#[test]
fn test_unknown_character_not_duplicated_in_from_map() {
    let map = Map {
        name: "Rare".to_string(),
        rows: vec!["....x....".chars().collect()],
    };
    let terrains = vec![terrain_grass()];
    let objects = vec![object_rock()];
    let world = World::from_map(&map, &terrains, &objects);
    assert!(
        world.diagnostics.is_empty(),
        "from_map no debe duplicar el diagnostico de caracter desconocido, got: {:?}",
        world.diagnostics
    );
    // La casilla 'x' no coincide con terreno ni objeto: se resuelve al primer
    // terreno (grass) y queda como celda vacia.
    let drawing = world.draw().unwrap();
    let lines: Vec<&str> = drawing.lines().collect();
    assert_eq!(lines.len(), 1);
    assert_eq!(lines[0], ".........");
}
