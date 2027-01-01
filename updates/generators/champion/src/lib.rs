//! Generator module (see updates/README.md). The host writes the inputs at
//! `__heap_base` and reserves the output after them.
use kenon_core::{champion, trees};
include!("../../wasm.rs");

fn run(input: &[u8]) -> Option<Vec<u8>> {
    let files = inputs(input)?;
    match files[..] {
        [area, base, banks, black] if area.len() == 4 && word(area, 0)? == champion::BRIDGE_BANK => {
            let bank = trees::bank(base, champion::BRIDGE_BANK, |i, _| member(black, i)).ok()?;
            champion::nugget_bridge(&bank, member(banks, 13)?).ok()
        }
        [area, base, black] if area.len() == 4 => {
            let area = word(area, 0)?;
            let bank = trees::bank(base, area, |i, _| member(black, i)).ok()?;
            if area == champion::DOOR_BANK {
                return champion::door_frame(&bank, member(black, champion::LINER)?).ok();
            }
            Some(bank)
        }
        // HeartGold's lands. Each holds its model after the collisions.
        [lands] => {
            let model = |i| {
                let land = member(lands, i)?;
                let at = land.windows(4).step_by(4).position(|w| w == b"BMD0")? * 4;
                land.get(at..at + word(land, at + 8)?)
            };
            champion::block(model(291)?, model(champion::LAND)?).ok()
        }
        // The imported bank, HeartGold's banks and Black's.
        [base, banks, black, sequel] => {
            let bank = champion::bank(base, member(banks, 41)?, member(banks, 65)?, member(black, champion::WATER)?).ok()?;
            trees::bank(&bank, 284, |i, second| member(if second { sequel } else { black }, i)).ok()
        }
        _ => None,
    }
}
