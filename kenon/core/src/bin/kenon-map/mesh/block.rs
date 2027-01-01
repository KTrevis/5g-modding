use super::*;

// WB tile planes index overlay 21's normal and distance tables. Normal 2
// gives y = 16 * (row - 15) - z in block-centred map units. Each local row
// therefore needs its own distance, even for an identical staircase.
pub(super) fn walk_plane(terrain: Terrain, row: usize) -> [u8; 4] {
    const NORTH_DIST: [u16; 33] = [
        504, 3, 122, 60, 63, 103, 56, 59, 115, 75, 104, 71, 12, 47, 96, 0, 9, 2, 73, 69, 7, 6, 76,
        72, 68, 10, 118, 54, 119, 58, 57, 53, 290,
    ];
    let (normal, dist): (u16, u16) = match terrain {
        Plateau | PlateauEdge | CavePlateau | CaveLadderDown | CaveLadderUp => (0, 14), // horizontal at +16 map units
        StairsNorth => (2, NORTH_DIST[row]),
        _ => (0, 0),
    };
    (u32::from(normal) << 2 | u32::from(dist) << 16).to_le_bytes()
}

// Native blocks that serve as templates, by number of materials: 21, 25 and 26.
const TEMPLATES: [usize; 3] = [3, 43, 50];

/// A block with too many materials for the usual template takes a larger one.
/// Details are optional: if it still lacks room, in materials or in bytes, it
/// gives up the last ones its plan lists.
pub fn block(
    b: &Bridge,
    rows: &[Row],
    blocked: &[bool],
    origin: [usize; 2],
    index: usize,
    atlas: &Atlas,
    plan: &Plan,
) -> Result<Vec<u8>> {
    let build =
        |n, template| block_with(b, rows, blocked, origin, index, atlas, plan, n, template);
    let all = plan.details.len();
    let first = build(all, TEMPLATES[0]);
    if first.is_ok() {
        return first;
    }
    (0..=all)
        .rev()
        .flat_map(|n| TEMPLATES.map(|template| (n, template)))
        .skip(1)
        .find_map(|(n, template)| build(n, template).ok())
        .map_or(first, Ok)
}

#[allow(clippy::too_many_arguments)]
fn block_with(
    b: &Bridge,
    rows: &[Row],
    blocked: &[bool],
    [first, start]: [usize; 2],
    index: usize,
    atlas: &Atlas,
    plan: &Plan,
    details: usize,
    template: usize,
) -> Result<Vec<u8>> {
    if let Some(land) = &plan.hgss_land {
        return wrap_block(&land::block(b, land, index, plan.width() / 32)?, plan, rows, blocked, [first, start], index);
    }
    if plan.league_land() == Some(CHAMPION) {
        let body = champion::model(
            rom_asset!("assets/models/hgss/league/291.nsbmd"),
            rom_asset!("assets/models/hgss/league/295.nsbmd"),
        )?;
        return wrap_block(&body, plan, rows, blocked, [first, start], index);
    }
    if plan.hgss_interior() {
        // HGSS clears to black. Black's wider camera exposes the sky outside
        // the shell, so extend the opaque path with a black quad underneath.
        let source: &[u8] = if plan.league_entrance() {
            rom_asset!("assets/models/hgss/league/241.nsbmd")
        } else if let Some(land) = plan.league_land() {
            match land {
                291 => rom_asset!("assets/models/hgss/league/291.nsbmd"),
                292 => rom_asset!("assets/models/hgss/league/292.nsbmd"),
                293 => rom_asset!("assets/models/hgss/league/293.nsbmd"),
                294 => rom_asset!("assets/models/hgss/league/294.nsbmd"),
                _ => return Err("Unknown League land".into()),
            }
        } else if plan.celadon_gym() {
            if index == 0 {
                rom_asset!("assets/models/hgss/celadon/316.nsbmd")
            } else {
                rom_asset!("assets/models/hgss/celadon/374.nsbmd")
            }
        } else if plan.name_rater() {
            rom_asset!("assets/models/hgss/name-rater/280.nsbmd")
        } else if plan.hgss_elevator() {
            rom_asset!("assets/models/hgss/elevator/372.nsbmd")
        } else if plan.silph_lobby() {
            rom_asset!("assets/models/hgss/silph/303.nsbmd")
        } else if plan.saffron_gym() {
            rom_asset!("assets/models/hgss/saffron/314.nsbmd")
        } else {
            rom_asset!("assets/models/hgss/pewter/318.nsbmd")
        };
        let room = plan.room.as_ref().unwrap();
        let model = nsbmd::parse(source).ok_or("Invalid HGSS interior model")?;
        let tower_lift = plan.hgss_elevator() && room.floor == btx::TOWER;
        let floor = if tower_lift { "elev_a" } else { &room.floor };
        let path = model
            .draws
            .iter()
            .find(|d| model.materials[d.material].texture.as_deref() == Some(floor))
            .ok_or("Missing HGSS interior floor")?;
        let commands = if plan.league_land().is_some() {
            champion::backdrop()
        } else {
            let mut backdrop = Mesh::default();
            backdrop.room_backdrop(room.bounds, 0);
            champion::quads([0x2040, 0], &backdrop.0[BACKDROP])
        };
        let mut lists = nsbmd::model_lists(source).ok_or("Missing interior geometry")?;
        if plan.silph_lobby() && index == 0 {
            // HGSS leaves the side walls open below their caps. Continue
            // the two bands of the rear wall behind the lateral doors.
            for (shape, bottom, top, v) in [(2, 1.8125, 3.375, 32.), (3, 3.375, 4.875, 24.)] {
                let mut faces = Vec::new();
                for (x, a, b) in [(1., 14.9375, 2.5), (24., 2.5, 14.9375)] {
                    faces.push((
                        [[x, bottom, a], [x, bottom, b], [x, top, b], [x, top, a]],
                        [[0., v], [199., v], [199., v - 24.], [0., v - 24.]],
                    ));
                }
                let mut wall = encode_faces(&faces, false, "");
                wall[1] = 0x20;
                wall[8..12].copy_from_slice(&0x7fffu32.to_le_bytes());
                lists[shape].extend(wall);
            }
        }
        // Preserve the second block of the old lobby as sealed black space.
        if plan.silph_lobby() && index == 1 {
            lists.fill(vec![0; 4]);
        }
        if plan.saffron_gym() {
            // Black's lower camera looks through the lintel and suspended cables.
            // Keep the doorway posts, walls and cable anchors in land 314.
            lists[5] = vec![0; 4];
            filter_room_shape(&mut lists[1], &model.shapes[1], |tri| {
                tri.iter()
                    .all(|v| v.pos[2] * 4. + 16. > 27. && v.pos[1] * 4. > 3.)
            });
        }
        let mut aliases = Vec::new();
        if tower_lift {
            aliases.push(("elev_a", btx::TOWER));
        }
        if let Some(land) = plan.league_land() {
            // The side vault and the two gate frames share the mon3 mesh.
            let (wall, gate, material) = match land {
                291 => ("gof_kabe1", "gof_mon3", "km_lg_ice"),
                292 => ("gof_kabe1", "gof_mon3", "km_dojo"),
                293 => ("gof_3_kabe2", "gof_3_mon3", "km_fossil"),
                294 => ("gof_4_kabe1", "gof_4_mon3", "km_ghost"),
                _ => unreachable!(),
            };
            let mut sides = Mesh::default();
            sides.league_sides(land, material);
            aliases.push((wall, material));
            let white = |faces: &[Face]| {
                let mut bytes = encode_faces(faces, false, "");
                bytes[1] = 0x20;
                bytes[8..12].copy_from_slice(&0x7fffu32.to_le_bytes());
                bytes
            };
            for draw in &model.draws {
                let Some(tex) = model.materials[draw.material].texture.as_deref() else {
                    continue;
                };
                let list = &mut lists[draw.shape];
                // HGSS stores spare geometry outside the room. It becomes
                // visible on a wide screen once the vaults are removed.
                if tex.contains("_yobi") {
                    *list = vec![0; 4];
                } else if land == 292 && tex == "gof_mon2" {
                    // Only the centre bar fits between the corridor walls.
                    filter_room_shape(list, &model.shapes[draw.shape], |tri| {
                        tri.iter().any(|v| (v.pos[0] * 4. + 9.5).abs() > 1.5)
                    });
                } else if tex == gate {
                    filter_room_shape(list, &model.shapes[draw.shape], |tri| {
                        tri.iter().all(|v| {
                            let z = v.pos[2] * 4. + 16.;
                            (5.0..19.5).contains(&z) || (land == 292 && z >= 19.5)
                                || (v.pos[0] * 4. + 9.5).abs() > 5.
                        })
                    });
                } else if tex == wall {
                    *list = white(&sides.0[material]);
                } else if land == 292 {
                    match tex {
                        "gof_2_ki1" | "gof_2_ki4" | "gof_2_ha" | "gof_2_ne1"
                        | "gof_2_yuka3" | "gof_2_miti1" | "gof_2_miti2" | "gof_2_yuka1"
                        | "gof_2_yuka2" => *list = vec![0; 4],
                        "gof_2_f01" => {
                            let mut mat = Mesh::default();
                            for x in 1..12 {
                                for z in 8..16 {
                                    mat.floor_patch(
                                        "hg_i_mft",
                                        [x as f32, z as f32, 1., 1.],
                                        0.07,
                                        [0., 0., 16., 16.],
                                    );
                                }
                            }
                            *list = white(&mat.0["hg_i_mft"]);
                            aliases.push((tex, "hg_i_mft"));
                        }
                        _ => {}
                    }
                }
            }
            if land == 294 {
                aliases.push(("gof_mark", "gof_mark4"));
            }
        }
        lists[path.shape].extend(commands);
        let mut body =
            nsbmd::replace_map_lists(source, &lists).ok_or("Cannot add HGSS interior backdrop")?;
        if !aliases.is_empty() {
            for range in nsbmd::binding_ranges(&body).ok_or("Missing League bindings")? {
                btx::rebind(&mut body[range], |name| {
                    let key = name.strip_suffix("_pl").unwrap_or(name);
                    let alias = aliases.iter().find(|(old, _)| *old == key);
                    Ok(alias
                        .map_or_else(|| name.to_string(), |(_, new)| name.replacen(key, new, 1)))
                })?;
            }
        }
        if plan.name_rater() || plan.hgss_elevator() || plan.league_entrance() {
            // Keep the material bindings in sync with Black's palette names.
            let [_, palettes] = nsbmd::binding_ranges(&body).ok_or("Missing house palettes")?;
            btx::rebind(&mut body[palettes], |name| {
                Ok(match name {
                    "bike_02" => "name_yuka_pl".into(),
                    "bike_02_2" | "book02" => format!("{name}_pl"),
                    other => other.to_string(),
                })
            })?;
        }
        return wrap_block(&body, plan, rows, blocked, [first, start], index);
    }
    if plan.cycling_road {
        macro_rules! land {
            ($($file:literal),*) => {
                [$(rom_asset!(concat!("assets/models/hgss/cycling/", $file, ".nsbmd")).as_slice()),*]
            };
        }
        let models = land!("176w", "176e", "177w", "177e", "178w", "178e", "179w", "179e");
        return wrap_block(models[index], plan, rows, blocked, [first, start], index);
    }
    let raw = b.member(Member { arc: 8, index: template })?;
    let bmd = raw.get(20..).ok_or("Incomplete template block")?;
    let model = nsbmd::parse(bmd).ok_or("Cannot read the model in block 3")?;
    if model.pos_scale != 64. || model.nodes != [nsbmd::Affine::IDENTITY] {
        return Err("Unsupported model scale or transform".into());
    }
    let mut mesh = if let Some(deck) = plan.props.iter().find(|p| plan.shape(p) == packs::Shape::Promenade) {
        // The liner supplies the deck. Plan rows describe foot collisions only.
        let mut sea = Mesh::default();
        // One animated sea up to the horizon of the panorama. A second water
        // beyond the block would show its edge in the battle light.
        let (y, side) = (deck.elevation, panorama::SIDE);
        for left in [16.5 - side, 16.5] {
            for near in (0..10).map(|i| 48. - 16. * i as f32) {
                let far = (near - 16.).max(16. + panorama::HORIZON);
                let u = left.rem_euclid(2.) * 16.;
                let v = far.rem_euclid(2.) * 16.;
                sea.0.entry("sea_mizu1".into()).or_default().push((
                    [[left, y, near], [left + side, y, near], [left + side, y, far], [left, y, far]],
                    [[u, v + (near - far) * 16.], [u + side * 16., v + (near - far) * 16.], [u + side * 16., v], [u, v]],
                ));
            }
        }
        promenade(&mut sea);
        // The encoder stops 32 tiles from the centre. Shrink the mesh here
        // and give the scale back to the finished model.
        for [x, h, z] in sea.0.values_mut().flatten().flat_map(|(points, _)| points) {
            *x = 16. + (*x - 16.) / PROMENADE_SCALE;
            *h /= PROMENADE_SCALE;
            *z = 16. + (*z - 16.) / PROMENADE_SCALE;
        }
        sea
    } else if let Some(r) = &plan.room {
        let mut m = Mesh::default();
        let [x, z, width, _] = r.bounds.map(|v| v as f32);
        // A black surround hides the outdoor clear colour beyond the room.
        let cutout = |a: usize, b: usize| r.cut(a, b);
        let wall = |a: usize, b: usize| rows[b][a].terrain() == Blocked && !cutout(a, b);
        let mut previous_back = None;
        let floor_tile = |m: &mut Mesh, a: usize, b: usize, top: f32, w: f32, h: f32| {
            let left = a as f32;
            if r.floor == "hg_i_games" {
                // One 32-pixel diamond pattern spans two tiles on each axis.
                m.floor_patch(&r.floor, [left, top, w, h], 0.,
                    [(a % 2) as f32 * 16., (top % 2.) * 16., w * 16., h * 16.]);
                return;
            }
            if r.tomb.is_some() {
                m.tomb_tile(rows, a, b, top, h);
                return;
            }
            let region = r.floor_regions.iter().rev().find(|region| {
                let [x, z, width, depth] = region.bounds;
                a >= x && b >= z && a < x + width && b < z + depth
            });
            if let Some(region) = region.filter(|region| {
                region.stretch
                    && top >= b as f32
                    && rows[b][a].texture() == Some(region.texture.as_str())
            }) {
                let [x, z, width, depth] = region.bounds;
                let id = &region.texture;
                let tex = &atlas[id];
                let du = tex.width as f32 / width as f32;
                let dv = tex.height as f32 / depth as f32;
                m.floor_patch(
                    id,
                    [left, top, w, h],
                    0.,
                    [(a - x) as f32 * du, (b - z) as f32 * dv, du * w, dv * h],
                );
            } else if r.floor == btx::TOWER {
                // Continue the five-tile court texture across the whole room.
                let step = 64. / 5.;
                let origin = r.floor_regions.first().map_or(0, |q| q.bounds[1]);
                let v = (top - origin as f32).rem_euclid(5.) * step;
                m.floor_patch(&r.floor, [left, top, w, h], 0., [0., v, w * step, h * step]);
            } else if btx::league_sheet(&r.floor).is_some() {
                let [x, _, width, _] = r.bounds;
                let patch = if rows[b][a].texture() == Some(&r.floor) {
                    32.
                } else if a == x || a == x + width - 1 {
                    16.
                } else {
                    0.
                };
                let horizontal = region.is_some_and(|q| q.bounds[2] > q.bounds[3]);
                let uv = m.floor_patch(
                    &r.floor,
                    [left, top, w, h],
                    0.,
                    [patch, 48., 16. * w, 16. * h],
                );
                if horizontal {
                    uv.rotate_right(1);
                }
            } else if let Some(id) = rows[b][a].texture() {
                let info = &atlas[id];
                let y = if info.transparent {
                    m.floor(&r.floor, left, top, 0., w, h);
                    1. / 32.
                } else {
                    0.
                };
                m.surface_tile(id, info, [left, y, top], w, h);
            } else {
                m.floor(&r.floor, left, top, 0., w, h);
            }
        };
        // Imported materials can clamp. Repeat the floor and wall explicitly.
        for col in 0..r.bounds[2] {
            let left = x + col as f32;
            for row in 0..r.bounds[3] {
                let a = r.bounds[0] + col;
                let b = r.bounds[1] + row;
                if cutout(a, b) {
                    continue;
                }
                if r.floor != btx::POOL && rows[b][a].terrain() == Water {
                    m.floor("sea_mizu1", left, b as f32, 0., 1., 1.);
                    continue;
                }
                if let Some(p) = &r.partitions {
                    if rows[b][a].terrain() == Blocked {
                        let neighbours = [
                            row > 0 && wall(a, b - 1),
                            col + 1 < r.bounds[2] && wall(a + 1, b),
                            row + 1 < r.bounds[3] && wall(a, b + 1),
                            col > 0 && wall(a - 1, b),
                        ];
                        if btx::league_sheet(&p.side).is_some() {
                            m.league_pillar(&p.side, left, b as f32, neighbours);
                        } else {
                            let corners = [
                                neighbours[1] && neighbours[2] && wall(a + 1, b + 1),
                                neighbours[3] && neighbours[2] && wall(a - 1, b + 1),
                            ];
                            if p.railings {
                                floor_tile(&mut m, a, b, b as f32, 1., 1.);
                            }
                            m.partition(p, left, b as f32, neighbours, corners);
                            let setback = p.south_setback();
                            if setback > 0. && !neighbours[2] {
                                floor_tile(&mut m, a, b, b as f32 + 1. - setback, 1., setback);
                            }
                        }
                        continue;
                    }
                }
                // The descending stair model extends below floor level.
                // A two-tile south-facing landing opens onto the rotated staircase.
                if let Some(stair) = plan.warps.iter().find(|w| {
                    w.kind == events::Kind::StairsSouth
                        && (w.at[0]..w.at[0] + 2).contains(&a)
                        && (w.at[1]..w.at[1] + 2).contains(&b)
                }) {
                    if b > stair.at[1] {
                        m.floor(&r.floor, left, b as f32 + 0.625, 0., 1., 0.375);
                    }
                    continue;
                }
                if let Some(stair) = plan.warps.iter().find(|w| {
                    w.kind == events::Kind::DownEast && w.at[1] == b && (w.at[0]..=w.at[0] + 1).contains(&a)
                }) {
                    // The east-facing rail ends a quarter tile inside the model.
                    // Keep the landing flush with its first tread.
                    if a == stair.at[0] {
                        floor_tile(&mut m, a, b, z + row as f32, 0.25, 1.);
                    } else {
                        m.floor(&r.floor, left + 0.875, b as f32, 0., 0.125, 1.);
                    }
                    continue;
                }
                if let Some(stair) = plan.warps.iter().find(|w| {
                    w.kind == events::Kind::Down && w.at[1] == b && (a..=a + 1).contains(&w.at[0])
                }) {
                    // The handrail starts a quarter tile inside the opening.
                    if r.bounds[0] + col < stair.at[0] {
                        floor_tile(&mut m, a, b, z + row as f32, 0.375, 1.);
                    }
                    continue;
                }
                if r.floor == btx::POOL {
                    m.pool_tile(rows, r, a, b);
                } else {
                    floor_tile(&mut m, a, b, z + row as f32, 1., 1.);
                }
            }
            let Some(back_row) = r.back_row(r.bounds[0] + col) else {
                previous_back = None;
                continue;
            };
            if r.stepped_walls {
                if let Some(previous) = previous_back {
                    m.wall_step(&r.wall, left, previous, back_row);
                }
                previous_back = Some(back_row);
                if col == 0 {
                    m.wall_panel(
                        &r.wall,
                        [left, back_row as f32],
                        [left, back_row as f32 - WALL_INSET],
                    );
                }
                if col + 1 == r.bounds[2] {
                    m.wall_panel(
                        &r.wall,
                        [left + 1., back_row as f32 - WALL_INSET],
                        [left + 1., back_row as f32],
                    );
                }
            }
            let z = back_row as f32;
            let north = z - WALL_INSET;
            if r.floor == btx::POOL {
                m.pool_quad(
                    [
                        [left, 0., z],
                        [left + 1., 0., z],
                        [left + 1., 0., north],
                        [left, 0., north],
                    ],
                    [48., 0., 16., 10.],
                );
            } else {
                floor_tile(&mut m, r.bounds[0] + col, back_row, north, 1., WALL_INSET);
            }
            if let Some([center, _]) = r.gate_openings {
                let column = r.bounds[0] + col;
                if column.abs_diff(center) <= 1 {
                    if column == center {
                        if let Some(carpet) = &r.carpet {
                            m.floor(carpet, left - 1., north, 0.02, 2., WALL_INSET);
                            m.floor(carpet, left + 1., north, 0.02, 1., WALL_INSET);
                        }
                        m.gate_passage([left - 1., north], [1., 0.], 3.);
                    }
                    continue;
                }
            }
            // An opening reaches into the tiles beside the door.
            let opening = plan.props.iter().filter(|p| p.rotation() == 0. && plan.wall_door(p)).find_map(|p| {
                let [a, b, top] = opening(p);
                let door = p.bounds[0] as f32;
                (p.bounds[1] + 1 == back_row && door + a < left + 1. && door + b > left)
                    .then_some([door + a, door + b, top])
            });
            m.back_wall(&r.wall, [left, north], opening);
        }
        // Reuse the entrance from HeartGold land 303. Its original lobby
        // already includes the frame, other rooms only place the two leaves.
        for door in plan.props.iter().filter(|p| p.model == 53311) {
            let [a, b, _, _] = door.bounds;
            let north = b as f32 - WALL_INSET;
            if r.back_row(a) != Some(b) {
                // A second section of the Rocket basement after a cutout.
                for col in a-1..=a+1 {
                    floor_tile(&mut m, col, b, north, 1., WALL_INSET);
                    m.wall_panel(&r.wall, [col as f32, north], [col as f32 + 1., north]);
                }
            }
            m.lift_frame(a as f32 + 0.5, north)?;
        }
        for &[a, b] in &r.pool_ladders {
            let south = rows[b - 1][a].terrain() == Water;
            m.pool_ladder(
                a as f32,
                if south { b as f32 + 1. } else { b as f32 },
                if south { -1. } else { 1. },
            );
        }
        // Wind the panels towards the room. Keep the camera-facing side open.
        for row in 0..r.bounds[3] {
            let front = z + row as f32 + 1.;
            let back = if row == 0 && !r.stepped_walls {
                z - WALL_INSET
            } else {
                front - 1.
            };
            if !cutout(r.bounds[0], r.bounds[1] + row)
                && !plan.warps.iter().any(|w| {
                    w.kind == events::Kind::ExitWest
                        && w.at[0] + 1 == r.bounds[0]
                        && w.at[1] == r.bounds[1] + row
                })
            {
                match r.gate_openings {
                    Some([_, west]) if r.bounds[1] + row == west => {
                        m.gate_passage([x, front + 1.], [0., -1.], 2.);
                    }
                    Some([_, west]) if r.bounds[1] + row == west + 1 => {}
                    _ => m.wall_panel(&r.wall, [x, front], [x, back]),
                }
            }
            if !cutout(r.bounds[0] + r.bounds[2] - 1, r.bounds[1] + row) {
                m.wall_panel(&r.wall, [x + width, back], [x + width, front]);
            }
        }
        // An open leaf has to show the way out, not the panelling behind it.
        for door in plan.props.iter().filter(|p| {
            plan.wall_door(p)
        }) {
            let [a, b, _, _] = door.bounds;
            if plan.side_door([a, b]) {
                let [x, z] = [a as f32 + 1., b as f32 + 1.];
                m.doorway([x + 0.02, z], [0., -1.]);
                m.door_frame([x + 0.02, z], [0., -1.]);
                // The leaf swings past the wall. Keep it out of the void beside the room.
                m.quad(
                    BACKDROP,
                    [[x - 1.25, 0., z], [x - 0.02, 0., z], [x - 0.02, 3.25, z], [x - 1.25, 3.25, z]],
                    12.,
                    12.,
                );
            } else {
                let [x, z] = [a as f32, (b + 1) as f32 - WALL_INSET];
                if plan.framed_door(door) {
                    m.door_frame([x, z], [1., 0.]);
                }
                // Behind the player in the doorway. The low battle camera
                // would show the sky between a leaf and its opening.
                m.quad(
                    BACKDROP,
                    [[x - 0.25, 0., z - 1.], [x + 1.25, 0., z - 1.], [x + 1.25, 2., z - 1.], [x - 0.25, 2., z - 1.]],
                    12.,
                    12.,
                );
            }
        }
        let framed = plan.props.iter().any(|p| plan.framed_door(p));
        for [a, b] in plan.warps.iter().filter(|w| plan.notch(w)).map(|w| w.at) {
            let [x, z] = [a as f32, b as f32];
            if !framed {
                floor_tile(&mut m, a, b, z, 1., NOTCH_DEPTH);
                continue;
            }
            // As wide as the hole behind a leaf, with the room's own carpet.
            let [left, right, _] = CABIN_OPENING;
            let floor = r.carpet.as_ref().filter(|_| r.tiled_carpet).unwrap_or(&r.floor);
            m.floor(floor, x + left, z, 0., right - left, NOTCH_DEPTH);
            m.notch_posts(x, z);
        }
        for item in &r.decor {
            let y = match item.kind {
                DecorKind::Books => r.book_height(item.at, &plan.props).ok_or("Missing book support")?,
                DecorKind::FloorBooks => 0.,
            };
            let [x, z] = item.at.map(|n| n as f32 + 0.5);
            m.books(x, y, z);
        }
        for &[x, z] in &r.binoculars {
            m.binoculars(x as f32 + 0.5, z as f32 + 0.45);
        }
        for fixture in &r.arcade {
            m.arcade_fixture(fixture);
        }
        if let Some(tomb) = &r.tomb {
            m.tomb_decor(tomb, &plan.warps);
        }
        if btx::league_sheet(&r.floor).is_some() {
            for warp in &plan.warps {
                let [a, b] = warp.at.map(|v| v as f32);
                match warp.kind {
                    events::Kind::Door => m.league_gate(&r.floor, a + 0.5, b),
                    events::Kind::Exit => {
                        for i in [-1., 0., 1.] {
                            m.floor_patch(
                                &r.floor,
                                [a + i + 0.05, b + 0.05, 0.9, 0.9],
                                0.035,
                                [0., 32., 16., 16.],
                            );
                        }
                    }
                    _ => {}
                }
            }
        }
        for &pipe in &r.pipes {
            m.pipe(pipe);
        }
        for panel in &r.panels {
            let [x, z] = panel.at.map(|v| v as f32);
            if let PanelKind::Floor(n) | PanelKind::WallFloor(n) = panel.kind {
                let u = (n % 4) as f32 * 16.;
                let v = (n / 4) as f32 * 16.;
                let points = if matches!(panel.kind, PanelKind::WallFloor(_)) {
                    // Reuse the lift number above the shutter on the rear wall.
                    let front = z - WALL_INSET + 0.03125;
                    [
                        [x - 0.125, 1.75, front],
                        [x + 1.125, 1.75, front],
                        [x + 1.125, 3., front],
                        [x - 0.125, 3., front],
                    ]
                } else {
                    let y = 0.0625;
                    [
                        [x, y, z + 1.],
                        [x + 1., y, z + 1.],
                        [x + 1., y, z],
                        [x, y, z],
                    ]
                };
                m.0.entry(btx::LIFT.into()).or_default().push((
                    points,
                    [[u, v + 16.], [u + 16., v + 16.], [u + 16., v], [u, v]],
                ));
                continue;
            }
            let (u, turns) = match panel.kind {
                PanelKind::Floor(_) | PanelKind::WallFloor(_) => unreachable!(),
                PanelKind::Right => (0., 0),
                PanelKind::Down => (0., 1),
                PanelKind::Left => (0., 2),
                PanelKind::Up => (0., 3),
                PanelKind::Stop => (16., 0),
            };
            let mut uv = [[u, 16.], [u + 16., 16.], [u + 16., 0.], [u, 0.]];
            uv.rotate_left(turns);
            let y = 0.0625;
            m.0.entry(btx::PANELS.into()).or_default().push((
                [
                    [x, y, z + 1.],
                    [x + 1., y, z + 1.],
                    [x + 1., y, z],
                    [x, y, z],
                ],
                uv,
            ));
        }
        for &[x, z] in &r.shrubs {
            m.tree(x as f32, z as f32, 1.);
        }
        for &[x, z] in &r.rubble {
            m.rubble([x, z], details::heading(plan.zone, x, z));
        }
        for grave in &r.graves {
            m.grave(grave.at, grave.gold);
        }
        if let (Some(rect), Some(carpet)) = (r.rug, &r.carpet) {
            if btx::league_sheet(carpet).is_some() {
                m.floor_patch(carpet, rect.map(|n| n as f32), 0.025, [16., 0., 48., 48.]);
            } else if (r.full_carpet || r.tiled_carpet)
                && ((carpet == "hg_i_rugred" && rect[3] >= 2)
                    || (carpet == "hg_i_rugpur" && rect[2] >= 2))
            {
                m.bordered_rug(carpet, rect, r.full_carpet);
            } else if r.tiled_carpet {
                let tex = &atlas[carpet];
                m.tiled_carpet(carpet, rect, [tex.width, tex.height]);
            } else {
                let [a, b, c, d] = rect.map(|v| v as f32);
                m.quad(
                    carpet,
                    [
                        [a, 0.02, b + d],
                        [a + c, 0.02, b + d],
                        [a + c, 0.02, b],
                        [a, 0.02, b],
                    ],
                    if r.full_carpet {
                        atlas[carpet].width as f32
                    } else {
                        16.
                    },
                    if r.full_carpet {
                        atlas[carpet].height as f32
                    } else {
                        16.
                    },
                );
            }
        }
        if plan.chunks.len() > 1 {
            // Build in room coordinates so partitions join across the seam.
            // Each quad belongs to exactly one block, including vertical faces.
            for faces in m.0.values_mut() {
                faces.retain_mut(|(p, _)| {
                    let block = |axis: usize, extent: usize| {
                        let center = p.iter().map(|q| q[axis]).sum::<f32>() / 4.;
                        center.min(extent as f32 - 0.01) as usize / 32
                    };
                    if block(0, plan.width()) != first / 32
                        || block(2, plan.rows.len()) != start / 32
                    {
                        return false;
                    }
                    for q in p {
                        q[0] -= first as f32;
                        q[2] -= start as f32;
                    }
                    true
                });
            }
            m.0.retain(|_, faces| !faces.is_empty());
        }
        if r.stairwell {
            m = Mesh::default();
            m.spiral(None);
        }
        if !plan.spiral_stairs() {
            m.room_backdrop(r.bounds, first);
        } else {
            m.floor(BACKDROP, -15., -15., -20., 62., 62.);
            // At the lower pitch, the wide view reaches past the floor
            // backdrop during the turn. Close its horizon on all sides.
            let corners = [[-14., 46.], [-14., -14.], [46., -14.], [46., 46.], [-14., 46.]];
            for edge in corners.windows(2) {
                let [[x, z], [u, v]] = [edge[0], edge[1]];
                m.quad(BACKDROP, [
                    [x, -20., z], [u, -20., v], [u, 22., v], [x, 22., z],
                ], 16., 16.);
            }
        }
        if r.sea_backdrop {
            // The camera cuts south of the cabin. Leave the playable area
            // and its black surround intact, even on wide displays.
            for z in 16..40 {
                m.ground_strip("sea_mizu1", -15., 47., z as f32, WATER_LEVEL, 0.);
            }
        }
        m
    } else {
        let [left, top] = plan.block_origin(index, 0);
        outdoor_geometry(
            rows,
            [first, start],
            atlas,
            plan.ring_road.as_ref(),
            plan.ice_cave,
            plan.pass_margin,
            plan.trees,
            plan.nugget_bridge,
            &|x, z| details::heading(plan.zone, left + x, top + z),
        )
    };
    // Displace shared vertices continuously over each flight. The treads
    // already contain the rise, so only lift them by their base height.
    if !plan.north_flights.is_empty() {
        for (material, faces) in &mut mesh.0 {
            for (points, _) in faces {
                let row =
                    (points.iter().map(|p| p[2]).sum::<f32>() * 0.25 - 0.001).floor() as usize;
                for p in points {
                    p[1] += if material == STAIR_STONE {
                        plan.terrace_height(row) as f32
                    } else {
                        1. + plan
                            .north_flights
                            .iter()
                            .map(|&z| (z as f32 + 1. - p[2]).clamp(0., 1.))
                            .sum::<f32>()
                    };
                }
            }
        }
        // The adjoining block starts one level lower. Close the exposed
        // south edge both under the landing and above the shared cliffs.
        mesh.quad(
            PLATEAU_ROCK,
            [[0., 0., 32.], [32., 0., 32.], [32., 1., 32.], [0., 1., 32.]],
            512.,
            16.,
        );
        let edges: Vec<_> = mesh
            .0
            .get(CLIFF_TOP)
            .into_iter()
            .flatten()
            .filter(|(face, _)| face[0][2] == 32. && face[1][2] == 32.)
            .map(|(face, _)| [face[0], face[1]])
            .collect();
        for [left, right] in edges {
            let below = |[x, y, z]: Point| [x, y - 1., z];
            mesh.quad(
                CLIFF_FACE,
                [below(left), below(right), right, left],
                16.,
                16.,
            );
        }
    }
    // One quad per tile, so a decal follows the ground on a slope.
    let origin = plan.block_origin(index, 0);
    let open = |detail: &details::Detail, x: usize, z: usize| {
        detail.lies_on(&rows[start + z][first + x]) && !blocked[z * 32 + x]
    };
    for (layer, x, z, side) in details::scatter(plan, atlas, origin, open) {
        if layer >= details {
            continue;
        }
        let faces = mesh.0.entry(plan.details[layer].texture.clone()).or_default();
        for (i, j) in (0..side * side).map(|i| (i % side, i / side)) {
            let [a, b] = [(x + i) as f32, (z + j) as f32];
            let [u, v] = [i as f32 * 16., j as f32 * 16.];
            // Above the meadow and below the flowers.
            let y = 1. / 32.;
            faces.push((
                [[a, y, b + 1.], [a + 1., y, b + 1.], [a + 1., y, b], [a, y, b]],
                [[u, v + 16.], [u + 16., v + 16.], [u + 16., v], [u, v]],
            ));
        }
    }
    if let Some(relief) = &plan.ground {
        mesh.margins(plan, index);
        // The strip at the foot of a terrace belongs to the lower ground.
        if let Some(low) = relief.lower_ground(rows, [first, start]) {
            let mut foot = Mesh::default();
            for z in start..start + 32 {
                foot.ground_row(&low, z, first, atlas, plan.ring_road.as_ref());
            }
            for (material, mut faces) in foot.0 {
                for p in faces.iter_mut().flat_map(|(points, _)| points) {
                    p[0] -= first as f32;
                    p[2] -= start as f32;
                }
                mesh.0.insert(format!("{}{material}", relief::FOOT_LAYER), faces);
            }
        }
        relief.apply(&mut mesh.0, [first, start]);
    }
    for w in &plan.warps {
        let [x, z] = w.at;
        if z / 32 * (plan.width() / 32) + x / 32 == index && w.cave_opening(plan) {
            let mut opening = Mesh::default();
            let (dx, dz) = w.kind.approach();
            opening.wall_opening((x % 32) as f32, (z % 32) as f32, (dx, dz));
            let level = plan.ground.as_ref().map_or(0., |ground| {
                ground.level(x.wrapping_add_signed(dx), z.wrapping_add_signed(dz))
            });
            for (material, mut faces) in opening.0 {
                for p in faces.iter_mut().flat_map(|(points, _)| points) {
                    p[1] += level;
                }
                mesh.0.entry(material).or_default().extend(faces);
            }
        }
    }
    // A cave mouth shows as daylight on the floor, brightest where it is left.
    for w in &plan.warps {
        let [x, z] = w.at;
        if z / 32 * (plan.width() / 32) + x / 32 == index && w.daylight(plan) {
            let level = plan.ground.as_ref().map_or(0., |ground| ground.level(x, z - 1));
            // The beam spreads as it falls into the cave.
            let [a, b, width] = [(x % 32) as f32, (z % 32) as f32, w.width as f32];
            let y = level + 0.04;
            mesh.0.entry(DAYLIGHT.into()).or_default().push((
                [
                    [a - 0.5, y, b + 1.],
                    [a + width + 0.5, y, b + 1.],
                    [a + width, y, b - 1.],
                    [a, y, b - 1.],
                ],
                [[0., 16.], [16., 16.], [12., 0.], [4., 0.]],
            ));
        }
    }
    if plan.ground.is_none() {
        mesh.margins(plan, index);
    }
    if plan.forest_edges {
        mesh.forest_edges(plan.dominant_tree());
    }
    if let Some([x, z]) = plan.double_gate {
        if z / 32 * (plan.width() / 32) + x / 32 == index {
            mesh.double_gate((x % 32) as f32, (z % 32) as f32);
        }
    }
    let doors = plan
        .mall
        .map(|center| mesh.mall(center, first, start))
        .unwrap_or_default();
    let mut sliding = Vec::new();
    let mut flights = Vec::new();
    if plan.spiral_stairs() {
        mesh.0.entry(btx::GRAVES.into()).or_default();
    }
    // Leave small maps byte-identical. Reserve room for the model header
    // and material tables when the uncompressed quads approach 96 KiB.
    let compact = mesh.0.values().map(Vec::len).sum::<usize>() * 56 > 88 * 1024;
    // Multi-level caves combine dense rubble, walls and staircases. Snap only
    // their rock meshes to the VTX_10 grid to fit the field loader's buffer.
    // Apply this to every block so shared cliff edges stay coincident.
    if plan.ice_cave || rows.iter().flatten().any(|c| c.terrain() == CavePlateau) {
        for material in [ROCK, ROCK_FACE, btx::ICE] {
            if let Some(faces) = mesh.0.get_mut(material) {
                for (points, _) in faces {
                    for coord in points.iter_mut().flatten() {
                        *coord = (*coord * 16.).round() / 16.;
                    }
                }
            }
        }
    }
    if plan.ice_cave || plan.cave_palette.is_some() {
        mesh.floor(BACKDROP, -15., -15., -2., 62., 62.);
    }
    if let Some(palette) = plan.cave_palette {
        mesh.cave_palette(palette);
    }
    if let Some(sand) = mesh.0.remove(btx::CAVE_SAND) {
        mesh.0.insert(plan.sand_material().into(), sand);
    }
    // The gold posts push the block over the strip threshold. Keep the
    // original diagonal on the non-planar cliffs and banks beside the river.
    let strip = |id: &str| compact && !(plan.nugget_bridge && matches!(id, CLIFF_FACE | "sea_gake01" | "sea_gake02"));
    let mut lists = vec![vec![0; 4]; model.shapes.len()];
    let mut free = Vec::new();
    for draw in &model.draws {
        let mat = &model.materials[draw.material];
        if mat.alpha < 31 {
            continue;
        }
        let Some(id) = mat.texture.as_deref() else {
            continue;
        };
        if let Some(faces) = mesh.0.remove(id) {
            lists[draw.shape] = encode_terrain(&faces, strip(id), id, plan.cave_palette);
        } else if model.materials.iter().filter(|m| m.texture == mat.texture).count() == 1 {
            // Water has two passes sharing the same texture binding.
            free.push((draw, id));
        }
    }
    if mesh.0.len() > free.len() {
        return Err(format!("Too many textures in the block at Z={start}: {} additional materials for {} free slots",mesh.0.len(),free.len()).into());
    }
    let mut bindings = Vec::new();
    for ((id, faces), (draw, old)) in mesh.0.into_iter().zip(free) {
        let info = atlas
            .get(&id)
            .ok_or_else(|| format!("Missing material {id}"))?;
        lists[draw.shape] = encode_terrain(&faces, strip(&id), &id, plan.cave_palette);
        if id == btx::GRAVES && plan.spiral_stairs() {
            if let Some(p) = plan.props.iter().find(|p| p.side_stair() && p.model == 32771) {
                let list = &mut lists[draw.shape];
                list.truncate(list.len() - 4);
                let mut flight = Mesh::default();
                let steps = flight.spiral(Some(p));
                let faces = &flight.0[btx::GRAVES];
                let [x, z, _, _] = p.bounds;
                flights.push((draw.shape, list.len(), [
                    steps as i32, 5,
                    (x * 65536 + 32768) as i32,
                    (z * 65536 + 32768) as i32, 1,
                ]));
                // VTX_16 ignores the high halfword of Z. Preserve the true
                // height there for the overhead cutaway.
                let encoded = encode_faces(faces, false, &id);
                let mut pairs = encoded[12..encoded.len()-4].chunks_exact(28);
                for i in 0..steps {
                    // END, POLYGON_ATTR, BEGIN. Eidos adjusts just the alpha.
                    list.extend(0x00402941u32.to_le_bytes());
                    list.extend(0x001f8081u32.to_le_bytes());
                    list.extend(1u32.to_le_bytes());
                    let count = if i % 2 == 0 { 8 } else { 6 };
                    for _ in 0..count*2 {
                        let pair = pairs.next().ok_or("Missing tread faces")?;
                        let mut words = <[u8; 28]>::try_from(pair).unwrap();
                        for y in [10, 22] {
                            words.copy_within(y..y+2, y+4);
                        }
                        list.extend(words);
                    }
                }
                if pairs.next().is_some() { return Err("Extra tread faces".into()); }
                list.extend(0x00002941u32.to_le_bytes());
                list.extend(0x001f8081u32.to_le_bytes());
            }
        }
        if id == btx::MALL && !doors.is_empty() {
            // Insert ordinary VTX_16 quads before END. Unmodified renderers
            // see the closed doors. Eidos moves just their sliding axis.
            let list = &mut lists[draw.shape];
            list.truncate(list.len() - 4);
            for leaf in &doors {
                let encoded = encode_faces(&[leaf.face], false, &id);
                let axis = if leaf.direction.abs() == 1 { 0 } else { 2 };
                let closed = |i: usize| ((leaf.face.0[i][axis] - 16.) * 1024.).round() as i32;
                sliding.push((
                    draw.shape,
                    list.len(),
                    [
                        leaf.center[0],
                        leaf.center[1],
                        leaf.direction,
                        closed(0),
                        closed(1),
                    ],
                ));
                list.extend_from_slice(&encoded[12..encoded.len() - 4]);
            }
            list.extend(0x41u32.to_le_bytes());
        }
        bindings.push((draw.material, old, id, info));
    }
    let mut body = nsbmd::replace_map_lists(bmd, &lists).ok_or("Cannot re-encode block 3")?;
    // Keep tree cards double-sided and lit like the original, even when
    // the available material slot previously held opaque ground.
    let tree_layer = |id: &str| {
        use kenon_core::trees::*;
        [FIR, ROUND, AMBER, BLUE, FLOCCESY, GREEN].iter().find_map(|layers| {
            layers.iter().position(|name| *name == id).map(|i| GREEN[i])
        })
    };
    if template != TEMPLATES[0] || bindings.iter().any(|(_, _, id, _)| tree_layer(id).is_some()) {
        // Give every material the look it has in the usual template, or its
        // plain ground look, so the block matches its neighbours.
        let raw = b.member(Member { arc: 8, index: TEMPLATES[0] })?;
        let usual = raw.get(20..).ok_or("Incomplete template block")?;
        let looks = nsbmd::parse(usual).ok_or("Cannot read the usual template")?;
        let mut passes = BTreeMap::<&str, usize>::new();
        for (at, mat) in model.materials.iter().enumerate() {
            let Some(old) = mat.texture.as_deref() else {
                continue;
            };
            let id = bindings.iter().find(|(m, ..)| *m == at).map_or(old, |(.., id, _)| id.as_str());
            let layer = tree_layer(id);
            if template == TEMPLATES[0] && layer.is_none() {
                continue;
            }
            // Water draws the same picture twice.
            let pass = passes.entry(id).or_default();
            let look = |id: &str, pass| {
                let mut same = (0..looks.materials.len())
                    .filter(|&i| looks.materials[i].texture.as_deref() == Some(id));
                same.nth(pass)
            };
            let source = look(layer.unwrap_or(id), *pass).or_else(|| look("michi01b", 0)).ok_or("Missing ground look")?;
            *pass += 1;
            nsbmd::copy_map_material(&mut body, at, usual, source)
                .ok_or_else(|| format!("Cannot copy the look of {id}"))?;
        }
    }
    for (mat, old, id, info) in bindings {
        nsbmd::retarget_map_material(
            &mut body,
            mat,
            old,
            &id,
            info.width as u16,
            info.height as u16,
            // Ground strips span multiple tiles. The borrowed material may clamp S.
            id == CAVE_FLOOR || id == btx::FROST || btx::town_sheet(&id).is_some()
                || plan.cave_palette.is_some_and(|p| id == p.materials()[0])
                || (!plan.scenery.is_empty() && matches!(id.as_str(), CLIFF_TOP | CLIFF_FACE)),
            // Loose ground runs on across blocks, so its shade must match.
            spreads(&id, open_air(rows)),
        )
        .ok_or_else(|| format!("Cannot bind {id} to material {old}"))?;
    }
    // replace_map_lists writes the lists contiguously at the end of BMD.
    // The optional directory sits outside the BMD, before the grid.
    if plan.spiral_stairs() {
        nsbmd::set_map_box_height(&mut body, -20, 22).ok_or("Invalid stairwell bounds")?;
    }
    if let Some(relief) = &plan.ground {
        let [low, high] = relief.range();
        nsbmd::set_map_box_height(&mut body, low.floor() as i16 - 2, high.ceil() as i16 + 5)
            .ok_or("Invalid relief bounds")?;
    }
    if !flights.is_empty() {
        let end = 20 + body.len();
        for (shape, at, record) in &flights {
            let offset = end - lists[*shape..].iter().map(Vec::len).sum::<usize>() + at;
            body.extend(u32::try_from(offset)?.to_le_bytes());
            body.extend(record.map(i32::to_le_bytes).concat());
        }
        body.extend(u32::try_from(flights.len())?.to_le_bytes());
        body.extend(b"HEL2");
    }
    if !sliding.is_empty() {
        let end = 20 + body.len();
        for (shape, at, record) in &sliding {
            let offset = end - lists[*shape..].iter().map(Vec::len).sum::<usize>() + at;
            body.extend(u32::try_from(offset)?.to_le_bytes());
            body.extend(record.map(i32::to_le_bytes).concat());
        }
        body.extend(u32::try_from(sliding.len())?.to_le_bytes());
        body.extend(b"SLID");
    }
    if plan.props.iter().any(|p| plan.shape(p) == packs::Shape::Promenade) {
        nsbmd::set_rigid_scale(&mut body, (64. * PROMENADE_SCALE) as u16).ok_or("Invalid sea scale")?;
    }
    let block = wrap_block(&body, plan, rows, blocked, [first, start], index)?;
    if block.len() > BLOCK_BYTES {
        return Err(format!(
            "The block at X={first}, Z={start} needs {} bytes. The field loader reserves {BLOCK_BYTES}: simplify its terrain",
            block.len()
        )
        .into());
    }
    Ok(block)
}

pub(super) fn wrap_block(
    body: &[u8],
    plan: &Plan,
    rows: &[Row],
    blocked: &[bool],
    [first, start]: [usize; 2],
    index: usize,
) -> Result<Vec<u8>> {
    let grid = 20 + body.len() as u32;
    let objects = grid + 4 + 1024 * 8;
    let mut out = b"WB\x03\0".to_vec();
    for offset in [20, grid, objects, objects + 4] {
        out.extend(offset.to_le_bytes())
    }
    out.extend(body);
    out.extend([32, 0, 32, 0]);
    let [base_x, base_z] = plan.block_origin(index, 0);
    for (i, &solid) in blocked.iter().enumerate() {
        let terrain = rows[start + i / 32][first + i % 32].terrain();
        let kind: u16 = match terrain {
            TallGrass => 4,
            Ledge | PathLedge => 0x75,
            WestLedge => 0x73,
            EastLedge => 0x72,
            Water => 0x3d,
            Waterfall => 0x40,
            Snow => 0xe,
            PathTile => 3,
            _ => 0,
        };
        let row = i / 32;
        let level = plan.tile_height(base_x + i % 32, base_z + row);
        if plan.silph_lobby() && index == 0 && matches!(row, 11 | 12) && matches!(i % 32, 4 | 18) {
            // Overlay 21 planes for the two lateral flights, in block coordinates.
            // West: y = -160 - x. East: y = x - 16.
            let (normal, dist) = if i % 32 == 4 { (6u32, 103) } else { (1, 96) };
            out.extend((normal << 2 | dist << 16).to_le_bytes());
        } else if let Some(relief) = &plan.ground {
            let (normal, dist) = relief.plane(base_x + i % 32, base_z + row);
            out.extend((normal << 2 | dist << 16).to_le_bytes());
        } else if level == 0 || terrain == StairsNorth {
            out.extend(walk_plane(terrain, row + level));
        } else {
            // Horizontal planes at 16-unit intervals up to 96 units in overlay 21.
            let distance = [0u32, 14, 35, 463, 102, 406, 101][level];
            out.extend((distance << 16).to_le_bytes());
        }
        let encounter_floor = !solid
            && plan.floor_encounters
            && (matches!(terrain, CaveFloor | CavePlateau | CaveSwitch | Grass | PathTile)
                // Scripted shafts keep the floor's encounter flag. Native
                // fall warps must transfer the player before any encounter.
                || (terrain == CavePit && !plan.warps.iter().any(|warp| {
                    warp.kind == events::Kind::Fall && warp.at == [base_x + i % 32, base_z + row]
                })));
        // Black picks phenomena from the tile kind: a cave floor raises dust
        // and a bridge deck shows the shadow of a flying Pokemon.
        let kind = if encounter_floor && plan.spot_encounters.is_some() && terrain != CavePit {
            10
        } else if !solid && plan.bridge_shadows && matches!(terrain, BridgeTile | BridgeEw) {
            0x20
        } else {
            kind
        };
        out.extend(kind.to_le_bytes());
        // Keep the walking flood fill blocked even when Surf is allowed.
        out.extend(
            if terrain == Water && plan.can_surf(base_x + i % 32, base_z + i / 32) {
                SURF_FLAGS.to_le_bytes()
            } else if terrain == Waterfall {
                [0x13, 0]
            } else if solid {
                [1, 0]
            } else if terrain == Snow {
                [8, 0]
            } else if kind == 4 {
                [36, 0]
            } else if encounter_floor {
                [132, 0] // normal walkable floor plus the native encounter bit
            } else if plan
                .neutral_grass
                .contains(&[base_x + i % 32, base_z + i / 32])
            {
                [0, 0]
            } else {
                [128, 0]
            },
        );
    }
    out.extend([0; 4]);
    Ok(out)
}
