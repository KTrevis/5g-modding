// Build collision bitmasks from K5's plans. No ROM data is read at build time.
use std::{env, fs, path::Path};

fn main() {
    let mut constants = String::new();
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
    fs::write(
        Path::new(&env::var("OUT_DIR").unwrap()).join("walk.rs"),
        constants,
    )
    .unwrap();
}
