//! Native Black/White field events (a/1/2/5). Plan coordinates are local.
use super::*;

#[derive(Serialize, Deserialize, PartialEq, Clone, Copy)]
#[serde(rename_all = "snake_case")]
pub enum Kind {
    Door,
    DoorNorth,
    DoorEast,
    DoorWest,
    Exit,
    ExitWest,
    Up,
    Down,
    PadUp,
    PadDown,
    PadRight,
    PadLeft,
}

fn one_tile() -> usize {
    1
}

impl Kind {
    // Direction and transition type in the field event record.
    fn codes(self) -> [u8; 2] {
        match self {
            Self::Door => [2, 3],
            Self::DoorNorth | Self::PadDown => [1, 2],
            Self::PadUp => [2, 2],
            Self::DoorWest => [3, 2],
            Self::DoorEast => [4, 2],
            Self::Exit => [1, 1],
            Self::Up | Self::PadRight => [3, 2],
            Self::Down | Self::PadLeft | Self::ExitWest => [4, 2],
        }
    }
    fn reverse(self) -> Self {
        match self {
            Self::Door | Self::DoorNorth | Self::DoorEast | Self::DoorWest => Self::Exit,
            Self::Exit | Self::ExitWest => Self::Door,
            Self::Up => Self::Down,
            Self::Down => Self::Up,
            Self::PadUp => Self::PadDown,
            Self::PadDown => Self::PadUp,
            Self::PadRight => Self::PadLeft,
            Self::PadLeft => Self::PadRight,
        }
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Warp {
    pub at: [usize; 2],
    pub kind: Kind,
    pub(super) to: [usize; 2],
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
            let valid = plans.get(&zone).is_some_and(|dest| {
                let Some(back) = dest.warps.get(index) else {
                    return false;
                };
                // A side exit returns to the main exterior door. Re-entry
                // still leads to the primary exit of this same room.
                if w.kind == Kind::ExitWest {
                    return back.kind == Kind::Door
                        && back.to[0] == p.zone
                        && p.warps
                            .get(back.to[1])
                            .is_some_and(|entry| entry.kind == Kind::Exit && entry.to == w.to);
                }
                if back.to != [p.zone, i] {
                    return false;
                }
                let terrain = |plan: &Plan, warp: &Warp| {
                    let [x, z] = warp.at;
                    plan.rows.get(z)?.get(x).map(Cell::terrain)
                };
                match (terrain(p, w), terrain(dest, back)) {
                    // The eastern ladder emerges through a south-facing cliff opening.
                    (Some(CliffEntrance), Some(LadderUp)) => {
                        w.kind == Kind::Door && back.kind == Kind::Up
                    }
                    (Some(LadderUp), Some(CliffEntrance)) => {
                        w.kind == Kind::Up && back.kind == Kind::Door
                    }
                    (Some(LadderUp), Some(LadderDown)) | (Some(LadderDown), Some(LadderUp)) => {
                        // Each end has its own approach. Both can face west
                        // when the opposite side is against a cave wall.
                        matches!(w.kind, Kind::Up | Kind::Down)
                            && matches!(back.kind, Kind::Up | Kind::Down)
                    }
                    (Some(LadderUp | LadderDown), _) | (_, Some(LadderUp | LadderDown)) => false,
                    _ if w.kind == Kind::Exit => back.kind.reverse() == Kind::Exit,
                    _ => back.kind == w.kind.reverse(),
                }
            });
            if !valid {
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
    fn mall_portals_face_the_same_lobby() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        let city = &plans[&473];
        let center = city.mall.unwrap();
        assert_eq!(city.camera.as_ref().unwrap().orbit, center);
        let [x, z] = center;
        let mut exits = std::collections::BTreeSet::new();
        for at in [[x, z + 15], [x - 1, z - 17], [x - 16, z], [x + 15, z - 1]] {
            let door = city.warps.iter().find(|w| w.at == at).unwrap();
            assert_eq!(door.to[0], 481);
            assert!(exits.insert(door.to[1]));
        }
        city.validate().unwrap();
        plans[&481].validate().unwrap();
    }

    #[test]
    fn kanto_doors_match_the_visible_thresholds() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        for plan in plans.values() {
            for door in plan.warps.iter().filter(|w| w.kind == Kind::Door) {
                let [x, z] = door.at;
                if plan.mall.is_some_and(|[cx, cz]| [x, z] == [cx, cz + 15])
                    || plan.rows[z][x].terrain() == CliffEntrance
                {
                    assert!(!plan.validate().unwrap()[(z + 1) * plan.width() + x]);
                    continue;
                }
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
                    40985 => (0., 0.8),
                    0 | 42028 => (0., 1.75),
                    42017 => (0., 1.25),
                    42530 => (0., 3.),
                    42654 => (0., 3.75),
                    41247 => (0., 2.25),
                    42146 => (0.5, 3.25),
                    42142 => (0., 3.),
                    42145 => (0., 3.25),
                    43038 => (0., 2.25),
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
    fn power_plant_has_two_exits_and_one_entrance() {
        let mut plans = pallet_plans();
        validate(&plans).unwrap();
        let route = &plans[&509];
        assert_eq!(route.warps[1].at, [16, 50]);
        assert_eq!(route.warps[1].to, [511, 0]);
        let plant = &plans[&511];
        assert_eq!(plant.block_origin(3, 0), [32, 32]);
        assert_eq!(plant.warps[0].at, [12, 48]);
        assert_eq!(plant.warps[1].at, [7, 21]);
        assert_eq!(plant.warps[1].kind.codes(), [4, 2]);
        let blocked = plant.validate().unwrap();
        for [x, z] in [[11, 13], [54, 42], [31, 33], [39, 44]] {
            assert!(blocked[z * 64 + x]);
        }
        let route = plans.get_mut(&509).unwrap();
        route.shore_landings = vec![[16, 51]];
        assert!(route.validate().is_err());
        plans.get_mut(&511).unwrap().warps[1].to = [509, 0];
        assert!(validate(&plans).is_err());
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

    #[test]
    fn mount_moon_ladders_match_fire_red() {
        // pret/pokefirered, data/maps/MtMoon_{1F,B1F,B2F}/map.json, warp_events.
        // Match by position because Kenon uses a different warp order.
        let plans = pallet_plans();
        validate(&plans).unwrap();
        for (zone, [x, z], [u, v]) in [
            (455, [5, 6], [3, 3]),
            (455, [19, 14], [25, 4]),
            (455, [31, 16], [43, 21]),
            (456, [22, 18], [25, 21]),
            (456, [17, 5], [31, 11]),
            (456, [26, 36], [17, 31]),
            (456, [39, 4], [5, 10]),
        ] {
            let ladder = plans[&zone]
                .warps
                .iter()
                .find(|w| w.at == [x + 8, z + 12])
                .unwrap();
            let [dest, index] = ladder.to;
            assert_eq!(dest, zone + 1);
            assert_eq!(plans[&dest].warps[index].at, [u + 8, v + 12]);
        }
    }

    #[test]
    fn saffron_gym_requires_a_connected_pad_network() {
        let mut plans = pallet_plans();
        validate(&plans).unwrap();
        let gym = plans.get_mut(&477).unwrap();
        gym.validate().unwrap();
        let entrance = gym.warps.iter().position(|w| w.at == [18, 21]).unwrap();
        let partner = gym.warps[entrance].to[1];
        assert_eq!(gym.warps[partner].kind.codes(), [4, 2]);
        assert_eq!(gym.warps[entrance].kind.codes(), [3, 2]);
        // Isolate the entrance by redirecting both ends to themselves.
        gym.warps[entrance].to[1] = entrance;
        gym.warps[partner].to[1] = partner;
        assert!(gym.validate().is_err());
    }

    #[test]
    fn mount_moon_galleries_are_reachable_from_route_four() {
        // Follow every walkable tile and both ends of each ladder from the west entrance.
        let plans = pallet_plans();
        assert_eq!(plans[&452].warps[1].to, [455, 0]);
        assert_eq!(plans[&454].warps[0].to, [456, 7]);
        validate(&plans).unwrap();
        assert_connected(&plans, 455..=457, [455, 0], &[]);
    }

    #[test]
    fn rock_tunnel_connects_both_route_ten_entrances() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        let route = &plans[&509];
        route.validate().unwrap();
        for (at, index) in [([17, 28], 0), ([6, 79], 5)] {
            assert!(
                route
                    .warps
                    .iter()
                    .any(|w| w.at == at && w.to == [512, index])
            );
        }
        let ground = &plans[&512];
        for (i, (from, to)) in [
            ([53, 14], [46, 40]),
            ([12, 14], [41, 15]),
            ([28, 25], [35, 24]),
            ([53, 33], [10, 15]),
        ]
        .into_iter()
        .enumerate()
        {
            let ladder = &ground.warps[i + 1];
            assert_eq!(ladder.at, from);
            assert_eq!(ladder.to, [513, i]);
            assert_eq!(plans[&513].warps[i].at, to);
        }
        // Five floor tiles are enclosed by boulders in the atlas.
        let pockets = [
            (512, 39, 47),
            (513, 53, 14),
            (513, 39, 26),
            (513, 39, 27),
            (513, 40, 27),
        ];
        for entry in [0, 5] {
            assert_connected(&plans, 512..=513, [512, entry], &pockets);
        }
    }

    #[test]
    fn lavender_doors_and_tower_landings_are_connected() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        let town = &plans[&496];
        assert_eq!(town.west, Some(495));
        let route = &plans[&495];
        let west = route.validate().unwrap();
        let east = town.validate().unwrap();
        for row in 15..=17 {
            assert!(!west[(row + 1) * route.width() - 1] && !east[row * town.width()]);
        }
        let doors: Vec<_> = town.warps.iter().map(|w| w.to[0]).collect();
        assert_eq!(doors, [497, 502, 498, 499, 500, 501]);
        for zone in 502..=508 {
            let floor = &plans[&zone];
            // Validate every landing from the arrival tile, including the final flight.
            floor.validate().unwrap();
            assert_eq!(
                floor.warps[0].to,
                if zone == 502 { [496, 1] } else { [zone - 1, 1] }
            );
            if zone < 508 {
                assert_eq!(floor.warps[1].to, [zone + 1, 0]);
            }
        }
    }

    #[test]
    fn silph_floors_are_connected_from_the_lobby() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        let mut pads = 0;
        for zone in 481..=491 {
            let plan = &plans[&zone];
            let [_, _, width, height] = plan.room.as_ref().unwrap().bounds;
            let size = match zone {
                481..=485 => [36, 20],
                486..=489 => [31, 17],
                490 => [17, 17],
                _ => [17, 18],
            };
            assert_eq!([width, height], size);
            assert_eq!(plans[&494].warps[zone - 481].to[0], zone);
            pads += plan
                .warps
                .iter()
                .filter(|w| {
                    (481..=491).contains(&w.to[0])
                        && matches!(
                            w.kind,
                            Kind::PadUp | Kind::PadDown | Kind::PadLeft | Kind::PadRight
                        )
                })
                .count();
        }
        assert_eq!(pads, 34);
        assert_connected(&plans, (481..=491).chain([494]), [481, 0], &[]);
    }

    fn assert_connected(
        plans: &BTreeMap<usize, Plan>,
        zones: impl Iterator<Item = usize>,
        start: [usize; 2],
        isolated: &[(usize, usize, usize)],
    ) {
        let zones: std::collections::BTreeSet<_> = zones.collect();
        let mut free = std::collections::BTreeSet::new();
        let mut links = BTreeMap::<_, Vec<_>>::new();
        let approach = |zone: usize, index: usize| {
            let w = &plans[&zone].warps[index];
            let [x, z] = w.at;
            match w.kind {
                Kind::Exit | Kind::PadDown => (zone, x + w.width / 2, z - 1),
                Kind::Up | Kind::PadRight => (zone, x - 1, z),
                Kind::Down | Kind::PadLeft | Kind::ExitWest => (zone, x + 1, z),
                Kind::Door | Kind::PadUp => (zone, x, z + 1),
                Kind::DoorNorth => (zone, x, z - 1),
                Kind::DoorEast => (zone, x + 1, z),
                Kind::DoorWest => (zone, x - 1, z),
            }
        };
        for &zone in &zones {
            let p = &plans[&zone];
            for (i, blocked) in p.validate().unwrap().into_iter().enumerate() {
                if !blocked {
                    free.insert((zone, i % p.width(), i / p.width()));
                }
            }
            for npc in &p.npcs {
                free.remove(&(zone, npc.at[0], npc.at[1]));
            }
            for (i, w) in p.warps.iter().enumerate() {
                let [dest, idx] = w.to;
                if !zones.contains(&dest) {
                    continue;
                }
                links
                    .entry(approach(zone, i))
                    .or_default()
                    .push(approach(dest, idx));
            }
        }
        let mut todo = vec![approach(start[0], start[1])];
        while let Some(tile @ (zone, x, z)) = todo.pop() {
            if !free.remove(&tile) {
                continue;
            }
            todo.extend([
                (zone, x - 1, z),
                (zone, x + 1, z),
                (zone, x, z - 1),
                (zone, x, z + 1),
            ]);
            if let Some(next) = links.get(&tile) {
                todo.extend(next);
            }
        }
        assert_eq!(free, isolated.iter().copied().collect());
    }
}
