//! Native Black/White field events (a/1/2/5). Plan coordinates are local.
use super::*;

#[derive(Serialize, Deserialize, PartialEq, Clone, Copy)]
#[serde(rename_all = "snake_case")]
pub enum Kind {
    Door,
    Exit,
    Up,
    Down,
}

fn one_tile() -> usize {
    1
}

impl Kind {
    // Direction and transition type in the field event record.
    fn codes(self) -> [u8; 2] {
        match self {
            Self::Door => [2, 3],
            Self::Exit => [1, 1],
            Self::Up => [3, 2],
            Self::Down => [4, 2],
        }
    }
    fn reverse(self) -> Self {
        match self {
            Self::Door => Self::Exit,
            Self::Exit => Self::Door,
            Self::Up => Self::Down,
            Self::Down => Self::Up,
        }
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Warp {
    pub at: [usize; 2],
    pub kind: Kind,
    to: [usize; 2],
    #[serde(default = "one_tile")]
    pub width: usize,
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Npc {
    pub at: [usize; 2],
    pub sprite: u16,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub sheet: Option<String>,
    #[serde(default)]
    pub elevation: f32,
}

pub fn validate(plans: &BTreeMap<usize, Plan>) -> Result<()> {
    for p in plans.values() {
        for (i, w) in p.warps.iter().enumerate() {
            let [zone, index] = w.to;
            if !plans
                .get(&zone)
                .and_then(|d| d.warps.get(index))
                .is_some_and(|back| back.to == [p.zone, i] && back.kind == w.kind.reverse())
            {
                return Err(format!(
                    "Passage {}:{i} sans retour compatible en {zone}:{index}",
                    p.zone
                )
                .into());
            }
        }
    }
    Ok(())
}

pub fn encode(p: &Plan, [origin_x, origin_z]: [usize; 2]) -> Result<Vec<u8>> {
    if p.warps.is_empty() && p.npcs.is_empty() {
        // Preserve the existing empty event file for outdoor plans.
        return Ok(vec![8, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0]);
    }
    let size = 4 + 36 * p.npcs.len() + 20 * p.warps.len();
    let mut out = Vec::from((size as u32).to_le_bytes());
    out.extend([0, p.npcs.len().try_into()?, p.warps.len().try_into()?, 0]);
    for (i, n) in p.npcs.iter().enumerate() {
        let [x, z] = n.at;
        // Stationary, facing south, no script or story flag.
        let mut record = [0u16; 18];
        record[0] = i as u16;
        record[1] = n.sprite;
        record[6] = 1;
        record[14] = (origin_x + x) as u16;
        record[15] = (origin_z + z) as u16;
        // Field objects placed on furniture use signed 16.16 tile heights.
        let height = (n.elevation * 65536.).round() as i32;
        record[16] = height as u16;
        record[17] = (height >> 16) as u16;
        out.extend(record.into_iter().flat_map(u16::to_le_bytes));
    }
    for w in &p.warps {
        let [x, z] = w.at;
        for value in w.to {
            out.extend(u16::try_from(value)?.to_le_bytes());
        }
        out.extend(w.kind.codes());
        for value in [
            0,
            (x + origin_x) * 16 + 8,
            0,
            (z + origin_z) * 16 + 8,
            w.width,
            1,
            0,
        ] {
            out.extend(u16::try_from(value)?.to_le_bytes());
        }
    }
    out.extend([0; 4]);
    Ok(out)
}

// Retain the native actors, counter interactions and trailing script triggers.
// Only the destination of the single three-tile exit changes.
pub fn redirect_center(native: &mut [u8], encoded: &[u8]) -> Result<()> {
    let counts = native.get(4..8).ok_or("En-tête du Centre absent")?;
    let offset = 8 + 20 * counts[0] as usize + 36 * counts[1] as usize;
    if counts[2] != 1 || native.get(offset + 4..offset + 20) != Some(&encoded[12..28]) {
        return Err("Sortie du Centre Pokémon inattendue".into());
    }
    native[offset..offset + 4].copy_from_slice(&encoded[8..12]);
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn pallet_plans() -> BTreeMap<usize, Plan> {
        read_plans(&Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans")).unwrap()
    }

    #[test]
    fn kanto_doors_match_the_visible_thresholds() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        for plan in plans.values() {
            for door in plan.warps.iter().filter(|w| w.kind == Kind::Door) {
                let [x, z] = door.at;
                let facade = plan
                    .props
                    .iter()
                    .find(|p| {
                        let [left, top, width, depth] = p.bounds;
                        !p.passable && (left..left + width).contains(&x) && top + depth == z + 1
                    })
                    .unwrap_or_else(|| panic!("{} : aucune façade en {x},{z}", plan.name));
                // From the model pivot to the centre of its entrance, in tiles.
                // The two house meshes have an asymmetric front (mailbox on the left).
                let (dx, dz) = match facade.model {
                    4 | 5 => (-0.5, 1.25),
                    6 => (0., 1.),
                    0 | 42028 => (0., 1.75),
                    41247 => (0., 2.25),
                    42146 => (0.5, 3.25),
                    41639 => (1., 3.),
                    id => panic!("Position de la porte à vérifier pour le modèle {id}"),
                };
                assert_eq!(facade.rotation, 0.);
                assert_eq!(
                    [facade.at[0] + dx, facade.at[1] + dz],
                    [x as f32 + 0.5, z as f32 + 0.5],
                    "{} : modèle {}",
                    plan.name,
                    facade.model
                );
            }
        }
    }

    #[test]
    fn museum_wings_have_independent_returns_and_a_shared_staircase_pair() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        let museum = &plans[&444];
        museum.validate().unwrap();
        for (i, exit) in museum.warps[..2].iter().enumerate() {
            assert!(exit.kind == Kind::Exit);
            assert_eq!(exit.to, [443, i]);
            assert_eq!(plans[&443].warps[i].to, [444, i]);
        }
        assert_eq!(museum.warps[2].to, [445, 0]);
        assert_eq!(plans[&445].warps[0].to, [444, 2]);
    }

    #[test]
    fn jadielle_doors_return_to_their_own_building() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        let town = &plans[&434];
        assert_eq!(town.warps.len(), 5);
        for (i, door) in town.warps.iter().enumerate() {
            assert_eq!(door.to, [435 + i, 0]);
            assert!(door.kind == Kind::Door);
            assert_eq!(plans[&door.to[0]].warps[0].to, [434, i]);
        }
    }

    #[test]
    fn center_preserves_native_interactions_and_checks_the_exit() {
        let plans = pallet_plans();
        let center = &plans[&439];
        assert!(center.pokemon_center);
        let encoded = encode(center, [0, 0]).unwrap();
        // One background event and two actors before the native exit.
        let start = 8 + 20 + 2 * 36;
        let mut native = vec![42; start + 24];
        native[4..8].copy_from_slice(&[1, 2, 1, 0]);
        native[start + 4..start + 20].copy_from_slice(&encoded[12..28]);
        let original = native.clone();
        redirect_center(&mut native, &encoded).unwrap();
        assert_eq!(&native[..start], &original[..start]);
        assert_eq!(&native[start..start + 4], &[178, 1, 4, 0]);
        assert_eq!(&native[start + 4..], &original[start + 4..]);
        native[start + 8] += 16;
        assert!(redirect_center(&mut native, &encoded).is_err());
        assert!(redirect_center(&mut native[..start], &encoded).is_err());
    }

    #[test]
    fn pallet_doors_use_matrix_coordinates_and_return_to_the_right_building() {
        let mut plans = pallet_plans();
        validate(&plans).unwrap();
        let town = encode(&plans[&428], [32, 64]).unwrap();
        assert_eq!(&town[..8], &[64, 0, 0, 0, 0, 0, 3, 0]);
        for (i, (x, z, zone)) in [(12u16, 4u16, 430u16), (21, 4, 432), (22, 12, 433)]
            .into_iter()
            .enumerate()
        {
            let door = &town[8 + 20 * i..];
            assert_eq!(&door[..2], &zone.to_le_bytes());
            assert_eq!(&door[4..6], &[2, 3]);
            assert_eq!(&door[8..10], &((32 + x) * 16 + 8).to_le_bytes());
            assert_eq!(&door[12..14], &((64 + z) * 16 + 8).to_le_bytes());
        }
        plans.get_mut(&432).unwrap().warps[0].to = [428, 0];
        assert!(validate(&plans).is_err());
    }

    #[test]
    fn lab_exit_spans_the_mat_and_requires_three_clear_approaches() {
        let mut plans = pallet_plans();
        let lab = plans.get_mut(&433).unwrap();
        let bytes = encode(lab, [0, 0]).unwrap();
        let exit = 8 + lab.npcs.len() * 36;
        assert_eq!(&bytes[exit..exit + 4], &[172, 1, 2, 0]); // town 428, third door
        assert_eq!(&bytes[exit + 14..exit + 18], &[3, 0, 1, 0]);
        for x in 6..=8 {
            lab.rows[11][x] = Cell::Auto(Blocked);
            assert!(lab.validate().is_err());
            lab.rows[11][x] = Cell::Auto(Grass);
        }
        lab.warps[0].width = 0;
        assert!(lab.validate().is_err());
    }

    #[test]
    fn raised_field_objects_require_support_and_keep_their_height() {
        let mut plans = pallet_plans();
        let lab = plans.get_mut(&433).unwrap();
        let index = lab.npcs.iter().position(|n| n.sprite == 200).unwrap();
        let bytes = encode(lab, [0, 0]).unwrap();
        let at = 8 + 36 * index + 32;
        assert_eq!(&bytes[at..at + 4], &65536i32.to_le_bytes());
        lab.npcs[index].at = [7, 7];
        assert!(lab.validate().is_err());
    }

    #[test]
    fn carpet_is_optional_but_requires_a_rectangle_and_a_texture() {
        let mut plans = pallet_plans();
        let lab = plans.get_mut(&433).unwrap();
        lab.rows.clear();
        lab.expand_room().unwrap();
        lab.rows.clear();
        lab.room.as_mut().unwrap().rug = Some([6, 6, 2, 2]);
        assert!(lab.expand_room().is_err());
    }

    #[test]
    fn stairs_need_a_free_landing_and_an_opposite_transition() {
        let mut plans = pallet_plans();
        for p in plans.values().filter(|p| !p.pokemon_center) {
            p.validate().unwrap();
        }
        let room = plans.get_mut(&431).unwrap();
        let [x, z] = room.warps[0].at;
        room.rows[z][x + 1] = Cell::Auto(Blocked);
        assert!(room.validate().is_err());
        room.warps[0].kind = Kind::Up;
        assert!(validate(&plans).is_err());
    }
}
