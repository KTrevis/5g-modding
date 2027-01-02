// Build collision bitmasks from K5's plans. No ROM data is read at build time.
use std::{env, fs, path::Path};

fn main() {
    let mut constants = String::new();
    route22(&mut constants);
    for (name, file) in [("HALL", "station"), ("PLATFORM", "platform")] {
        let path = format!("../../../maps/plans/saffron-{file}.json");
        println!("cargo:rerun-if-changed={path}");
        let plan: serde_json::Value = serde_json::from_slice(&fs::read(path).unwrap()).unwrap();
        let masks: Vec<u32> = plan["rows"]
            .as_array()
            .unwrap()
            .iter()
            .map(|row| {
                row.as_array()
                    .unwrap()
                    .iter()
                    .enumerate()
                    .fold(0, |mask, (x, t)| match t.as_str() {
                        Some("grass") => mask | 1 << x,
                        Some("blocked") => mask,
                        _ => panic!("unexpected station tile"),
                    })
            })
            .collect();
        constants.push_str(&format!("const {name}: [u32;32] = {masks:?};\n"));
    }
    for (name, file, column) in [
        ("WEST", "mt-moon-square", 0),
        ("EAST", "mt-moon-square", 1),
        ("SHOP", "mt-moon-shop", 0),
        ("GYM", "vermilion-gym", 0),
    ] {
        let grid = land_grid(file, column);
        constants.push_str(&format!("const {name}: &[u8] = &{grid:?};\n"));
    }
    fs::write(
        Path::new(&env::var("OUT_DIR").unwrap()).join("walk.rs"),
        constants,
    )
    .unwrap();
}

// Convert each tile of an imported HGSS plan to the four WB collision fields.
// The heights refer to Black's distance table, including the pond and stairs.
fn land_grid(file: &str, column: usize) -> Vec<u8> {
    let path = format!("../../../maps/plans/{file}.json");
    println!("cargo:rerun-if-changed={path}");
    let plan: serde_json::Value = serde_json::from_slice(&fs::read(path).unwrap()).unwrap();
    let mut grid = Vec::new();
    for z in 0..32 {
        for x in 32 * column..32 * (column + 1) {
            let mut plane = (0, 0);
            for p in plan["hgss_land"]["planes"].as_array().unwrap() {
                let [a, b, w, d]: [usize; 4] = serde_json::from_value(p["bounds"].clone()).unwrap();
                if (a..a + w).contains(&x) && (b..b + d).contains(&z) {
                    plane = match (p["height"].as_f64().unwrap(), p["up"].as_str()) {
                        (0., None) => (0, 0),
                        (0.5, None) => (0, 120),
                        (1., None) => (0, 14),
                        (2., None) => (0, 35),
                        (1., Some("north")) => (8, 56),
                        (1., Some("south")) => (16, 69),
                        (1., Some("west")) => (24, 56),
                        (1., Some("east")) => (4, 69),
                        _ => panic!("unsupported HGSS height"),
                    };
                }
            }
            // Furniture blocks its own tiles, as in Kenon.
            let solid = plan["props"].as_array().unwrap().iter().any(|p| {
                let [a, b, w, d]: [usize; 4] = serde_json::from_value(p["bounds"].clone()).unwrap();
                p["passable"] != true && (a..a + w).contains(&x) && (b..b + d).contains(&z)
            });
            let (kind, flags) = match plan["rows"][z][x].as_str().unwrap() {
                _ if solid => (0, 1),
                "grass" => (0, 128),
                "blocked" => (0, 1),
                "ledge" => (0x75, 1),
                _ => panic!("unexpected HGSS tile"),
            };
            grid.extend([plane.0, 0, plane.1, 0, kind, 0, flags, 0]);
        }
    }
    grid
}

// Keep only Kenon's authored draw commands, collision grid and placements.
// The client supplies the model template from its own field archive.
fn route22(constants: &mut String) {
    let path = "../../../mods/kanto/a/0/0/8/1471";
    println!("cargo:rerun-if-changed={path}");
    let block = fs::read(path).unwrap();
    let grid = u32::from_le_bytes(block[8..12].try_into().unwrap()) as usize;
    let lists = kenon_core::nsbmd::model_lists(&block[20..grid]).unwrap();
    constants.push_str("const GATE_LISTS: &[&[u8]] = &[");
    for list in lists {
        constants.push_str(&format!("&{list:?},"));
    }
    constants.push_str("];\n");
    constants.push_str(&format!("const GATE_GRID: &[u8] = &{:?};\n", &block[grid..]));
}
