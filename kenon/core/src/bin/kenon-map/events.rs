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
    // Open doorsteps left by walking on toward the wall behind them.
    MatNorth,
    MatSouth,
    MatEast,
    MatWest,
    Ladder,
    LadderExit,
    Fall,
    Landing,
    Up,
    Down,
    DownEast,
    StairsNorth,
    StairsSouth,
    PadUp,
    PadDown,
    PadRight,
    PadLeft,
}

fn one_tile() -> usize {
    1
}

impl Kind {
    pub(super) fn is_mat(self) -> bool {
        matches!(self, Self::MatNorth | Self::MatSouth | Self::MatEast | Self::MatWest)
    }

    pub(super) fn approach(self) -> (isize, isize) {
        use Kind::*;
        match self {
            Ladder | LadderExit | Fall | Landing => (0, 0),
            Door | PadUp | StairsNorth | MatNorth => (0, 1),
            DoorNorth => (0, -1),
            DoorWest => (-1, 0),
            DoorEast => (1, 0),
            Exit | PadDown | StairsSouth | MatSouth => (0, -1),
            Up | DownEast | PadRight | MatEast => (-1, 0),
            Down | PadLeft | ExitWest | MatWest => (1, 0),
        }
    }

    // Direction and transition type in the field event record.
    fn codes(self) -> [u8; 2] {
        match self {
            // Native cave transition triggered by stepping onto the tile.
            Self::Ladder | Self::Fall | Self::Landing => [0, 6],
            // Also triggered by stepping, with the fade of an outdoor door.
            // Type 6 has its own fade and leaves that one black.
            Self::LadderExit => [0, 0],
            Self::Door => [2, 3],
            Self::DoorNorth | Self::PadDown | Self::StairsSouth => [1, 2],
            Self::PadUp | Self::StairsNorth => [2, 2],
            Self::DoorWest => [3, 2],
            Self::DoorEast => [4, 2],
            Self::Exit | Self::MatSouth => [1, 1],
            Self::MatNorth => [2, 1],
            Self::MatEast => [3, 1],
            Self::MatWest => [4, 1],
            Self::Up | Self::DownEast | Self::PadRight => [3, 2],
            Self::Down | Self::PadLeft | Self::ExitWest => [4, 2],
        }
    }
    fn reverse(self) -> Self {
        match self {
            Self::Door | Self::DoorNorth | Self::DoorEast | Self::DoorWest | Self::MatNorth => Self::Exit,
            Self::Exit | Self::ExitWest => Self::Door,
            Self::MatSouth => Self::MatNorth,
            Self::MatEast => Self::MatWest,
            Self::MatWest => Self::MatEast,
            Self::Ladder => Self::Ladder,
            Self::LadderExit => Self::Door,
            Self::Fall => Self::Landing,
            Self::Landing => Self::Fall,
            Self::Up => Self::Down,
            Self::Down | Self::DownEast => Self::Up,
            Self::StairsNorth => Self::StairsSouth,
            Self::StairsSouth => Self::StairsNorth,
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
    // Preserve inbound facing and exit indices when a script chooses the return.
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pub arrival_only: bool,
    // map.warp changes the destination zone, retaining a common door index.
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pub dynamic_exit: bool,
    #[serde(default = "one_tile")]
    pub width: usize,
}

impl Warp {
    /// Whether this warp leaves a cave for the open air.
    pub(super) fn daylight(&self, plan: &Plan) -> bool {
        self.kind == Kind::Exit
            && plan.room.is_none()
            && self.at[1] > 0
            && plan.rows.iter().flatten().any(|cell| cell.terrain() == CaveWall)
    }

    pub(super) fn cave_opening(&self, plan: &Plan) -> bool {
        let [x, z] = self.at;
        matches!(
            self.kind,
            Kind::PadUp | Kind::PadDown | Kind::PadLeft | Kind::PadRight
        ) && plan
            .rows
            .get(z)
            .and_then(|row| row.get(x))
            .is_some_and(|cell| cell.terrain() == CaveWall)
    }
}

#[derive(Serialize, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Npc {
    pub at: [usize; 2],
    pub sprite: u16,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub dir: Option<u16>,
    #[serde(skip_serializing_if = "Option::is_none")]
    pub sheet: Option<String>,
    #[serde(default)]
    pub elevation: f32,
    /// Stands on a scenery tile that stays closed to the player.
    #[serde(default, skip_serializing_if = "std::ops::Not::not")]
    pub on_blocked: bool,
}

pub fn validate(plans: &BTreeMap<usize, Plan>) -> Result<()> {
    for p in plans.values() {
        for (i, w) in p.warps.iter().enumerate() {
            let [zone, index] = w.to;
            let valid = plans.get(&zone).is_some_and(|dest| {
                let Some(back) = dest.warps.get(index) else {
                    return false;
                };
                if w.dynamic_exit && (w.kind != Kind::Exit || w.arrival_only) {
                    return false;
                }
                if w.kind == Kind::Door && back.kind == Kind::Exit && back.dynamic_exit {
                    return !w.arrival_only && i == back.to[1];
                }
                // A side exit returns to the main exterior door. Re-entry
                // still leads to the primary exit of this same room.
                if w.kind == Kind::ExitWest || (w.kind == Kind::Exit && back.to != [p.zone, i]) {
                    return back.kind == Kind::Door
                        && back.to[0] == p.zone
                        && p.warps
                            .get(back.to[1])
                            .is_some_and(|entry| entry.kind == Kind::Exit && entry.to == w.to);
                }
                let terrain = |plan: &Plan, warp: &Warp| {
                    let [x, z] = warp.at;
                    plan.rows.get(z)?.get(x).map(Cell::terrain)
                };
                // Several wrong turns can return to the same disabled arrival.
                // Its own record still has to identify one valid source.
                let cave_source = |plan: &Plan, warp: &Warp| {
                    (warp.kind == Kind::Fall && terrain(plan, warp) == Some(CavePit))
                        || warp.cave_opening(plan)
                };
                if back.kind == Kind::Landing && terrain(dest, back) == Some(CaveFloor) {
                    return cave_source(p, w);
                }
                // The red pad shares the entrance landing with the green pair.
                if p.saffron_gym() && w.at == [12, 17] && w.kind == Kind::PadLeft {
                    return zone == p.zone && back.at == [18, 22] && back.kind == Kind::PadRight;
                }
                if back.to != [p.zone, i] {
                    return false;
                }
                // The two station flights face west and turn back on themselves.
                if w.kind == Kind::PadLeft && back.kind == Kind::PadLeft
                    && [p, dest].iter().all(|plan| plan.hgss_land.as_ref().is_some_and(|land| land.bank == kenon_core::station::BANK))
                {
                    return true;
                }
                // Side entrances have an opposing door on the same axis.
                if matches!((w.kind, back.kind), (Kind::DoorEast, Kind::DoorWest)
                    | (Kind::DoorWest, Kind::DoorEast))
                {
                    return true;
                }
                if matches!((w.kind, back.kind), (Kind::MatNorth, Kind::MatSouth)) {
                    return true;
                }
                // A gatehouse door can open onto an outdoor doorstep.
                if matches!((w.kind, back.kind), (Kind::MatEast, Kind::PadLeft)
                    | (Kind::PadLeft, Kind::MatEast))
                {
                    return p.room.is_some() != dest.room.is_some();
                }
                match (terrain(p, w), terrain(dest, back)) {
                    (Some(CaveFloor), _) if w.kind == Kind::Landing => cave_source(dest, back),
                    (Some(Grass), Some(Grass))
                        if p.room.is_some()
                            && dest.room.is_some()
                            && matches!(w.kind, Kind::Fall | Kind::Landing) =>
                    {
                        back.kind == w.kind.reverse()
                    }
                    _ if matches!(w.kind, Kind::Fall | Kind::Landing)
                        || matches!(back.kind, Kind::Fall | Kind::Landing) =>
                    {
                        false
                    }
                    // A ladder can emerge through a south-facing cliff opening.
                    (Some(CliffEntrance), Some(LadderUp)) => {
                        w.kind == Kind::Door && back.kind == Kind::LadderExit
                    }
                    (Some(LadderUp), Some(CliffEntrance)) => {
                        w.kind == Kind::LadderExit && back.kind == Kind::Door
                    }
                    (Some(LadderUp | CaveLadderUp), Some(LadderDown | CaveLadderDown))
                    | (Some(LadderDown | CaveLadderDown), Some(LadderUp | CaveLadderUp)) => {
                        w.kind == Kind::Ladder && back.kind == Kind::Ladder
                    }
                    (Some(LadderUp | LadderDown | CaveLadderUp | CaveLadderDown), _)
                    | (_, Some(LadderUp | LadderDown | CaveLadderUp | CaveLadderDown)) => false,
                    _ if matches!(w.kind, Kind::Ladder | Kind::LadderExit)
                        || matches!(back.kind, Kind::Ladder | Kind::LadderExit) => false,
                    // A native two-wide landing can meet a side-facing stair upstairs.
                    _ if p.pokemon_center
                        && w.kind == Kind::StairsNorth
                        && back.kind == Kind::Down =>
                    {
                        true
                    }
                    _ if dest.pokemon_center
                        && back.kind == Kind::StairsNorth
                        && w.kind == Kind::Down =>
                    {
                        true
                    }
                    _ if w.kind == Kind::Exit => back.kind.reverse() == Kind::Exit,
                    _ if w.kind == Kind::Up && back.kind == Kind::DownEast => true,
                    _ => back.kind == w.kind.reverse(),
                }
            });
            if !valid {
                return Err(format!(
                    "Warp {}:{i} has no matching return at {zone}:{index}",
                    p.zone
                )
                .into());
            }
        }
    }
    Ok(())
}

// Grid connections leave the last two bytes of the rail union unused.
// Eidos uses 0x53 and a signed lateral offset in world units to draw the
// walk on the treads. Direction alone also matches doors, pads and ladders.
fn stair_hint(p: &Plan, w: &Warp) -> u16 {
    // Native lobbies already have slopes.
    if p.room.is_none() {
        return 0;
    }
    const STAIR: u16 = 0x5300;
    let model = match w.kind {
        Kind::StairsNorth | Kind::StairsSouth => return STAIR,
        Kind::Up | Kind::PadRight => 32771,
        Kind::Down | Kind::DownEast | Kind::PadLeft => 32772,
        _ => return 0,
    };
    let [x, z] = w.at;
    for prop in &p.props {
        let [left, top, width, depth] = prop.bounds;
        let west_up = prop.model == 32771 && prop.mirrored_stair && w.kind == Kind::PadLeft;
        if (prop.model == model || west_up)
            && (left..left + width).contains(&x)
            && (top..top + depth).contains(&z)
        {
            let lateral = ((prop.draw_z() - z as f32 - 0.5) * 16.).round() as i8;
            // Mirrored flights reverse the usual slope for this direction.
            let tag = if west_up || w.kind == Kind::DownEast { 0x5400 } else { STAIR };
            return tag | lateral as u8 as u16;
        }
    }
    // A custom stair mesh needs no model registration. Only ambiguous pads
    // require a known mesh to distinguish them from flat teleporters.
    match w.kind {
        Kind::Up | Kind::Down => STAIR,
        _ => 0,
    }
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
        // Stationary, default facing south, no script or story flag.
        let mut record = [0u16; 18];
        record[0] = i as u16;
        record[1] = n.sprite;
        record[6] = n.dir.unwrap_or(1);
        if record[6] > 3 {
            return Err(format!("Invalid NPC direction in zone {}", p.zone).into());
        }
        record[14] = (origin_x + x) as u16;
        record[15] = (origin_z + z) as u16;
        // Field objects placed on furniture use signed 16.16 tile heights.
        let height = ((n.elevation + p.level(x, z)) * 65536.).round() as i32;
        record[16] = height as u16;
        record[17] = (height >> 16) as u16;
        out.extend(record.into_iter().flat_map(u16::to_le_bytes));
    }
    for w in &p.warps {
        let [x, z] = w.at;
        // A disabled exit remains a valid arrival point by index.
        let destination = if w.kind == Kind::Landing || w.arrival_only {
            [u16::MAX as usize; 2]
        } else {
            w.to
        };
        for value in destination {
            out.extend(u16::try_from(value)?.to_le_bytes());
        }
        // An arrival in the middle of a room has no facing door. Pair it
        // with a step on the threshold, otherwise the field stays faded out.
        let (x, z, codes) = if w.cave_opening(p) {
            let (dx, dz) = w.kind.approach();
            (
                x.checked_add_signed(dx).ok_or("Doorstep outside the map")?,
                z.checked_add_signed(dz).ok_or("Doorstep outside the map")?,
                Kind::Ladder.codes(),
            )
        } else if w.kind == Kind::DoorEast && p.side_door([x, z]) {
            // The leaf on the west wall swings open like a north door.
            (x, z, [4, 3])
        } else if w.kind == Kind::PadUp && p.props.iter().any(|q| q.bounds[..2] == w.at && p.wall_door(q)) {
            // Black opens every cabin door of the Royal Unova.
            (x, z, Kind::Door.codes())
        } else {
            (x, z, w.kind.codes())
        };
        out.extend(codes);
        for value in [
            0,
            (x + origin_x) * 16 + 8,
            if p.ground.is_some() {
                // A pad at the foot of stairs triggers from the last tread.
                // The blocked tile beyond it can have a different elevation.
                let height = if w.kind == Kind::PadDown && z > 0 && p.rows[z - 1][x].terrain() == Stairs {
                    p.level(x, z - 1)
                } else {
                    p.level(x, z)
                };
                (height * 16.).round() as usize
            } else if !p.north_flights.is_empty() || p.hgss_interior() {
                p.tile_height(x, z) * 16
            } else if p
                .rows
                .get(z)
                .and_then(|r| r.get(x))
                .is_some_and(|c| matches!(c.terrain(), CaveLadderUp | CaveLadderDown))
            {
                16
            } else {
                0
            },
            (z + origin_z) * 16 + 8,
            w.width,
            1,
            stair_hint(p, w) as usize,
        ] {
            out.extend(u16::try_from(value)?.to_le_bytes());
        }
    }
    out.extend([0; 4]);
    Ok(out)
}

// Retain the native staff, counter interactions and trailing script triggers.
// Insert the optional upper landing before the native script triggers.
pub fn redirect_center(zone: usize, native: &mut Vec<u8>, encoded: &[u8]) -> Result<()> {
    let counts = native.get(4..8).ok_or("Missing Pokémon Center header")?;
    let offset = 8 + 20 * counts[0] as usize + 36 * counts[1] as usize;
    if counts[2] != 1 || native.get(offset + 4..offset + 20) != Some(&encoded[12..28]) {
        return Err("Unexpected Pokémon Center exit".into());
    }
    if encoded[6] == 2 {
        let mut landing = encoded[28..48].to_vec();
        // Each staircase in block 489 rises three tiles above the lobby.
        landing[10..12].copy_from_slice(&48u16.to_le_bytes());
        let size = u32::from_le_bytes(native[..4].try_into()?)
            .checked_add(20)
            .ok_or("Invalid Pokémon Center event size")?;
        native.splice(offset + 20..offset + 20, landing);
        native[6] = 2;
        native[..4].copy_from_slice(&size.to_le_bytes());
    }
    native[offset..offset + 4].copy_from_slice(&encoded[8..12]);

    // center_visitors.lua gives this NPC a local dialogue about free healing.
    if zone == 439 {
        return Ok(());
    }
    // The native backpacker talks about White Forest. Keep all service NPC IDs.
    let actors = 8 + 20 * native[4] as usize;
    if let Some(index) = native[actors..offset].chunks_exact(36).position(|npc| {
        npc[..4] == [7, 0, 48, 0] && npc[28..32] == [4, 0, 14, 0]
    }) {
        let start = actors + index * 36;
        let size = u32::from_le_bytes(native[..4].try_into()?)
            .checked_sub(36)
            .ok_or("Invalid Pokémon Center event size")?;
        native.drain(start..start + 36);
        native[5] -= 1;
        native[..4].copy_from_slice(&size.to_le_bytes());
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    fn pallet_plans() -> BTreeMap<usize, Plan> {
        read_plans(&Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans")).unwrap()
    }

    #[test]
    fn ember_summit_exit_matches_the_last_step() {
        let mut plan = pallet_plans().remove(&874).unwrap();
        let blocked = plan.validate().unwrap();
        plan.ground = relief::solve(&plan, &blocked).unwrap();
        let events = encode(&plan, [0, 0]).unwrap();
        let height = u16::from_le_bytes([events[18], events[19]]);
        assert_eq!(height, (plan.level(15, 25) * 16.).round() as u16);
        assert_eq!(height, 4);
    }

    #[test]
fn a_cave_exit_shows_daylight() {
    let mut plan = Plan::blank();
    let exit: Warp = serde_json::from_str(r#"{"at": [5, 20], "kind": "exit", "to": [1, 0]}"#).unwrap();
    assert!(!exit.daylight(&plan));
    plan.rows[21][5] = super::Cell::Auto(CaveWall);
    assert!(exit.daylight(&plan));
}

#[test]
    fn saffron_station_connects_to_the_platform_and_back() {
        let plans = pallet_plans();
        let door = &plans[&473].warps[20];
        assert_eq!(door.at, [10, 16]);
        assert_eq!(door.to, [981, 0]);
        assert_eq!(plans[&981].warps[0].to, [473, 20]);
        assert_eq!(plans[&981].warps[1].to, [982, 0]);
        assert_eq!(plans[&982].warps[0].to, [981, 1]);
        assert!(matches!(plans[&982].camera, Some(crate::FieldCamera::Platform([17, 12]))));
    }

    #[test]
    fn saffron_has_four_silph_exits_and_a_north_facing_camera() {
        let plans = pallet_plans();
        let city = &plans[&473];
        assert!(matches!(
            city.camera,
            Some(crate::FieldCamera::Tilt([23, 23, 34, 30]))
        ));
        assert!(city.mall.is_none() && city.ring_road.is_none());
        let club_door = &city.warps[4];
        assert!(club_door.kind == Kind::Door);
        assert_eq!(club_door.at, [18, 50]);
        assert_eq!(club_door.to, [478, 0]);
        assert_eq!(plans[&478].warps[0].to, [473, 4]);
        let portals: std::collections::BTreeSet<_> = city.warps.iter()
            .filter(|w| w.to[0] == 481)
            .map(|w| w.to[1])
            .collect();
        assert_eq!(portals, [0, 3, 4, 5].into_iter().collect());
        let lobby = &plans[&481];
        assert!(lobby.silph_lobby());
        assert!(!lobby.props.iter().any(|prop| prop.model == 32804));
        for (index, kind) in [(0, Kind::Exit), (3, Kind::Door), (4, Kind::DoorEast), (5, Kind::DoorWest)] {
            let w = &lobby.warps[index];
            assert!(w.kind == kind);
            assert_eq!(w.to[0], city.zone);
            assert_eq!(city.warps[w.to[1]].to, [481, index]);
        }
        assert_eq!(lobby.tile_height(11, 13), 1);
        assert_eq!(lobby.tile_height(3, 11), 2);
        assert_eq!(lobby.tile_height(19, 11), 2);
        validate(&plans).unwrap();
    }

    #[test]
    fn interior_door_faces_are_flush_with_their_wall() {
        let plans = pallet_plans();
        for plan in plans.values() {
            let Some(room) = &plan.room else { continue };
            if plan.hgss_interior() {
                continue; // Imported lands have their own wall geometry.
            }
            for p in &plan.props {
                if p.passable || !matches!(p.model, 33709 | 53311 | 39847 | 40985) {
                    continue;
                }
                if plan.side_door([p.bounds[0], p.bounds[1]]) {
                    let [x, _, z] = plan.prop_position(p);
                    assert!((0.01..0.18).contains(&(x + 0.138 - p.bounds[0] as f32 - 1.)));
                    assert!((z + 0.554 - p.bounds[1] as f32 - 0.5).abs() < 0.02);
                    continue;
                }
                let [left, mut row, width, _] = p.bounds;
                row += usize::from(plan.wall_door(p));
                let [x, _, z] = plan.prop_position(p);
                let (center, front) = match p.model {
                    33709 => (x + 0.5, z + 0.375),
                    53311 => (x, z),
                    39847 => (x - 0.554, z + 0.138),
                    _ => (x - 0.5, z + 0.125),
                };
                assert!((center - (left as f32 + width as f32 / 2.)).abs() < 0.02, "{}", plan.name);
                for col in left..left + width {
                    assert!(room.back_row(col) == Some(row) || room.cutouts.iter().any(|&[a,b,w,h]| {
                        (a..a+w).contains(&col) && b+h == row
                    }), "{}", plan.name);
                    let wall = row as f32 - crate::mesh::WALL_INSET;
                    assert!((0.01..0.18).contains(&(front - wall)), "{}", plan.name);
                }
            }
        }
    }

    #[test]
    fn wall_doors_leave_the_floor_in_front_open() {
        let plans = pallet_plans();
        let mut doors = 0;
        for plan in plans.values().filter(|p| p.props.iter().any(|q| p.wall_door(q))) {
            let blocked = plan.validate().unwrap();
            for p in plan.props.iter().filter(|p| plan.wall_door(p)) {
                let [x, z, _, _] = p.bounds;
                let warp = plan.warps.iter().find(|w| w.at == [x, z])
                    .unwrap_or_else(|| panic!("{}: no warp at {x},{z}", plan.name));
                let (dx, dz) = warp.kind.approach();
                let front = z.checked_add_signed(dz).unwrap() * plan.width() + x.checked_add_signed(dx).unwrap();
                assert!(blocked[z * plan.width() + x] && !blocked[front], "{}", plan.name);
                doors += 1;
            }
        }
        assert!(doors >= 29);
        // The player walks past the cabin doors along the wall.
        let hall = &plans[&660];
        let blocked = hall.validate().unwrap();
        assert!((4..=20).all(|x| !blocked[3 * hall.width() + x]));
    }

    #[test]
    fn the_liner_deck_door_hangs_on_the_west_wall() {
        let plans = pallet_plans();
        let hall = &plans[&674];
        let door = &hall.warps[1];
        assert!(door.kind == Kind::DoorEast && hall.side_door(door.at));
        assert_eq!(door.to, [675, 0]);
        // Reached by walking west, with the native swing of a door.
        let event = &encode(hall, [0, 0]).unwrap()[8 + 20..][..20];
        assert_eq!(event[4..6], [4, 3]);
        assert!(!hall.validate().unwrap()[5 * hall.width() + 4]);
    }

    #[test]
    fn hgss_walls_stop_at_the_lab_sides_and_museum_portico() {
        let plans = pallet_plans();
        let town = &plans[&428];
        let blocked = town.validate().unwrap();
        for z in 9..=12 {
            for x in 18..=26 {
                assert_eq!(blocked[z * town.width() + x], (19..=25).contains(&x));
            }
        }
        let museum = &plans[&443];
        let blocked = museum.validate().unwrap();
        for z in 31..=32 {
            for x in 34..=44 {
                assert_eq!(blocked[z * museum.width() + x], (38..=40).contains(&x));
            }
        }
    }

    #[test]
    fn kanto_doors_match_the_visible_thresholds() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        for plan in plans.values() {
            for door in plan.warps.iter().filter(|w| w.kind == Kind::Door) {
                let [left, z] = door.at;
                let x = left + door.width / 2;
                // The League entrance is part of the land model.
                if plan.league_land().is_some() {
                    assert_eq!(door.at, [6, 3]);
                    assert_eq!(plan.tile_height(6, 3), 2);
                    assert!(plan.room.as_ref().unwrap().invisible_walls.contains(&door.at));
                    assert!(!plan.validate().unwrap()[4 * plan.width() + 6]);
                    continue;
                }
                // The gift shop door is half a tile west of the model pivot.
                if door.to == [984, 0] {
                    let shop = plan.props.iter().find(|p| p.model == 49444).unwrap();
                    assert_eq!([x as f32 + 0.5, z as f32 + 0.5], [shop.at[0] - 0.5, shop.at[1] + 1.]);
                }
                // Imported lands keep HeartGold's facades and door tiles.
                if plan.hgss_land.is_some() {
                    assert!(!plan.validate().unwrap()[(z + 1) * plan.width() + x]);
                    continue;
                }
                // The tomb mesh centres its skull directly on the door warp.
                if let Some(room) = plan.room.as_ref().filter(|r| r.tomb.is_some()) {
                    assert_eq!(z, room.bounds[1]);
                    assert!(room.invisible_walls.contains(&door.at));
                    assert!(!plan.validate().unwrap()[(z + 1) * plan.width() + x]);
                    continue;
                }
                // The 8×6 cave mesh has its opening on the fifth column of the south edge.
                let cave = x >= 4 && z >= 5 && plan.rows[z - 5][x - 4].terrain() == Cave;
                if cave
                    || plan.mall.is_some_and(|[cx, cz]| [x, z] == [cx, cz + 15])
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
                    .unwrap_or_else(|| panic!("{}: no facade at {x},{z}", plan.name));
                // From the model pivot to the centre of its entrance, in tiles.
                // The two house meshes have an asymmetric front (mailbox on the left).
                let (dx, dz) = match facade.model {
                    53311 => (0., 0.),
                    39847 => (0., 0.),
                    4 | 5 => (-0.5, 1.25),
                    6 => (0., 1.),
                    // Land 303 has a recessed north wall at z = 2.5.
                    40985 if plan.silph_lobby() => (-0.46875, -0.125),
                    40985 => (0., 0.),
                    // The League's north thresholds use a reversed entry mat.
                    32769 if plan.room.is_some() => (0., 0.),
                    0 | 42028 => (0., 1.75),
                    42017 => (0., 1.25),
                    42530 => (0., 3.),
                    // The department store has two separate door leaves.
                    42654 if plan.zone == 575 => {
                        let leaf = plan
                            .props
                            .iter()
                            .find(|p| p.model == 41132 && p.bounds == [x, z, 1, 1] && p.passable)
                            .unwrap();
                        assert_eq!(leaf.at[0], x as f32 + 0.5);
                        assert_eq!(leaf.at[1].floor(), z as f32);
                        (if leaf.at[0] < facade.at[0] { -2. } else { 2. }, 3.75)
                    }
                    42654 => (0., 3.75),
                    42528 => (0., 2.5),
                    43421 => (0., 1.75),
                    41247 => (0., 2.25),
                    42146 => (0.5, 3.25),
                    // HGSS thresholds measured from the model pivots after scaling.
                    49239 => (0., 1.),
                    49367 => (-0.5, 1.125),
                    49369 => (-0.5, 1.625),
                    49371 | 49452 => (0., 1.75),
                    49392 => (-0.3125, 0.75),
                    49393 => (0., 1.375),
                    49395 => (-0.375, 0.625),
                    49397 | 49436 | 49446 | 49466 => (0., 1.5),
                    49402 | 49407 => (0., 1.5),
                    49403 | 49410 => (-0.5, 0.75),
                    49408 => (0., 2.),
                    49409 => (0., 3.1875),
                    49428 | 49444 => (-0.5, 1.),
                    49430 => (0., 1.),
                    49432 => (-0.4375, 1.),
                    49445 => (0., 3.),
                    49449 | 49451 => (-0.375, 1.125),
                    49453 => (-0.625, -0.0625),
                    49465 => (-0.75, 1.),
                    50432 => (0., 0.875),
                    // HGSS Viridian: east house, north house, school and gym.
                    49194 => (0., 4.5),
                    49467 => (-0.5, 1.),
                    49468 => (0., 1.),
                    49469 => (0., 0.75),
                    49470 => (0., 1.5),
                    42142 | 57360 => (0., 3.),
                    42145 => (0., 3.25),
                    43038 => (0., 2.25),
                    41637 if facade.bounds[3] == 4 => (0.5, 1.875),
                    41637 => (0.5, 1.5),
                    41639 => {
                        assert_eq!(door.width, 3, "{}", plan.name);
                        (1., 3.)
                    }
                    42025 => (0., 4.),
                    id => panic!("Check the door position for model {id}"),
                };
                assert_eq!(
                    facade.rotation(),
                    if facade.model == 32769 { 180. } else { 0. }
                );
                assert_eq!(
                    [facade.at[0] + dx, facade.at[1] + dz],
                    [x as f32 + 0.5, z as f32 + 0.5],
                    "{}: model {}",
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
    fn museum_tree_blocks_only_the_east_entrance() {
        let mut plans = pallet_plans();
        let town = plans.get_mut(&443).unwrap();
        town.validate().unwrap();
        // Simulate the solid tree placed by pewter.lua before Cut.
        town.rows[31][48] = Cell::Auto(Blocked);
        assert_eq!(town.validate().unwrap_err().to_string(), "Unreachable warp at (46, 30)");
        town.warps.remove(1);
        town.validate().unwrap();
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
    fn viridian_doors_return_to_their_own_building() {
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
    fn fuchsia_center_has_two_clear_approaches_and_a_blocked_stairwell() {
        let mut plans = pallet_plans();
        validate(&plans).unwrap();
        let upstairs = plans.get_mut(&724).unwrap();
        let blocked = upstairs.validate().unwrap();
        for x in 12..=13 {
            assert!(!blocked[10 * 32 + x]);
            assert!(blocked[11 * 32 + x] && blocked[12 * 32 + x]);
        }
        upstairs.warps[0].width = 1;
        assert!(upstairs.validate().is_err());
    }

    #[test]
    fn center_landing_precedes_native_triggers() {
        let plans = pallet_plans();
        let center = &plans[&625];
        let encoded = encode(center, [0, 0]).unwrap();
        let mut native = encoded[..28].to_vec();
        native[6] = 1;
        native[7] = 1;
        native.splice(28..28, [42; 16]);
        native[..4].copy_from_slice(&40u32.to_le_bytes());
        let original = native.clone();
        redirect_center(center.zone, &mut native, &encoded).unwrap();
        assert_eq!(&native[..8], &[60, 0, 0, 0, 0, 0, 2, 1]);
        assert_eq!(&native[8..28], &encoded[8..28]);
        assert_eq!(&native[28..38], &encoded[28..38]);
        assert_eq!(&native[38..40], &48u16.to_le_bytes());
        assert_eq!(&native[40..48], &encoded[40..48]);
        assert_eq!(&native[48..], &original[28..]);
        assert_eq!(plans[&724].warps[0].to, [625, 1]);
    }

    #[test]
    fn vermilion_stair_preserves_the_native_exit_and_script_table() {
        let plans = pallet_plans();
        let center = &plans[&547];
        assert_eq!(center.chunks, [489]);
        let encoded = encode(center, [0, 0]).unwrap();
        let mut native = encoded[..28].to_vec();
        native[..4].copy_from_slice(&24u32.to_le_bytes());
        native[6] = 1;
        native.extend([4, 0, 155, 40, 0, 0, 0, 0]);
        let original = native.clone();
        redirect_center(center.zone, &mut native, &encoded).unwrap();
        assert_eq!(&native[..8], &[44, 0, 0, 0, 0, 0, 2, 0]);
        assert_eq!(&native[8..28], &original[8..28]);
        assert_eq!(&native[28..34], &[210, 2, 0, 0, 2, 2]);
        assert_eq!(&native[36..44], &[200, 0, 48, 0, 104, 0, 2, 0]);
        assert_eq!(&native[48..], &original[28..]);
        assert_eq!(plans[&722].warps[0].to, [547, 1]);
    }

    #[test]
    fn center_removes_only_the_white_forest_backpacker() {
        let plans = pallet_plans();
        let center = &plans[&447];
        let encoded = encode(center, [0, 0]).unwrap();
        let mut native = encoded[..28].to_vec();
        native[..8].copy_from_slice(&[96, 0, 0, 0, 0, 2, 1, 0]);
        let mut backpacker = [0; 36];
        backpacker[..4].copy_from_slice(&[7, 0, 48, 0]);
        backpacker[28..32].copy_from_slice(&[4, 0, 14, 0]);
        native.splice(8..8, backpacker);
        native.splice(8..8, [42; 36]);
        native.extend([99; 8]);

        let mut viridian = native.clone();
        let local = encode(&plans[&439], [0, 0]).unwrap();
        redirect_center(439, &mut viridian, &local).unwrap();
        assert_eq!(viridian[5], 2);
        assert_eq!(&viridian[44..80], &backpacker);

        redirect_center(center.zone, &mut native, &encoded).unwrap();
        assert_eq!(&native[..8], &[80, 0, 0, 0, 0, 1, 2, 0]);
        assert_eq!(&native[8..44], &[42; 36]);
        assert_eq!(&native[44..64], &encoded[8..28]);
        assert_eq!(&native[84..], &[99; 8]);
    }

    #[test]
    fn center_preserves_native_interactions_and_checks_the_exit() {
        let mut plans = pallet_plans();
        // Exercise the one-exit variant without a communication floor.
        let center = plans.get_mut(&439).unwrap();
        center.warps.truncate(1);
        assert!(center.pokemon_center);
        let encoded = encode(center, [0, 0]).unwrap();
        // One background event and two actors before the native exit.
        let start = 8 + 20 + 2 * 36;
        let mut native = vec![42; start + 24];
        native[4..8].copy_from_slice(&[1, 2, 1, 0]);
        native[start + 4..start + 20].copy_from_slice(&encoded[12..28]);
        let original = native.clone();
        redirect_center(center.zone, &mut native, &encoded).unwrap();
        assert_eq!(&native[..start], &original[..start]);
        assert_eq!(&native[start..start + 4], &[178, 1, 4, 0]);
        assert_eq!(&native[start + 4..], &original[start + 4..]);
        native[start + 8] += 16;
        assert!(redirect_center(center.zone, &mut native, &encoded).is_err());
        assert!(redirect_center(center.zone, &mut native[..start].to_vec(), &encoded).is_err());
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
    fn school_pupils_face_north_and_teacher_defaults_to_south() {
        let mut school: Plan = serde_json::from_str(include_str!(
            "../../../../../maps/plans/viridian-school.json"
        )).unwrap();
        school.expand_room().unwrap();
        let bytes = encode(&school, [0, 0]).unwrap();
        for (i, dir) in [1u16, 0, 0].into_iter().enumerate() {
            let at = 8 + 36 * i + 12;
            assert_eq!(&bytes[at..at + 2], &dir.to_le_bytes());
        }
        school.npcs[1].dir = Some(4);
        assert!(encode(&school, [0, 0]).is_err());
    }

    #[test]
    fn raised_field_objects_require_support_and_keep_their_height() {
        let mut plans = pallet_plans();
        let lab = plans.get_mut(&433).unwrap();
        let index = lab.npcs.len();
        lab.npcs.push(Npc {
            sprite: 200,
            dir: None,
            at: [5, 2],
            elevation: 1.,
            sheet: None,
            on_blocked: false,
        });
        let bytes = encode(lab, [0, 0]).unwrap();
        let at = 8 + 36 * index + 32;
        assert_eq!(&bytes[at..at + 4], &65536i32.to_le_bytes());
        lab.npcs[index].at = [7, 7];
        assert!(lab.validate().is_err());
    }

    #[test]
    fn people_stand_on_blocked_tiles_only_when_the_plan_says_so() {
        let mut plans = pallet_plans();
        let lab = plans.get_mut(&433).unwrap();
        let index = lab.npcs.len();
        lab.npcs.push(Npc {
            sprite: 64,
            dir: None,
            at: [5, 2],
            elevation: 0.,
            sheet: None,
            on_blocked: false,
        });
        assert!(lab.validate().is_err());
        lab.npcs[index].on_blocked = true;
        lab.validate().unwrap();
        // The option describes a blocked tile. It is a mistake anywhere else.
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
    fn side_stairs_leave_the_adjacent_row_walkable() {
        let mut plans = pallet_plans();
        validate(&plans).unwrap();
        for (zone, left) in [(430, 12), (431, 9)] {
            let room = plans.get_mut(&zone).unwrap();
            let blocked = room.validate().unwrap();
            for x in left..left + 2 {
                assert!(blocked[3 * room.width() + x]);
                assert!(!blocked[4 * room.width() + x]);
                assert!(!room.warps.iter().any(|w| w.at == [x, 4]));
            }
            let stair = room
                .props
                .iter_mut()
                .find(|p| p.bounds == [left, 3, 2, 1])
                .unwrap();
            stair.bounds[3] = 2;
            assert!(room.validate().is_err());
        }
    }

    #[test]
    fn cinnabar_lab_stairs_open_toward_the_landing() {
        let plans = pallet_plans();
        for zone in 730..=732 {
            let room = &plans[&zone];
            let stair = room.props.iter().find(|p| p.model == 32772).unwrap();
            assert!(stair.side_stair() && !stair.mirrored_stair, "zone {zone}");
            let [x, z, _, _] = stair.bounds;
            assert!(room.warps.iter().any(|w| w.kind == Kind::Down && w.at == [x + 1, z]));
        }
    }

    #[test]
    fn stair_metadata_follows_models_and_leaves_other_transitions_flat() {
        let plans = pallet_plans();
        for p in plans.values() {
            let encoded = encode(p, [0, 0]).unwrap();
            for (i, w) in p.warps.iter().enumerate() {
                let offset = 8 + 36 * p.npcs.len() + 20 * i + 18;
                let tagged = matches!(encoded[offset + 1], 0x53 | 0x54);
                match w.kind {
                    Kind::Up | Kind::Down | Kind::DownEast | Kind::StairsNorth | Kind::StairsSouth => {
                        assert_eq!(tagged, p.room.is_some(), "zone {}", p.zone);
                    }
                    Kind::PadLeft | Kind::PadRight => {}
                    _ => assert!(!tagged),
                }
            }
        }
        let rocket = &plans[&586];
        assert_eq!(stair_hint(rocket, &rocket.warps[0]), 0x54fa);
        for (zone, index) in [(586, 2), (586, 3), (587, 3), (588, 1)] {
            let plan = &plans[&zone];
            let stair = &plan.warps[index];
            assert!(stair.kind == Kind::DownEast);
            assert_eq!(stair_hint(plan, stair), 0x5400);
        }
        assert_eq!(stair_hint(rocket, &rocket.warps[1]), 0);
        let house = &plans[&430];
        assert_eq!(stair_hint(house, &house.warps[1]), 0x53fa);
    }

    #[test]
    fn new_room_stairs_work_without_registering_models_or_zones() {
        let mut room = pallet_plans().remove(&430).unwrap();
        room.zone = 999;
        room.props.clear();
        let mut warp = room.warps.remove(1);
        for kind in [Kind::Up, Kind::Down, Kind::StairsNorth, Kind::StairsSouth] {
            warp.kind = kind;
            assert_eq!(stair_hint(&room, &warp), 0x5300);
        }
        for kind in [Kind::PadLeft, Kind::PadRight, Kind::DoorWest, Kind::Ladder] {
            warp.kind = kind;
            assert_eq!(stair_hint(&room, &warp), 0);
        }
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
            for (id, warp) in [(zone, ladder), (dest, &plans[&dest].warps[index])] {
                let plan = &plans[&id];
                let [a, b] = warp.at;
                assert_eq!(warp.kind.codes(), [0, 6]);
                assert!(!plan.validate().unwrap()[b * plan.width() + a]);
            }
            assert_eq!(plans[&dest].warps[index].at, [u + 8, v + 12]);
        }
    }

    #[test]
    fn ladders_open_from_every_side() {
        let mut plans = pallet_plans();
        for plan in plans.values() {
            for w in &plan.warps {
                let cell = plan.rows.get(w.at[1]).and_then(|row| row.get(w.at[0]));
                if cell.is_some_and(|c| {
                    matches!(c.terrain(), LadderUp | LadderDown | CaveLadderUp | CaveLadderDown)
                }) {
                    // Both ends of a passage must use the same kind of fade.
                    let outside = plans[&w.to[0]].warps[w.to[1]].kind == Kind::Door;
                    let codes = if outside { [0, 0] } else { [0, 6] };
                    assert_eq!(w.kind.codes(), codes, "zone {} {:?}", plan.zone, w.at);
                }
            }
        }
        for kind in [Kind::Up, Kind::Ladder] {
            plans.get_mut(&512).unwrap().warps[0].kind = kind;
            assert!(validate(&plans).is_err());
        }
    }

    #[test]
    fn saffron_gym_requires_a_connected_pad_network() {
        let mut plans = pallet_plans();
        validate(&plans).unwrap();
        let gym = plans.get_mut(&477).unwrap();
        gym.validate().unwrap();
        let entrance = gym.warps.iter().position(|w| w.at == [18, 22]).unwrap();
        assert_eq!(gym.warps.len(), 32); // exit, 30 green pads and red return
        let red = gym.warps.iter().find(|w| w.at == [12, 17]).unwrap();
        assert_eq!(red.to, [477, entrance]);
        assert_eq!(gym.tile_height(15, 15), 2);
        assert_eq!(gym.tile_height(5, 15), 1);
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
            assert!(route
                .warps
                .iter()
                .any(|w| w.at == at && w.to == [512, index]));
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
    fn celadon_portals_and_route_approaches() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        let town = &plans[&575];
        let blocked = town.validate().unwrap();
        for row in 0..64 {
            assert_eq!(!blocked[row * 64], (42..=44).contains(&row));
            assert_eq!(!blocked[row * 64 + 63], (16..=18).contains(&row));
        }
        let doors: Vec<_> = town.warps.iter().map(|w| w.to[0]).collect();
        assert_eq!(
            doors,
            [576, 582, 582, 584, 585, 595, 595, 596, 597, 598, 599]
        );
        assert_eq!(plans[&596].chunks, [489]);
        let mut seen = std::collections::BTreeSet::new();
        let mut todo = vec![575];
        while let Some(zone) = todo.pop() {
            if seen.insert(zone) {
                let plan = &plans[&zone];
                // The native center has no generated terrain rows.
                if !plan.pokemon_center {
                    plan.validate().unwrap();
                }
                todo.extend(plan.warps.iter().map(|w| w.to[0]));
            }
        }
        assert_eq!(seen, (575..=599).chain([723]).collect());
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
        let house = &plans[&499];
        assert!(house.name_rater());
        assert_eq!(house.warps[0].to, [496, 3]);
        assert_eq!(house.warps[0].at, [5, 8]);
        let blocked = house.validate().unwrap();
        for [x, z] in [[5, 3], [5, 5], [4, 4], [5, 4], [6, 4], [2, 7], [8, 7]] {
            assert!(blocked[z * house.width() + x]);
        }
        for [x, z] in [[5, 7], [5, 6], [3, 4], [7, 4]] {
            assert!(!blocked[z * house.width() + x]);
        }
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
    fn transport_cabins_share_one_native_threshold() {
        let plans = pallet_plans();
        for zone in [494, 583, 590, 828, 966] {
            let cabin = &plans[&zone];
            if zone != 828 {
                assert_eq!(cabin.warps.len(), 1);
                let exit = &cabin.warps[0];
                assert!(exit.kind == Kind::Exit && exit.dynamic_exit && !exit.arrival_only);
                let mut count = 0;
                for plan in plans.values() {
                    for (i, w) in plan.warps.iter().enumerate().filter(|(_,w)| w.to[0] == zone) {
                        assert!(w.kind == Kind::Door && i == exit.to[1] && w.to[1] == 0);
                        assert!(plan.props.iter().any(|p| p.model == 53311 && p.bounds[..2] == w.at));
                        count += 1;
                    }
                }
                assert_eq!(count, match zone {494 => 11, 583 => 5, 590 => 3, _ => 2});
                continue;
            }
            let encoded = encode(cabin, [0, 0]).unwrap();
            let start = 8 + 36 * cabin.npcs.len();
            for (i, w) in cabin.warps.iter().enumerate() {
                let offset = start + i * 20;
                assert_eq!(&encoded[offset..offset+4], &[255; 4]);
                assert_eq!(&encoded[offset+4..offset+6], &w.kind.codes());
                assert!(!plans[&w.to[0]].warps[w.to[1]].arrival_only);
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
                481 => [23, 13],
                482..=485 => [36, 20],
                486..=489 => [31, 17],
                490 => [17, 17],
                _ => [17, 18],
            };
            assert_eq!([width, height], size);
            assert!(plan.warps.iter().any(|w| w.kind == Kind::Door && w.to == [494, 0]));
            if zone != 481 {
                for w in plan.warps.iter().filter(|w| matches!(w.kind, Kind::PadLeft | Kind::PadRight)) {
                    let [x, z] = w.at;
                    assert!(plan.props.iter().any(|prop| {
                        prop.model == 37031 && prop.bounds == [x, z, 1, 1]
                            && prop.at == [x as f32 + 0.5, z as f32 + 0.5]
                            && !prop.static_pose
                    }), "missing warp04 in {zone} at {x},{z}");
                }
            }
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

    #[test]
    fn lost_cave_exits_trigger_on_the_coloured_floor_before_the_wall() {
        let plans = pallet_plans();
        let room = &plans[&906];
        let bytes = encode(room, [0, 0]).unwrap();
        let east = &bytes[8 + 5 * 20..];
        assert_eq!(&east[4..6], &[0, 6]);
        assert_eq!(u16::from_le_bytes([east[8], east[9]]), 18 * 16 + 8);
        assert_eq!(u16::from_le_bytes([east[12], east[13]]), 16 * 16 + 8);
        let mut zone = 906;
        use Kind::*;
        for step in [
            PadRight, PadUp, PadDown, PadDown, PadRight, PadLeft, PadDown, PadRight, PadUp,
        ] {
            zone = plans[&zone]
                .warps
                .iter()
                .find(|w| w.kind == step)
                .unwrap()
                .to[0];
        }
        assert_eq!(zone, 915);
    }

    #[test]
    fn ss_anne_walkable_bow_matches_the_liner() {
        let plans = pallet_plans();
        let pier = &plans[&650];
        let deck = &plans[&675];
        let ship = |plan: &Plan| plan.props.iter().position(|p| p.model == 46879).unwrap();
        let berth = &pier.props[ship(pier)];
        assert_eq!(pier.shape(berth), packs::Shape::Moored);
        assert_eq!(berth.at, [44., 31.7]);
        let bow = &deck.props[ship(deck)];
        assert_eq!(deck.shape(bow), packs::Shape::Promenade);
        assert!(!berth.static_pose && !bow.static_pose);
        assert_eq!(deck.warps[0].at, [16, 26]);
        assert!(deck.warps[0].kind == Kind::Exit);
        assert!((bow.elevation + 2. * 108. / 64.).abs() < 0.03);
        let blocked = deck.validate().unwrap();
        let wall = |x: usize, z: usize| blocked[z * deck.width() + x];
        assert!((14..=25).all(|z| !wall(16, z)));
        assert!(wall(16, 13) && wall(13, 15) && wall(19, 15));
        assert!(wall(18, 20) && wall(13, 22));
        for (x, z) in [(15, 16), (20, 18), (12, 20), (13, 18), (10, 24)] {
            assert!(!wall(x, z));
        }
    }

    #[test]
    fn ship_corridor_doors_are_notches_in_the_near_wall() {
        let plans = pallet_plans();
        let corridor = &plans[&651];
        let room = corridor.room.as_ref().unwrap();
        let doors: Vec<_> = corridor.warps.iter().filter(|w| w.kind == Kind::PadDown).collect();
        assert_eq!(doors.len(), 8);
        for w in doors {
            let [x, z] = w.at;
            assert!(corridor.notch(w), "door {x},{z} is on the floor");
            // The row in front of the wall stays free from one side to the other.
            assert!(room.has_floor(x - 1, z - 1) && room.has_floor(x + 1, z - 1));
        }
        // A pad on the floor keeps its tile.
        let gate = &plans[&714];
        assert!(gate.warps.iter().all(|w| !gate.notch(w)));
    }

    #[test]
    fn room_windows_hang_on_the_back_wall() {
        for plan in pallet_plans().values() {
            let Some(room) = &plan.room else { continue };
            for p in plan.props.iter().filter(|p| p.model == 32785 && p.rotation() == 0.) {
                let row = room.back_row(p.at[0] as usize).unwrap();
                assert!(p.at[1] < row as f32, "{}: window at {:?} floats", plan.name, p.at);
            }
        }
    }

    #[test]
    fn ss_anne_round_trips_from_all_three_pier_lanes() {
        let plans = pallet_plans();
        validate(&plans).unwrap();
        let town = &plans[&545];
        let pier = &plans[&650];
        assert_eq!(pier.north, Some(545));
        assert!(town.warps.iter().all(|w| w.to[0] != 650));
        assert!(pier.warps.iter().all(|w| w.to[0] != 545));
        let blocked = pier.validate().unwrap();
        for x in 41..=43 {
            for z in 8..=14 {
                assert!(!blocked[z * pier.width() + x]);
            }
        }
        for (corridor, cabins) in [(651, 652..=658), (660, 661..=665), (666, 667..=672)] {
            for cabin in cabins {
                let exits = &plans[&cabin].warps;
                assert_eq!(exits.len(), 1);
                assert_eq!(exits[0].to[0], corridor);
            }
        }
        // The gym shore connects via the city, outside this ship-only search.
        let shore: Vec<_> = (27..=38).map(|x| (650, x, 0)).collect();
        assert_connected(&plans, 650..=675, [650, 0], &shore);
    }

    #[test]
    fn cerulean_cave_ladders_match_their_walk_planes() {
        let plans = pallet_plans();
        assert_eq!(plans[&458].warps[11].to, [763, 0]);
        for zone in [458, 468, 763, 765] {
            assert!(plans[&zone].surfable);
        }
        for zone in 763..=765 {
            let p = &plans[&zone];
            let encoded = encode(p, [0, 0]).unwrap();
            for (i, w) in p.warps.iter().enumerate() {
                let [dest, back] = w.to;
                assert_eq!(plans[&dest].warps[back].to, [zone, i]);
                let y = 8 + 36 * p.npcs.len() + 20 * i + 10;
                let raised = w.kind == Kind::Ladder && zone != 764;
                assert_eq!(&encoded[y..y + 2], &[if raised { 16 } else { 0 }, 0]);
            }
        }
        assert_connected(&plans, 763..=765, [763, 0], &[]);
    }

    #[test]
    fn mt_silver_warps_lead_back() {
        let plans = pallet_plans();
        let zones: Vec<_> = std::iter::once(749).chain(968..=980).collect();
        let mut seen = std::collections::BTreeSet::from([749]);
        let mut todo = vec![749];
        while let Some(zone) = todo.pop() {
            let plan = &plans[&zone];
            for (i, w) in plan.warps.iter().enumerate() {
                let [dest, back] = w.to;
                if !zones.contains(&dest) {
                    continue;
                }
                assert_eq!(plans[&dest].warps[back].to, [zone, i], "{zone}:{i}");
                if w.kind.is_mat() {
                    let blocked = plan.validate().unwrap();
                    assert!(!blocked[w.at[1] * plan.width() + w.at[0]], "{zone}:{i}");
                }
                if seen.insert(dest) {
                    todo.push(dest);
                }
            }
            for next in [plan.west, plan.north].into_iter().flatten() {
                if zones.contains(&next) && seen.insert(next) {
                    todo.push(next);
                }
            }
        }
        assert_eq!(seen.into_iter().collect::<Vec<_>>(), zones);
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
                Kind::Ladder | Kind::LadderExit | Kind::Fall | Kind::Landing => (zone, x, z),
                Kind::Exit | Kind::PadDown | Kind::StairsSouth => (zone, x + w.width / 2, z - 1),
                Kind::Up | Kind::DownEast | Kind::PadRight => (zone, x - 1, z),
                Kind::Down | Kind::PadLeft | Kind::ExitWest => (zone, x + 1, z),
                Kind::Door => (zone, x + w.width / 2, z + 1),
                Kind::PadUp | Kind::StairsNorth => (zone, x, z + 1),
                Kind::DoorNorth => (zone, x, z - 1),
                Kind::DoorEast => (zone, x + 1, z),
                Kind::DoorWest => (zone, x - 1, z),
                Kind::MatNorth | Kind::MatSouth | Kind::MatEast | Kind::MatWest => (zone, x, z),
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
                if w.kind == Kind::Landing || !zones.contains(&dest) {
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
                (zone, x.wrapping_sub(1), z),
                (zone, x + 1, z),
                (zone, x, z.wrapping_sub(1)),
                (zone, x, z + 1),
            ]);
            if let Some(next) = links.get(&tile) {
                todo.extend(next);
            }
        }
        assert_eq!(free, isolated.iter().copied().collect());
    }
}
