use super::block::{walk_plane, wrap_block};
use super::encoding::pack_terrain;
use super::*;

#[test]
fn route22_gate_keeps_the_aisle_and_both_checkpoints_clear() -> Result<()> {
    let mut plan: Plan = serde_json::from_str(include_str!("../../../../../../maps/plans/route-22-gate.json"))?;
    plan.expand_room()?;
    let blocked = plan.validate()?;
    let open = |x: usize, z: usize| !blocked[z * plan.width() + x];
    for z in 4..=13 {
        assert!(open(8, z));
    }
    for (x, z) in [(7, 5), (3, 8), (3, 9)] {
        assert!(open(x, z));
    }
    for (x, z) in [(6, 5), (5, 8), (6, 11)] {
        assert!(!open(x, z) && !open(16 - x, z));
    }
    // A sideways step onto the north pad would bypass the badge check at (8, 4).
    assert!((7..=9).all(|x| !open(x, 3)));
    assert!(!open(2, 8) && !open(2, 9));
    let room = plan.room.as_ref().unwrap();
    assert_eq!(room.gate_openings, Some([8, 8]));
    assert_eq!(room.rug, Some([7, 3, 3, 10]));
    assert!(!plan.props.iter().any(|p| p.model == 40985 || (p.model == 32769 && p.bounds[1] != 14)));
    Ok(())
}

#[test]
fn inset_partition_recesses_the_front_and_cap() -> Result<()> {
    let walls: Partitions = serde_json::from_str(
        r#"{"inset":true,"side":"side","trim":"trim","cap":"cap","bounds":[[2,7,6,1]]}"#,
    )?;
    let mut mesh = Mesh::default();
    mesh.partition(&walls, 7., 7., [false, false, false, true], [false; 2]);
    let front = |id: &str| {
        mesh.0[id].iter().flat_map(|(quad, _)| quad.iter().map(|p| p[2])).fold(0., f32::max)
    };
    assert_eq!(front(&walls.side), 7.875);
    assert_eq!(front(&walls.trim), 7.875);
    assert_eq!(front(&walls.cap), 7.8125);
    Ok(())
}

#[test]
fn champion_generator_matches_the_plan() -> Result<()> {
    let mut plan: Plan = serde_json::from_str(include_str!("../../../../../../maps/plans/champion.json"))?;
    plan.expand_room()?;
    let blocked = plan.validate()?;
    let league = rom_asset!("assets/models/hgss/league/291.nsbmd");
    let hall = rom_asset!("assets/models/hgss/league/295.nsbmd");
    let body = champion::model(league, hall)?;
    let expected = wrap_block(&body, &plan, &plan.rows, &blocked, [0, 0], 0)?;
    assert!(champion::block(league, hall)? == expected);
    Ok(())
}

#[test]
fn compact_blocks_keep_the_fold_of_path_corners() {
    let mut mesh = Mesh::default();
    let path = |x: i32, z: i32| (0..4).contains(&x) && (0..4).contains(&z);
    for z in 0..4 {
        for x in 0..4 {
            mesh.path_border(x, z, ["michi01a", "michi01b"], 0., |dx, dz| path(x + dx, z + dz));
        }
    }
    let faces = &mesh.0["michi01a"];
    let (turned, straight): (Vec<Face>, Vec<Face>) = faces
        .iter()
        .partition(|(_, uv)| uv[0][0] - uv[1][0] + uv[2][0] - uv[3][0] != 0.);
    assert_eq!(turned.len(), 4);
    let strips = |faces: &[Face]| {
        pack_terrain(faces, None).chunks_exact(4).any(|w| w == 3u32.to_le_bytes())
    };
    assert!(strips(&straight));
    for corner in turned {
        assert!(straight.iter().all(|edge| !strips(&[corner, *edge])));
    }
}

#[test]
fn league_arch_leaves_three_tiles_clear_over_land_or_water() {
    let mut plan = Plan::blank();
    plan.rows[5][4] = Cell::Auto(LeagueArch);
    assert!(plan.validate().is_err());
    plan.rows[5][8] = Cell::Auto(LeagueWall);
    for terrain in [PathTile, Water] {
        plan.rows[5][5..8].fill(Cell::Auto(terrain));
        let blocked = plan.validate().unwrap();
        assert!(blocked[5 * 32 + 4] && blocked[5 * 32 + 8]);
        assert!((5..8).all(|x| blocked[5 * 32 + x] == (terrain == Water)));
        let mut mesh = Mesh::default();
        mesh.league_wall(&plan.rows, 4, 5);
        let roof = &mesh.0[LEAGUE_MATERIALS[0]];
        for x in 5..8 {
            assert!(roof.iter().any(|(face, _)| face[0][0] == x as f32
                && face[1][0] == x as f32 + 1.
                && face.iter().all(|p| p[1] > 2.)));
        }
    }
}

#[test]
fn tree_groups_keep_both_widths_and_all_layers_across_blocks() {
    let mut plan = Plan::blank();
    plan.trees = Some(TreeKind::Floccesy);
    plan.rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    for x in (16..56).step_by(4) {
        plan.rows[8][x] = Cell::Auto(if x % 8 == 0 { Tree } else { ForestTree });
    }
    for z in (12..32).step_by(2) {
        for x in (0..60).step_by(4) {
            plan.rows[z][x] = Cell::Auto(Tree);
        }
    }
    for left in [0, 32] {
        let mesh = outdoor_geometry(
            &plan.rows, [left, 0], &Atlas::new(), None, false, None,
            plan.trees, false, &|_, _| 0.,
        );
        assert!(!mesh.0.contains_key(TreeKind::Green.layers()[0]));
        for x in (16..56).step_by(4).filter(|x| (left..left + 32).contains(x)) {
            let [side, crown, top] = TreeKind::Floccesy.layers();
            let start = (x - left) as f32;
            let width = if x % 8 == 0 { 2. } else { 3. };
            for layer in [side, crown, top, "ki02c"] {
                assert!(mesh.0[layer].iter().any(|(q, _)| q[0][0] == start && q[1][0] == start + width));
            }
        }
    }
}

#[test]
fn forest_edges_leave_the_northern_approach_and_paths_clear() {
    let mut mesh = Mesh::default();
    mesh.forest_edges(TreeKind::Round);
    let crowns = &mesh.0["ki03dx"];
    assert_eq!(crowns.len(), 16 * 8);
    for (points, _) in crowns {
        let [x, _, z] = points[0];
        let margin = if z <= 0. { 0. } else { 1. };
        assert!(x + 2. <= margin || x >= 32. - margin);
        assert!(x >= -12. && x + 2. <= 44.);
    }
}

#[test]
fn plateau_steps_meet_the_landing_across_a_block_boundary() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 64];
    for row in &mut rows[28..=32] {
        row[29..35].fill(Cell::Auto(PlateauEdge));
    }
    rows[31][31..33].fill(Cell::Auto(Plateau));
    rows[32][31..33].fill(Cell::Auto(StairsNorth));
    for first in [0, 32] {
        let upper = outdoor_geometry(&rows, [first, 0], &Atlas::new(), None, false, None, None, false, &|_, _| 0.);
        let lower = outdoor_geometry(&rows, [first, 32], &Atlas::new(), None, false, None, None, false, &|_, _| 0.);
        let x = if first == 0 { 31. } else { 0. };
        let steps = &lower.0[STAIR_STONE];
        assert_eq!(steps.len(), 16);
        assert_eq!(steps[0].0[0], [x, 0., 1.]);
        assert_eq!(steps[15].0[3], [x, 1., 0.]);
        assert!(upper.0[PLATEAU_TOP]
            .iter()
            .any(|(face, _)| { face[0] == [x, 1., 32.] && face[1] == [x + 1., 1., 32.] }));
        for pair in steps.windows(2) {
            assert_eq!(pair[0].0[3], pair[1].0[0]);
            assert_eq!(pair[0].0[2], pair[1].0[1]);
        }
    }
    assert_eq!(walk_plane(Grass, 0), [0; 4]);
    for terrain in [Plateau, CavePlateau, CaveLadderUp, CaveLadderDown] {
        assert_eq!(walk_plane(terrain, 31), [0, 0, 14, 0]);
    }
    assert_eq!(walk_plane(StairsNorth, 0), [8, 0, 248, 1]);
    assert_eq!(walk_plane(StairsNorth, 15), [8, 0, 0, 0]);
    assert_eq!(walk_plane(StairsNorth, 24), [8, 0, 68, 0]);
}

#[test]
fn circular_kerbs_cover_every_cut_tile_and_leave_crossings_intact() {
    let road = RingRoad {
        center: [32, 32],
        radii: [19, 20, 24, 25],
        crossing_half_width: 4,
        materials: ["inner", "kerb", "road", "kerb", "outer"].map(String::from),
    };
    let mut atlas = Atlas::new();
    for id in &road.materials {
        atlas.insert(
            id.clone(),
            textures::Surface::new(kenon_core::image::Rgba::new(16, 16)),
        );
    }
    let mut split = 0;
    for x in 0..64 {
        for z in 0..64 {
            let mut mesh = Mesh::default();
            if !mesh.road_tile(&road, x as f32, z as f32, &atlas) {
                continue;
            }
            split += 1;
            assert!(!(28..36).contains(&x) && !(28..36).contains(&z));
            let mut area = 0.;
            for (p, uv) in mesh.0.values().flatten() {
                for i in 0..4 {
                    let a = p[i];
                    let b = p[(i + 1) % 4];
                    area += (b[0] - a[0]) * (a[2] + b[2]) / 2.;
                    assert!((a[0] - x as f32 - uv[i][0] / 16.).abs() < 1e-5);
                    assert!((a[2] - z as f32 - uv[i][1] / 16.).abs() < 1e-5);
                }
            }
            assert!((area - 1.).abs() < 1e-4, "({x},{z}) area={area}");
        }
    }
    assert!(split > 300);
}

#[test]
fn pool_edges_join_the_deck_without_walls_between_water_tiles() {
    let source = include_str!("../../../../../../maps/plans/cerulean-gym.json");
    let mut plan: Plan = serde_json::from_str(source).unwrap();
    plan.expand_room().unwrap();
    let mut m = Mesh::default();
    let room = plan.room.as_ref().unwrap();
    // Middle of the basin, then a tile below a straight walkway.
    m.pool_tile(&plan.rows, room, 14, 12);
    let water = &m.0["sea_mizu1"];
    assert_eq!(water.len(), 1);
    assert!(water[0].0.iter().all(|v| v[1] == WATER_LEVEL));
    assert!(!m.0.contains_key(btx::POOL));
    m.pool_tile(&plan.rows, room, 6, 11);
    assert_eq!(m.0["sea_mizu1"].len(), 2);
    let faces = &m.0[btx::POOL];
    assert_eq!(faces.len(), 2);
    assert_eq!(faces[0].0.map(|v| v[1]), [WATER_LEVEL, WATER_LEVEL, 0., 0.]);
    m.pool_tile(&plan.rows, room, 6, 10);
    assert_eq!(m.0["sea_mizu1"].len(), 2);
    assert!(m.0[btx::POOL][2].0.iter().all(|v| v[1] == 0.));
    let image = btx::preview(btx::POOL).unwrap();
    assert_eq!((image.width, image.height), (64, 64));
    assert_ne!(image.get(51, 3), image.get(35, 3));
    let mut bad: Plan = serde_json::from_str(source).unwrap();
    bad.room.as_mut().unwrap().pool_ladders.push([14, 12]);
    assert!(bad.expand_room().is_err());
}

#[test]
fn pass_margin_extends_only_the_outer_block() {
    let rows = vec![vec![Cell::Auto(Grass); 32]; 64];
    for (margin, start, expected) in [
        (PassMargin::North, 0, (-6, 32)),
        (PassMargin::North, 32, (0, 32)),
        (PassMargin::South, 0, (0, 32)),
        (PassMargin::South, 32, (0, 38)),
    ] {
        let mesh = outdoor_geometry(&rows, [0, start], &Atlas::new(), None, false, Some(margin), None, false, &|_, _| 0.);
        let z = mesh.0["grass01ax"]
            .iter()
            .flat_map(|(points, _)| points.map(|p| p[2] as i32));
        assert_eq!((z.clone().min().unwrap(), z.max().unwrap()), expected);
    }
}

#[test]
fn cliffs_share_the_rim_across_blocks() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    rows[10][31..33].fill(Cell::Auto(Cliff));
    let mut m = Mesh::default();
    m.cliff(&rows, 31, 10);
    m.cliff(&rows, 32, 10);
    let roofs = &m.0[CLIFF_TOP];
    assert_eq!(roofs[0].0[1], roofs[1].0[0]);
    assert_eq!(roofs[0].0[2], roofs[1].0[3]);
    assert_eq!(m.0[CLIFF_FACE].len(), 6);
}

#[test]
fn upper_cliff_meets_the_lower_terrace_at_a_chunk_boundary() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    rows[10][31] = Cell::Auto(Cliff);
    rows[10][32] = Cell::Auto(UpperCliff);
    let mut m = Mesh::default();
    m.cliff(&rows, 31, 10);
    m.cliff(&rows, 32, 10);
    let roofs = &m.0[CLIFF_TOP];
    let wall = m.0[CLIFF_FACE]
        .iter()
        .find(|(p, _)| p[0] == roofs[0].0[2] && p[1] == roofs[0].0[1])
        .unwrap()
        .0;
    assert_eq!(wall[2], roofs[1].0[0]);
    assert_eq!(wall[3], roofs[1].0[3]);
    assert!(wall[2][1] > wall[1][1] + 1.);
}

#[test]
fn cave_rock_keeps_the_bare_floor_it_stands_on() {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 5]; 5];
    rows[2][2] = Cell::Auto(CaveRock);
    rows[1][3] = Cell::Texture("km118_080".into());
    assert_eq!(ground_id(&rows, 2, 2, false), None);
    rows[2][1..4].fill(Cell::Texture("km118_080".into()));
    rows[1][2] = Cell::Texture("km118_080".into());
    rows[2][2] = Cell::Auto(CaveRock);
    assert_eq!(ground_id(&rows, 2, 2, false), Some("km118_080"));
}

#[test]
fn compact_vertices_preserve_positions_and_uvs() {
    let mut m = Mesh::default();
    m.floor("grass", 0., 0., 0., 32., 32.);
    m.floor("grass", 0., 0., 0.125, 1.125, 1. / 32.);
    // Two tiles sharing an edge and its UVs, off the 1/16 grid and sloped.
    let row = |x: f32, u: f32| {
        (
            [[x, 0., 1.], [x + 0.9, 0., 1.], [x + 0.9, 1.03, 0.2], [x, 1.03, 0.2]],
            [[u, 16.], [u + 16., 16.], [u + 16., 0.], [u, 0.]],
        )
    };
    m.0.get_mut("grass").unwrap().extend([row(0., 0.), row(0.9, 16.), row(9.3, 0.)]);
    let faces = &m.0["grass"];
    let full = display_list(faces);
    let compact = encode_faces(faces, true, "");
    assert!(compact.len() < full.len() * 3 / 4);
    let decode = |bytes: &[u8]| {
        let mut corners: Vec<_> = nsbmd::decode_list(bytes)
            .into_iter()
            .flatten()
            .map(|v| (v.pos.map(f32::to_bits), v.uv.map(f32::to_bits)))
            .collect();
        corners.sort();
        corners.dedup();
        corners
    };
    assert_eq!(decode(&full), decode(&compact));
    // Strips keep every triangle on the same side.
    let area = |bytes: &[u8]| {
        nsbmd::decode_list(bytes)
            .into_iter()
            .map(|[a, b, c]| {
                let edge = |v: &nsbmd::Vertex, i: usize| v.pos[i] - a.pos[i];
                edge(&b, 2) * edge(&c, 0) - edge(&b, 0) * edge(&c, 2)
            })
            .fold((0., 0.), |(up, down): (f32, f32), v| (up + v.max(0.), down + v.min(0.)))
    };
    let (full, compact) = (area(&full), area(&compact));
    assert!((full.0 - compact.0).abs() < 1e-3 && (full.1 - compact.1).abs() < 1e-3);
}

#[test]
fn round_trip_ground_quad() {
    let mut m = Mesh::default();
    m.floor("grass", 0., 0., 0., 32., 32.);
    let triangles = nsbmd::decode_list(&display_list(&m.0["grass"]));
    assert_eq!(triangles.len(), 2);
    for v in triangles.into_iter().flatten() {
        assert_eq!(v.pos[0].abs(), 4.);
        assert_eq!(v.pos[2].abs(), 4.);
        assert_eq!(v.uv, [(v.pos[0] + 4.) * 64., (v.pos[2] + 4.) * 64.]);
    }
}

#[test]
fn all_path_neighbourhoods() {
    // Clockwise from north. Every quadrant must cover one quarter tile
    // and meet the adjoining path at sand, or grass at an open edge.
    let neighbours = [
        (0, -1),
        (1, -1),
        (1, 0),
        (1, 1),
        (0, 1),
        (-1, 1),
        (-1, 0),
        (-1, -1),
    ];
    for mask in 0u16..256 {
        let path = |x, z| {
            neighbours
                .iter()
                .enumerate()
                .any(|(i, &p)| p == (x, z) && mask & (1 << i) != 0)
        };
        let mut mesh = Mesh::default();
        mesh.path_border(16, 16, ["michi01a", "michi01b"], 0., path);
        let mut area = 0.;
        let mut midpoints = [0; 4];
        for (mat, faces) in mesh.0 {
            for [a, b, c] in nsbmd::decode_list(&display_list(&faces)) {
                let [x, _, z] = a.pos;
                let twice_area = (b.pos[2] - z) * (c.pos[0] - x) - (b.pos[0] - x) * (c.pos[2] - z);
                assert!(twice_area > 0., "reversed triangle for mask {mask}");
                area += twice_area * 8.;
                for vertex in [a, b, c] {
                    let dx = (vertex.pos[0] * 8.) as i32 - 1;
                    let dz = (vertex.pos[2] * 8.) as i32 - 1;
                    let sand = mat == "michi01b" || vertex.uv[1] == 16.;
                    let expected = match (dx, dz) {
                        (0, 0) => true,
                        (0, _) | (_, 0) => {
                            let side = neighbours.iter().position(|&p| p == (dx, dz)).unwrap() / 2;
                            midpoints[side] += 1;
                            path(dx, dz)
                        }
                        _ => path(dx, 0) && path(0, dz) && path(dx, dz),
                    };
                    assert_eq!(sand, expected, "mask {mask} at {dx},{dz}");
                }
            }
        }
        assert_eq!(area, 1.);
        assert_eq!(midpoints, [2; 4]);
    }
}

#[test]
fn pavement_covers_each_inside_corner_once() {
    let slab = textures::Surface::new(kenon_core::image::Rgba::new(16, 16));
    let corners = [(-1, -1), (1, -1), (-1, 1), (1, 1)];
    for mask in 0u8..16 {
        let mut mesh = Mesh::default();
        mesh.pavement(0, 0, "slab", &slab, |x, z| {
            !corners
                .iter()
                .enumerate()
                .any(|(i, &pos)| pos == (x, z) && mask & (1 << i) != 0)
        });
        let mut covered = [[None; 16]; 16];
        for (mat, quads) in &mesh.0 {
            for (points, _) in quads {
                let xs = points.map(|p| (p[0] * 16.) as usize);
                let zs = points.map(|p| (p[2] * 16.) as usize);
                for z in *zs.iter().min().unwrap()..*zs.iter().max().unwrap() {
                    for x in *xs.iter().min().unwrap()..*xs.iter().max().unwrap() {
                        assert!(covered[z][x].replace(mat.as_str()).is_none());
                    }
                }
            }
        }
        for (z, row) in covered.iter().enumerate() {
            for (x, &mat) in row.iter().enumerate() {
                let i = usize::from(x >= 8) + 2 * usize::from(z >= 8);
                let edge = x.min(15 - x) < 3 && z.min(15 - z) < 3 && mask & (1 << i) != 0;
                assert_eq!(mat, Some(if edge { "michi01a" } else { "slab" }));
            }
        }
    }
}

#[test]
fn vermilion_crossroads_join_across_blocks_without_a_curb() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    let mut atlas = Atlas::new();
    for (x, id) in [(31, "hg_ve_ew"), (32, "hg_ve_ns")] {
        rows[10][x] = Cell::Texture(id.into());
        atlas.insert(id.into(), textures::Surface::new(btx::preview(id).unwrap()));
    }
    for (first, id, inner, u) in [(0, "hg_ve_ew", 1, 32.), (32, "hg_ve_ns", 0, 0.)] {
        let mut mesh = Mesh::default();
        mesh.ground_row(&rows, 10, first, &atlas, None);
        let faces = &mesh.0[id];
        assert_eq!(faces.len(), 4); // one slab and three exposed sides
        let (points, uv) = faces[0];
        assert_eq!(points[inner][0], 32.);
        assert_eq!(uv[inner][0], u);
        for (_, uv) in &faces[1..] {
            assert!(uv.iter().all(|p| (32.0..=48.0).contains(&p[1])));
        }
    }
}

#[test]
fn saffron_barriers_keep_openings_above_the_paving() {
    let mut rows = vec![vec![Cell::Auto(PathTile); 32]; 32];
    rows[10][5..9].fill(Cell::Painted {
        terrain: Fence,
        texture: "hg_sa_walk".into(),
    });
    let mut atlas = Atlas::new();
    for id in ["hg_sa_walk", btx::SAFFRON_FENCE] {
        atlas.insert(id.into(), textures::Surface::new(btx::preview(id).unwrap()));
    }
    let mesh = geometry(&rows, [0, 0], &atlas);
    assert_eq!(mesh.0["hg_sa_walk"].len(), 1);
    assert_eq!(mesh.0[btx::SAFFRON_FENCE].len(), 1);
    assert!(atlas[btx::SAFFRON_FENCE].transparent);
    assert!(!atlas["hg_sa_walk"].transparent);
}

#[test]
fn pavement_meets_other_paths_without_a_grass_seam() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    rows[10][30] = Cell::Auto(PathTile);
    rows[10][31..33].fill(Cell::Pavement {
        pavement: "slab".into(),
    });
    let mut atlas = Atlas::new();
    let mut slab = kenon_core::image::Rgba::new(16, 16);
    slab.pixels.fill(255);
    atlas.insert("slab".into(), textures::Surface::new(slab));
    for (first, edges, width) in [(0, 2, 16.), (32, 3, 13.)] {
        let mut mesh = Mesh::default();
        mesh.ground_row(&rows, 10, first, &atlas, None);
        let (points, uv) = mesh.0["slab"][0];
        assert_eq!(uv, [[0., 13.], [width, 13.], [width, 3.], [0., 3.]]);
        assert_eq!(points[0][0], if first == 0 { 31. } else { 32. });
        assert_eq!(
            mesh.0["michi01a"]
                .iter()
                .filter(|(p, _)| p[0][0] >= 31.)
                .filter(|(_, uv)| uv[2][1] == 5.)
                .count(),
            edges
        );
    }
}

#[test]
fn lawn_blends_at_the_perimeter_but_not_across_blocks() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    for row in &mut rows[9..12] {
        row[30..34].fill(Cell::Texture("michi03b".into()));
    }
    for first in [0, 32] {
        let mut mesh = Mesh::default();
        mesh.ground_row(&rows, 10, first, &Atlas::new(), None);
        // Only the two outward-facing quarters of the end tile need a border.
        assert_eq!(mesh.0["michi03a"].len(), 2);
        assert_eq!(mesh.0["michi03b"].len(), 6);
    }
}

#[test]
fn path_replaces_grass_without_overlapping_it() {
    let mut plan = Plan::blank();
    for row in &mut plan.rows[9..12] {
        row[5..27].fill(Cell::Auto(PathTile));
    }
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    assert_eq!(
        mesh.0["michi01b"]
            .iter()
            .filter(|(p, _)| p[1][0] - p[0][0] == 20.)
            .count(),
        1
    );
    let mut coverage = [[0; 64]; 64];
    for (p, _) in mesh.0.values().flatten() {
        let x = p.map(|v| (v[0] * 2.) as usize);
        let z = p.map(|v| (v[2] * 2.) as usize);
        for row in &mut coverage[*z.iter().min().unwrap()..*z.iter().max().unwrap()] {
            for count in &mut row[*x.iter().min().unwrap()..*x.iter().max().unwrap()] {
                *count += 1;
            }
        }
    }
    assert!(coverage.iter().flatten().all(|&count| count == 1));
}

#[test]
fn transparent_water_overlay_keeps_the_wave_surface_and_collision() {
    let mut plan = Plan::blank();
    plan.rows[5][6..9].fill(Cell::Auto(Water));
    plan.rows[5][7] = Cell::Painted {
        terrain: Water,
        texture: "stone".into(),
    };
    let mut atlas = Atlas::new();
    atlas.insert(
        "stone".into(),
        textures::Surface::new(kenon_core::image::Rgba::new(32, 32)),
    );
    assert!(plan.validate().unwrap()[5 * 32 + 7]);
    let mesh = geometry(&plan.rows, [0, 0], &atlas);
    let wave = &mesh.0["sea_mizu1"];
    assert_eq!(wave.len(), 3);
    assert_eq!(wave[0].1[1], wave[1].1[0]);
    assert_eq!(wave[1].1[1], wave[2].1[0]);
    assert_eq!(wave[1].0[0][1], WATER_LEVEL);
    assert!(mesh.0["stone"][0].0[0][1] > WATER_LEVEL);
}

#[test]
fn transparent_reef_preserves_water_level_and_uvs() {
    let mut plan = Plan::blank();
    plan.rows[7][10] = Cell::Painted {
        terrain: Water,
        texture: "reef".into(),
    };
    let mut atlas = Atlas::new();
    atlas.insert(
        "reef".into(),
        textures::Surface::new(kenon_core::image::Rgba::new(16, 16)),
    );
    let mesh = geometry(&plan.rows, [0, 0], &atlas);
    let (pos, uv) = &mesh.0["sea_mizu1"][0];
    assert_eq!(pos[0], [10., WATER_LEVEL, 8.]);
    assert_eq!(uv[0], [160., 128.]);
    assert!(mesh.0["reef"][0].0[0][1] > WATER_LEVEL);
}

#[test]
fn canal_has_connected_banks_and_an_open_exit() {
    let mut plan = Plan::blank();
    for row in &mut plan.rows[23..] {
        row[10..14].fill(Cell::Auto(Water));
    }
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    let edges = 4 + 2 * 9;
    assert_eq!(mesh.0["sea_gake01"].len(), edges * 2);
    assert_eq!(mesh.0["sea_gake02"].len(), edges);
    let water = &mesh.0["sea_mizu1"];
    assert_eq!(water.len(), 9);
    for (pos, uv) in water {
        for (p, t) in pos.iter().zip(uv) {
            assert_eq!(p[1], WATER_LEVEL);
            assert_eq!(*t, [p[0] * 16., p[2] * 16.]);
        }
    }
    let mut ends = Vec::new();
    for (p, _) in &mesh.0["sea_gake02"] {
        ends.extend([p[0], p[1]]);
    }
    // Only the two points on the south boundary have no adjoining bank.
    for p in &ends {
        assert_eq!(
            ends.iter().filter(|q| *q == p).count(),
            if p[2] == 32. { 1 } else { 2 }
        );
    }
}

#[test]
fn projecting_land_joins_at_the_waterline() {
    let mut plan = Plan::blank();
    plan.rows[10][10..12].clone_from_slice(&tile::legacy(".~").unwrap());
    plan.rows[11][10..12].clone_from_slice(&tile::legacy("~~").unwrap());
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    let corner = [11.3125, WATER_LEVEL, 11.3125];
    assert_eq!(
        mesh.0["sea_gake02"]
            .iter()
            .filter(|(p, _)| p.contains(&corner))
            .count(),
        2
    );
}

#[test]
fn ledge_is_opaque_and_closed_after_gx_encoding() {
    for width in [1., 10.] {
        let mut mesh = Mesh::default();
        mesh.ledge(2., 4., width, [true, true]);
        let mut edges = BTreeMap::new();
        for (mat, faces) in mesh.0 {
            for tri in nsbmd::decode_list(&display_list(&faces)) {
                if mat == "sea_gake01" {
                    assert!(tri.iter().all(|v| v.uv[1] >= 3. && v.uv[1] <= 16.));
                }
                let [a, b, c] = tri.map(|v| v.pos);
                assert!((b[2] - a[2]) * (c[0] - a[0]) > (b[0] - a[0]) * (c[2] - a[2]));
                let points = tri.map(|v| v.pos.map(|x| (x * 4096.).round() as i32));
                for i in 0..3 {
                    let mut edge = [points[i], points[(i + 1) % 3]];
                    edge.sort();
                    *edges.entry(edge).or_insert(0) += 1;
                }
            }
        }
        // Only the perimeter sitting on the floor can have an unpaired edge.
        for ([a, b], count) in edges {
            assert_eq!(count, if a[1] == 0 && b[1] == 0 { 1 } else { 2 });
        }
    }
}

#[test]
fn ledge_continues_across_a_path() {
    let mut plan = Plan::blank();
    plan.rows[5][3..8].clone_from_slice(&tile::legacy("vvVVv").unwrap());
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    assert_eq!(mesh.0["sea_gake01"].len(), 5);
}

#[test]
fn ledge_bends_meet_both_slopes_across_blocks() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 64];
    rows[31][30] = Cell::Auto(WestLedge);
    rows[31][33] = Cell::Auto(EastLedge);
    rows[32][30..34].fill(Cell::Auto(Ledge));
    let blocks = [[0, 0], [32, 0], [0, 32], [32, 32]].map(|at| {
        let mut mesh = geometry(&rows, at, &Atlas::new());
        for (points, _) in mesh.0.values_mut().flatten() {
            for p in points {
                p[0] += at[0] as f32;
                p[2] += at[1] as f32;
            }
        }
        mesh
    });
    for (mat, depth, _, _) in LEDGE_SLOPES {
        let faces: Vec<_> = blocks.iter().flat_map(|m| &m.0[mat]).collect();
        for (d, h) in [(0., LEDGE_HEIGHT), (depth, 0.)] {
            for p in [
                [30.5 - d, h, 32.],
                [31., h, 32.5 + d],
                [33., h, 32.5 + d],
                [33.5 + d, h, 32.],
            ] {
                assert_eq!(
                    faces.iter().filter(|(pts, _)| pts.contains(&p)).count(),
                    2,
                    "{mat} {p:?}"
                );
            }
        }
    }
}

#[test]
fn fence_turns_at_both_corners_without_gaps() {
    let mut plan = Plan::blank();
    for row in &mut plan.rows[5..=7] {
        row[3] = Cell::Auto(Fence);
    }
    for z in [5, 7] {
        plan.rows[z][4] = Cell::Auto(Fence);
    }
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    let rails: Vec<_> = mesh.0["saku01a"]
        .chunks_exact(2)
        .map(|pair| (pair[0].0[0], pair[0].0[1]))
        .collect();
    assert_eq!(
        rails,
        [
            ([3.5, 0., 5.5], [5., 0., 5.5]),
            ([3.5, 0., 5.5], [3.5, 0., 6.]),
            ([3.5, 0., 6.], [3.5, 0., 7.]),
            ([3.5, 0., 7.5], [5., 0., 7.5]),
            ([3.5, 0., 7.], [3.5, 0., 7.5]),
        ]
    );
}

#[test]
fn fence_cap_meets_the_crossbar_below_the_pickets() {
    let mut mesh = Mesh::default();
    mesh.fence([9., 18.5], [12., 18.5]);
    let faces = &mesh.0["saku01a"];
    let (posts, _) = faces[0];
    let (cap, uv) = faces[1];
    let rail_y = posts[0][1] + (posts[3][1] - posts[0][1]) * 11. / 16.;
    assert!(cap.iter().all(|p| p[1] == rail_y));
    assert!(cap[3][2] < posts[0][2] && posts[0][2] < cap[0][2]);
    assert_eq!((uv[0][0], uv[3][0]), (27., 29.));
}

#[test]
fn cave_switches_use_one_castelia_button_per_tile_and_leave_pits_open() {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 32]; 32];
    rows[8][9..11].fill(Cell::Auto(CaveSwitch));
    rows[8][11] = Cell::Auto(CavePit);
    let mesh = geometry(&rows, [0, 0], &Atlas::new());
    let buttons = &mesh.0[CAVE_SWITCH];
    assert_eq!(buttons.len(), 2);
    for (i, (points, uv)) in buttons.iter().enumerate() {
        assert_eq!(points[3], [9. + i as f32, 0.03125, 8.]);
        assert_eq!(*uv, [[0., 16.], [16., 16.], [16., 0.], [0., 0.]]);
    }
    assert_eq!(mesh.0[BACKDROP].len(), 9);
    assert_eq!(mesh.0[PIT_WALL].len(), 9);
    assert!(!mesh.0.contains_key(STAIR_STONE));
}

#[test]
fn pit_rims_follow_cave_materials_without_changing_the_opening() {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 32]; 32];
    rows[8][11] = Cell::Auto(CavePit);
    let mut stone = geometry(&rows, [0, 0], &Atlas::new());
    stone.cave_palette(CavePalette::Slate);
    let ice = outdoor_geometry(&rows, [0, 0], &Atlas::new(), None, true, None, None, false, &|_, _| 0.);
    assert_eq!(stone.0[PIT_WALL], ice.0[PIT_WALL]);
    assert_eq!(stone.0[BACKDROP], ice.0[BACKDROP]);
    let rim = &stone.0[CavePalette::Slate.materials()[2]];
    assert_eq!(rim.len(), 9);
    assert!(rim.iter().map(|f| f.0).eq(ice.0[btx::ICE].iter().map(|f| f.0)));
}

#[test]
fn cave_palettes_keep_geometry_and_water() {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 32]; 32];
    rows[2][4] = Cell::Auto(CaveWall);
    rows[7][9] = Cell::Auto(Water);
    let stone = geometry(&rows, [0, 0], &Atlas::new());
    for palette in [CavePalette::Slate, CavePalette::DarkSlate, CavePalette::Crystal, CavePalette::Volcanic] {
        let mut mesh = geometry(&rows, [0, 0], &Atlas::new());
        mesh.cave_palette(palette);
        for (src, dst) in [CAVE_FLOOR, ROCK, ROCK_FACE].into_iter().zip(palette.materials()) {
            assert!(stone.0[src].iter().map(|f| f.0).eq(mesh.0[dst].iter().map(|f| f.0)));
        }
        assert_eq!(stone.0["sea_mizu1"], mesh.0["sea_mizu1"]);
    }
}

#[test]
fn ice_cave_keeps_the_water_and_walk_plane() -> Result<()> {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 32]; 32];
    rows[2][4] = Cell::Auto(CaveWall);
    rows[6][8] = Cell::Auto(CaveRock);
    rows[7][9] = Cell::Auto(Water);
    let stone = geometry(&rows, [0, 0], &Atlas::new());
    let ice = outdoor_geometry(&rows, [0, 0], &Atlas::new(), None, true, None, None, false, &|_, _| 0.);
    assert_eq!(stone.0[CAVE_FLOOR], ice.0[btx::FROST]);
    assert_eq!(stone.0["sea_mizu1"], ice.0["sea_mizu1"]);
    assert!(!ice.0.contains_key(ROCK_FACE));
    assert!(!stone.0.contains_key(btx::ICE));
    for id in [btx::ICE, btx::FROST] {
        assert!(!textures::Surface::new(btx::preview(id)?).transparent);
        assert_eq!(encode_faces(&ice.0[id], true, id)[0], 0x20);
    }
    assert!(ice.0[btx::ICE].iter().any(|(face, _)| {
        face.iter()
            .any(|&[x, y, z]| (8.0..9.0).contains(&x) && (6.0..7.0).contains(&z) && y > 1.)
    }));
    Ok(())
}

#[test]
#[ignore = "requires locally extracted Black/White game data"]
fn seafoam_floor_repeats_on_both_axes() -> Result<()> {
    let path = env::var_os("DATA")
        .map(PathBuf::from)
        .or_else(data_root::eidos_default)
        .unwrap();
    let b = Bridge::new(source::open(&path).1.unwrap());
    let mut atlas = textures::load(&b)?;
    let plans = Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps/plans");
    for suffix in ["", "-b1f", "-b2f", "-b3f", "-b4f"] {
        let file = plans.join(format!("seafoam-islands{suffix}.json"));
        let plan: Plan = serde_json::from_slice(&fs::read(file)?)?;
        for id in plan.textures() {
            if btx::is_generated(id) {
                atlas.insert(id.to_string(), textures::Surface::new(btx::preview(id)?));
            } else if let Some(img) = maprender::imported_ground(&b, id) {
                atlas.insert(id.to_string(), textures::Surface::new(img));
            }
        }
        let bytes = block(&b, &plan.rows, &plan.validate()?, [0, 0], 0, &atlas, &plan)?;
        let model = nsbmd::parse(&bytes[20..]).unwrap();
        let floor = model
            .materials
            .iter()
            .find(|m| m.texture.as_deref() == Some(btx::FROST))
            .unwrap();
        assert_eq!(floor.repeat, [true, true], "zone {}", plan.zone);
        assert_eq!(floor.flip, [false, false]);
    }
    Ok(())
}

#[test]
fn beach_edges_follow_grass_across_blocks_but_stop_at_cliffs() {
    let mut rows = vec![vec![Cell::Auto(Cliff); 64]; 32];
    rows[8][31] = Cell::Texture(btx::CAVE_SAND.into());
    let mut mesh = Mesh::default();
    mesh.ground_row(&rows, 8, 0, &Atlas::new(), None);
    // The sand runs under the neighbouring cliff, without a grass fringe.
    assert_eq!(mesh.0[btx::CAVE_SAND].len(), 2);
    assert!(!mesh.0.contains_key("michi01a"));
    rows[8][32] = Cell::Auto(TallGrass);
    let mut mesh = Mesh::default();
    mesh.ground_row(&rows, 8, 0, &Atlas::new(), None);
    assert_eq!(mesh.0["michi01a"].len(), 2);
    assert_eq!(mesh.0[btx::CAVE_SAND].len(), 3);
}

#[test]
fn cave_sand_blends_across_block_boundaries() {
    let mut rows = vec![vec![Cell::Auto(CaveFloor); 64]; 32];
    rows[8][31] = Cell::Texture(btx::CAVE_SAND.into());
    let left = geometry(&rows, [0, 0], &Atlas::new());
    let right = geometry(&rows, [32, 0], &Atlas::new());
    let seam = |mesh: &Mesh, local_x: f32| {
        let mut points = Vec::new();
        for (face, uv) in &mesh.0[btx::CAVE_SAND] {
            for (p, t) in face.iter().zip(uv) {
                if p[0] == local_x {
                    points.push((p[2] * 2.0, *t));
                }
            }
        }
        points
    };
    assert!(!seam(&left, 32.).is_empty());
    assert_eq!(seam(&left, 32.), seam(&right, 0.));
}

#[test]
fn distant_ground_repeats_without_saturating_uvs() {
    let rows = vec![vec![Cell::Auto(Grass); 160]; 160];
    let near = geometry(&rows, [0, 0], &Atlas::new());
    let far = geometry(&rows, [128, 128], &Atlas::new());
    assert_eq!(near.0, far.0);
}

#[test]
fn cave_has_a_solid_footprint_and_a_south_opening() {
    let mut plan = Plan::blank();
    plan.rows[5][6] = Cell::Auto(Cave);
    let blocked = plan.validate().unwrap();
    for row in 5..11 {
        assert!(blocked[row * 32 + 6..row * 32 + 14].iter().all(|&b| b));
    }
    assert!(!blocked[11 * 32 + 10]);
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    assert!(mesh.0[BACKDROP]
        .iter()
        .all(|(face, _)| face.iter().all(|p| p[1] > 0.)));
    let horizontal = |height| {
        mesh.0["gake_futa"]
            .iter()
            .any(|(face, _)| face.iter().all(|p| p[1] == height))
    };
    assert!(horizontal(1.875) && horizontal(3.125));
    assert!(mesh.0[BACKDROP]
        .iter()
        .any(|(face, _)| face.iter().all(|p| p[2] < 11.)));
}

#[test]
fn shrub_fits_one_cell_at_block_edge() {
    let mut plan = Plan::blank();
    plan.rows[31][30] = Cell::Auto(Grass);
    plan.rows[30][31] = Cell::Auto(Grass);
    plan.rows[31][31] = Cell::Auto(Shrub);
    let collision = plan.validate().unwrap();
    assert!(collision[1023] && !collision[1022] && !collision[991]);
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    for (points, _) in &mesh.0["ki02ax"] {
        for &[x, y, z] in points {
            assert!((31.0..=32.0).contains(&x) && (31.0..=32.0).contains(&z));
            assert!(y <= 1.1);
        }
    }
}

#[test]
fn hedge_turns_across_the_route_boundary_without_a_gap() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    for (x, z) in [(31, 12), (32, 12), (32, 13)] {
        rows[z][x] = Cell::Auto(Hedge);
    }
    let mut m = Mesh::default();
    m.hedge(&rows, 31, 12);
    m.hedge(&rows, 32, 12);
    m.hedge(&rows, 32, 13);
    let roofs = &m.0["ki02bx"];
    assert_eq!(roofs[0].0[1], roofs[1].0[0]);
    assert_eq!(roofs[0].0[2], roofs[1].0[3]);
    assert_eq!(roofs[1].0[0], roofs[2].0[3]);
    assert_eq!(roofs[1].0[1], roofs[2].0[2]);
    assert_eq!(m.0["mori01a"].len(), 8 * 2);
}

#[test]
fn cottage_pipe_spans_the_machines_without_blocking_the_floor() {
    let source = include_str!("../../../../../../maps/plans/route-25-house.json");
    let mut plan: Plan = serde_json::from_str(source).unwrap();
    plan.expand_room().unwrap();
    let before = plan.validate().unwrap();
    let pipe = plan.room.as_ref().unwrap().pipes[0];
    let mut m = Mesh::default();
    m.pipe(pipe);
    let faces = &m.0[btx::PIPE];
    assert!(faces
        .iter()
        .all(|(points, _)| points.iter().all(|p| p[1] > 1.8)));
    for machine in plan.props.iter().filter(|p| p.model == 32936) {
        assert!(faces
            .iter()
            .any(|(points, _)| points.iter().any(|p| p[0] == machine.at[0])));
    }
    plan.rows.clear();
    plan.room.as_mut().unwrap().pipes.clear();
    plan.expand_room().unwrap();
    assert_eq!(before, plan.validate().unwrap());
    for bad in [[5, 7, 5], [12, 5, 5], [5, 17, 5], [5, 12, 12]] {
        plan.rows.clear();
        plan.room.as_mut().unwrap().pipes = vec![bad];
        assert!(plan.expand_room().is_err());
    }
}

#[test]
fn east_west_bridge_rotates_and_repeats_across_chunk_seams() {
    let mut rows = vec![vec![Cell::Auto(Water); 64]; 64];
    for row in &mut rows[31..33] {
        row[25..39].fill(Cell::Auto(BridgeEw));
    }
    for first in [0, 32] {
        for start in [0, 32] {
            let mesh = geometry(&rows, [first, start], &Atlas::new());
            let wood = &mesh.0["hashi01a"];
            assert_eq!(wood.len(), 7);
            for ([a, b, c, _], uv) in wood {
                assert_eq!(b[2] - a[2], 1.);
                assert_eq!(c[0] - b[0], 1.);
                assert_eq!(uv[0][0], if start == 0 { 11. } else { 27. });
                assert_eq!((uv[0][0] - uv[1][0]).abs(), 16.);
                assert_eq!(uv[1][1] - uv[2][1], 16.);
            }
        }
    }
}

#[test]
fn bridge_deck_meets_both_rails_and_turns_at_the_bank() {
    let mut plan = Plan::blank();
    plan.rows[5][6] = Cell::Auto(Water);
    plan.rows[5][7] = Cell::Auto(Fence);
    for row in &mut plan.rows[6..10] {
        row[7] = Cell::Auto(Fence);
        row[8..11].fill(Cell::Auto(BridgeTile));
        row[11] = Cell::Auto(Fence);
    }
    let blocked = plan.validate().unwrap();
    assert_eq!(
        &blocked[6 * 32 + 7..6 * 32 + 12],
        &[true, false, false, false, true]
    );
    let mesh = geometry(&plan.rows, [0, 0], &Atlas::new());
    let wood = &mesh.0["hashi01a"];
    for x in [7.5, 11.5] {
        for z in [6., 10.] {
            assert!(wood.iter().any(|(face, _)| face.contains(&[x, 0.03125, z])));
            assert!(wood
                .iter()
                .any(|(face, _)| face.contains(&[x - 0.09375, 11. / 16., z])));
        }
    }
    let bank = &mesh.0["saku01a"];
    assert_eq!(bank[0].0[0], [7., 0., 5.5]);
    assert_eq!(bank[0].0[1], bank[2].0[0]);
    assert_eq!(bank[2].0[1], [7.5, 0., 6.]);
}

#[test]
fn fence_corners_and_junctions_match_on_both_sides_of_a_block_seam() {
    // At the cottage the corner is the last column of the western block.
    // Mirror it and also exercise a rail that continues through a junction.
    for corner in [31, 32] {
        for branch in [false, true] {
            let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
            rows[26][corner] = Cell::Auto(Fence);
            rows[27][31] = Cell::Auto(Fence);
            rows[27][32] = Cell::Auto(Fence);
            if branch {
                rows[27][if corner == 31 { 30 } else { 33 }] = Cell::Auto(Fence);
            }
            let mut spans = Vec::new();
            for first in [0, 32] {
                let mesh = geometry(&rows, [first, 0], &Atlas::new());
                for pair in mesh.0["saku01a"].chunks_exact(2) {
                    let [a, b, _, _] = pair[0].0;
                    if a[2] == b[2] {
                        assert_eq!(a[2], 27.5);
                        spans.push((a[0] + first as f32, b[0] + first as f32));
                    } else if a[2] == 27. {
                        assert_eq!(b[2], 27.5);
                    }
                }
            }
            let expected = match (corner, branch) {
                (31, false) => [(31.5, 32.), (32., 33.)],
                (32, false) => [(31., 32.), (32., 32.5)],
                (31, true) => [(30., 32.), (32., 33.)],
                _ => [(31., 32.), (32., 34.)],
            };
            assert_eq!(spans, expected);
        }
    }
}

#[test]
fn spiral_preserves_landings_and_collisions() {
    let source = include_str!("../../../../../../maps/plans/lavender-tower-2.json");
    let mut plan: Plan = serde_json::from_str(source).unwrap();
    plan.expand_room().unwrap();
    let blocked = plan.validate().unwrap();
    let events = events::encode(&plan, [0, 0]).unwrap();
    assert_eq!(plan.placed_props().count(), 1);
    let stair = plan.props.iter().find(|p| p.model == 32771).unwrap();
    let mut flight = Mesh::default();
    let steps = flight.spiral(Some(stair));
    let faces = &flight.0[btx::GRAVES];
    // Eidos cuts away a whole tread, including its handrail and posts.
    assert_eq!(steps, 72);
    assert_eq!(faces.len(), steps * 7);
    for i in 0..64 {
        let tread = &faces[i / 2 * 14 + (i % 2) * 8].0;
        assert!(tread.iter().all(|v| v[1] == (i+1) as f32 * 10. / 64.));
    }
    let area = plan.spiral_area(0, 0).unwrap();
    assert_eq!(&area[8..12], b"SPRL");
    for (word, tile) in area[12..].chunks_exact(4).zip([6, 13, 22, 13]) {
        assert_eq!(word, ((tile * 16 + 8) * 4096i32).to_le_bytes());
    }
    plan.room.as_mut().unwrap().spiral_stairs = false;
    assert_eq!(plan.placed_props().count(), 2);
    assert_eq!(plan.validate().unwrap(), blocked);
    assert_eq!(events::encode(&plan, [0, 0]).unwrap(), events);
}

#[test]
fn graves_have_distinct_finishes_and_block_one_tile() {
    let source = include_str!("../../../../../../maps/plans/route-2-house.json");
    let mut plan: Plan = serde_json::from_str(source).unwrap();
    let grave = || Grave {
        at: [3, 6],
        gold: true,
    };
    plan.room.as_mut().unwrap().graves.push(grave());
    plan.expand_room().unwrap();
    let blocked = plan.validate().unwrap();
    assert!(blocked[6 * 32 + 3]);
    assert!(!blocked[6 * 32 + 4]);
    let mut m = Mesh::default();
    m.grave([3, 6], false);
    m.grave([4, 6], true);
    let faces = &m.0[btx::GRAVES];
    assert_eq!(faces.len(), 10);
    assert_ne!(faces[0].1, faces[5].1);
    btx::preview(btx::GRAVES).unwrap();
    let mut bad: Plan = serde_json::from_str(source).unwrap();
    bad.room.as_mut().unwrap().graves = vec![grave(), grave()];
    assert!(bad.expand_room().is_err());
}

#[test]
fn stepped_wall_panels_face_the_longer_column() {
    let mut m = Mesh::default();
    m.wall_step("wall", 2., 8, 6);
    m.wall_step("wall", 3., 6, 8);
    m.wall_step("wall", 4., 8, 8);
    let faces = &m.0["wall"];
    assert_eq!(faces.len(), 4);
    for i in 0..2 {
        assert_eq!(faces[i].0[0][2], faces[i + 2].0[1][2]);
        assert_eq!(faces[i].0[1][2], (6 + i) as f32 - WALL_INSET);
    }
}

#[test]
fn gate_has_two_entries_on_each_side() {
    let mut m = Mesh::default();
    m.double_gate(11., 2.);
    let awnings: Vec<_> = m.0[GATE_MATERIALS[0]]
        .iter()
        .filter(|(p, _)| p[0][1] == 2.5)
        .collect();
    assert_eq!(awnings.len(), 4);
    for (p, _) in awnings {
        assert!((p[1][2] - p[0][2]) * (p[2][0] - p[0][0]) > 0.);
    }
    let faces = &m.0[GATE_MATERIALS[3]];
    for x in [11., 17.] {
        let mut spans: Vec<_> = faces
            .iter()
            .filter(|(p, _)| p.iter().all(|q| q[0] == x))
            .map(|(p, _)| (p[0][2].min(p[1][2]), p[0][2].max(p[1][2])))
            .collect();
        spans.sort_by(|a, b| a.0.total_cmp(&b.0));
        assert_eq!(spans, [(3., 6.), (10., 13.)]);
    }
}

#[test]
fn bedroom_rug_keeps_the_checks_between_two_borders() {
    let mut m = Mesh::default();
    m.bordered_rug("hg_i_rugpur", [5, 5, 6, 4], true);
    let strips = &m.0["hg_i_rugpur"];
    assert_eq!(strips.len(), 6);
    for (col, (p, uv)) in strips.iter().enumerate() {
        assert_eq!(p[0][0], 5. + col as f32);
        assert_eq!(p[1][0], 6. + col as f32);
        assert_eq!(uv[0][0], [0., 8., 8., 8., 8., 24.][col]);
        assert_eq!(uv[1][0] - uv[0][0], 16.);
    }
}

#[test]
fn runner_keeps_bands_only_at_the_ends() {
    let mut m = Mesh::default();
    m.bordered_rug("hg_i_rugred", [6, 4, 3, 6], true);
    let strips = &m.0["hg_i_rugred"];
    assert_eq!(strips.len(), 6);
    for (row, (p, uv)) in strips.iter().enumerate() {
        assert_eq!(p[3][2], 4. + row as f32);
        assert_eq!(p[0][2], 5. + row as f32);
        assert_eq!(uv[3][1], if row == 0 { 0. } else { 16. });
        assert_eq!(uv[0][1], [16., 32., 32., 32., 32., 0.][row]);
    }
}

#[test]
fn long_rugs_repeat_only_the_center_at_native_scale() {
    let mut m = Mesh::default();
    for (id, w, h) in [("hg_i_rugred", 19, 2), ("hg_i_rugpur", 3, 12)] {
        m.bordered_rug(id, [0, 0, w, h], false);
        let mut area = 0.;
        for (p, uv) in &m.0[id] {
            let width = p[1][0] - p[0][0];
            let height = p[0][2] - p[3][2];
            area += width * height;
            assert_eq!(uv[1][0] - uv[0][0], width * 16.);
            assert_eq!((uv[0][1] - uv[3][1]).abs(), height * 16.);
            assert!(uv.iter().flatten().all(|v| (0.0..=64.0).contains(v)));
        }
        assert_eq!(area, (w * h) as f32);
    }
}

#[test]
fn carpet_repeats_at_sixteen_texels_per_tile() {
    let mut m = Mesh::default();
    m.tiled_carpet("rug", [5, 5, 6, 4], [32, 32]);
    assert_eq!(m.0["rug"].len(), 6);
    for (p, uv) in &m.0["rug"] {
        assert_eq!(uv[1], [32., 32.]);
        assert_eq!(p[1][0] - p[0][0], 2.);
        assert_eq!(p[0][2] - p[3][2], 2.);
    }
}

#[test]
fn rocks_turn_by_tile_and_stay_on_it() {
    // Faces of one tile, from its corner and without the variation in height.
    let shape = |mesh: &Mesh, material: &str, x: usize, z: usize| -> Vec<[i32; 2]> {
        let on = |p: &Point| (0. ..=1.).contains(&(p[0] - x as f32)) && (0. ..=1.).contains(&(p[2] - z as f32));
        mesh.0[material].iter().map(|(points, _)| points).filter(|p| p.iter().all(on))
            .flatten()
            .map(|p| [p[0] - x as f32, p[2] - z as f32].map(|v| (v * 512.).round() as i32))
            .collect()
    };
    let heading = |x: usize, z: usize| details::heading(874, x, z);
    for (terrain, ground, ice, material, faces) in [
        (CaveRock, CaveFloor, false, ROCK_FACE, 4),
        (CaveRock, CaveFloor, true, btx::ICE, 18),
        (SeaRock, Water, false, SEA_ROCK, 11),
    ] {
        let mut rows = vec![vec![Cell::Auto(ground); 64]; 32];
        for row in &mut rows[4..8] {
            row[36..44].fill(Cell::Auto(terrain));
        }
        let build = |rows: &[Row], first| {
            outdoor_geometry(rows, [first, 0], &Atlas::new(), None, ice, None, None, false, &heading)
        };
        let mesh = build(&rows, 32);
        // Side by side rocks touch at most: each one keeps every face on its tile.
        assert_eq!(mesh.0[material].len(), 32 * faces);
        for z in 4..8 {
            for x in 4..12 {
                let rock = shape(&mesh, material, x, z);
                assert_eq!(rock.len(), faces * 4, "{material} at {x}, {z}");
                assert_ne!(rock, shape(&mesh, material, x + 1, z));
                assert_ne!(rock, shape(&mesh, material, x, z + 1));
            }
        }
        // The same tile of the same zone gives the same rock, wherever the
        // zone lies in its matrix.
        let moved: Vec<Row> = rows.iter().map(|row| row[32..].to_vec()).collect();
        let again = build(&moved, 0);
        for z in 4..8 {
            for x in 4..12 {
                let (a, b) = (shape(&mesh, material, x, z), shape(&again, material, x, z));
                // Positions far into the matrix round differently.
                assert!(a.iter().flatten().zip(b.iter().flatten()).all(|(a, b)| a.abs_diff(*b) <= 1));
            }
        }
    }
}

#[test]
fn a_rock_in_a_meadow_shows_grass_around_its_foot() {
    let mut rows = vec![vec![Cell::Auto(Grass); 32]; 32];
    rows[8][8] = Cell::Auto(CaveRock);
    let mesh = geometry(&rows, [0, 0], &Atlas::new());
    assert!(!mesh.0.contains_key(CAVE_FLOOR));
    assert!(turf(&rows, 8, 8, true));
}

#[test]
fn sea_rocks_rise_from_the_water_without_banks() {
    let mut rows = vec![vec![Cell::Auto(Water); 32]; 32];
    rows[4][3] = Cell::Auto(SeaRock);
    let mesh = geometry(&rows, [0, 0], &Atlas::new());
    assert_eq!(mesh.0.len(), 2);
    assert_eq!(mesh.0["sea_mizu1"].len(), 32);
    let rock = &mesh.0[SEA_ROCK];
    assert_eq!(rock.len(), 11);
    for (points, _) in &rock[..8] {
        assert_eq!(points[0][1], WATER_LEVEL);
        assert!(points[2][1] > 0.);
    }
}

#[test]
fn rounded_ground_keeps_the_four_outer_vertices_grassy() {
    let mut rows = vec![vec![Cell::Auto(Grass); 32]; 32];
    for row in &mut rows[4..7] {
        row[3..6].fill(Cell::Rounded {
            rounded: "soil".into(),
        });
    }
    let mut atlas = Atlas::new();
    atlas.insert(
        "soil".into(),
        textures::Surface::new(kenon_core::image::Rgba::new(16, 16)),
    );
    let mesh = geometry(&rows, [0, 0], &atlas);
    let soil = &mesh.0["soil"];
    assert_eq!(soil.len(), 4 * 4 + 5);
    for (points, _) in soil {
        for [x, _, z] in points {
            assert!(!([3., 6.].contains(x) && [4., 7.].contains(z)));
        }
    }
}

#[test]
fn three_row_pier_keeps_nails_on_the_edges() {
    let mut rows = vec![vec![Cell::Auto(Water); 32]; 32];
    for row in &mut rows[2..5] {
        row[5] = Cell::Auto(BridgeEw);
    }
    let mesh = geometry(&rows, [0, 0], &Atlas::new());
    let boards = &mesh.0["hashi01a"];
    assert_eq!(boards.len(), 3);
    assert_eq!(boards[1].1[0][0], 16.);
    assert_eq!(boards[1].1[1][0], 32.);
}

#[test]
fn deckhouse_has_no_internal_walls_across_blocks() {
    let mut rows = vec![vec![Cell::Auto(Grass); 64]; 32];
    rows[9][31..33].fill(Cell::Auto(Deckhouse));
    for x in [0, 32] {
        let mesh = geometry(&rows, [x, 0], &Atlas::new());
        assert_eq!(mesh.0[CABIN_WALL].len(), 3);
        assert_eq!(mesh.0[CABIN_ROOF].len(), 1);
    }
}

#[test]
fn bow_joins_both_halves_of_the_hull_at_a_block_seam() {
    for slope in [BowNorth, BowSouth] {
        let mut rows = vec![vec![Cell::Auto(Water); 64]; 32];
        rows[9][31..33].fill(Cell::Auto(slope));
        for (x, corner) in [(0, 1), (32, 0)] {
            let mesh = geometry(&rows, [x, 0], &Atlas::new());
            assert_eq!(
                mesh.0[DECK_PLANKS][1].0[corner],
                [32. - x as f32, WATER_LEVEL, 9.5]
            );
            assert_eq!(mesh.0["saku01a"][0].0[corner], [32. - x as f32, 0., 9.5]);
        }
    }
}

#[test]
fn room_at_eastern_edge_masks_the_sky_behind_the_stairs() {
    let mut mesh = Mesh::default();
    mesh.room_backdrop([3, 3, 29, 18], 0);
    mesh.room_backdrop([2, 3, 12, 7], 0);
    mesh.room_backdrop([5, 5, 19, 16], 0);
    assert_eq!(mesh.0[BACKDROP][0].0[1][0], 47.);
    assert_eq!(mesh.0[BACKDROP][2].0[1][0], 47.);
    assert_eq!(mesh.0[BACKDROP][1].0[1][0], 36.);
}

#[test]
fn imported_floor_tiles_keep_texel_density_on_partial_cells() {
    let mut m = Mesh::default();
    let info = textures::Surface::new(kenon_core::image::Rgba::new(32, 16));
    for (x, w, h) in [
        (0., 1., 1.),
        (1., 1., 1.),
        (2., 0.375, 1.),
        (3., 1., WALL_INSET),
    ] {
        m.surface_tile("sand", &info, [x, 0., 0.], w, h);
    }
    for (points, uv) in &m.0["sand"] {
        assert_eq!(uv[3], [0., 0.]);
        assert_eq!(
            uv[1],
            [(points[1][0] - points[0][0]) * 32., points[0][2] * 16.]
        );
    }
}

#[test]
fn long_decks_repeat_boards_on_both_sides_of_a_block_boundary() {
    let mut rows = vec![vec![Cell::Auto(Water); 64]; 32];
    rows[5][25..39].fill(Cell::Auto(BridgeTile));
    for first in [0, 32] {
        let m = geometry(&rows, [first, 0], &Atlas::new());
        let mut width = 0.;
        for (face, uv) in &m.0["hashi01a"] {
            let span = face[1][0] - face[0][0];
            assert!(span > 0. && span <= 2.);
            assert_eq!((uv[1][0] - uv[0][0]).abs(), 16. * span);
            for (p, t) in face.iter().zip(uv) {
                if p[0] + first as f32 == 32. {
                    assert_eq!(t[0], 27.);
                }
            }
            width += span;
        }
        assert_eq!(width, 7.);
    }
}

#[test]
fn sand_runs_under_rocks_and_fades_into_grass_only() {
    let sand = || Cell::Texture(btx::CAVE_SAND.into());
    let mut rows = vec![vec![sand(); 32]; 32];
    for row in &mut rows {
        row[20..].fill(Cell::Auto(Grass));
    }
    rows[10][10] = Cell::Auto(CaveRock);
    rows[10][14] = Cell::Auto(Cliff);
    rows[10][25] = Cell::Auto(Cliff);
    assert_eq!(ground_id(&rows, 10, 10, true), Some(btx::CAVE_SAND));
    assert_eq!(ground_id(&rows, 14, 10, true), Some(btx::CAVE_SAND));
    assert_eq!(ground_id(&rows, 25, 10, true), None);
    let mut mesh = Mesh::default();
    mesh.ground_row(&rows, 10, 0, &Atlas::new(), None);
    // Only the two quarters facing the grass use the seasonal fringe.
    assert_eq!(mesh.0["michi01a"].len(), 2);
    assert!(!mesh.0.contains_key(CAVE_FLOOR));
}

#[test]
fn beaches_slope_into_the_water_without_a_stone_rim() {
    for (land, sandy) in [
        (Cell::Texture(btx::CAVE_SAND.into()), true),
        (Cell::Auto(Grass), false),
    ] {
        let mut rows = vec![vec![Cell::Auto(Water); 32]; 32];
        rows[8].fill(land);
        let mut mesh = Mesh::default();
        mesh.banks(&rows, 4, 9, true, false);
        assert_eq!(mesh.0.contains_key(btx::CAVE_SAND), sandy);
        assert_eq!(mesh.0.contains_key("sea_gake01"), !sandy);
        assert_eq!(mesh.0["sea_gake02"].len(), 1);
    }
}

#[test]
fn beaches_round_headlands_and_coves_within_the_water() {
    let sand = Cell::Texture(btx::CAVE_SAND.into());
    // Land fills all but the north-west quarter, then only the south-east one.
    for (cove, cells) in [(true, [[9, 9]].as_slice()), (false, [[9, 10], [10, 9]].as_slice())] {
        let mut rows = vec![vec![Cell::Auto(Water); 32]; 32];
        for (z, row) in rows.iter_mut().enumerate() {
            for (x, cell) in row.iter_mut().enumerate() {
                if (cove && (x > 9 || z > 9)) || (x > 9 && z > 9) {
                    *cell = sand.clone();
                }
            }
        }
        let mut mesh = Mesh::default();
        for &[x, z] in cells {
            mesh.banks(&rows, x, z, true, false);
        }
        // Both endpoints of each sloping sand edge must meet a matching
        // edge on the next face. A flat lip used to leave a triangular gap.
        let mut seams = Vec::new();
        for (p, _) in &mesh.0[btx::CAVE_SAND] {
            for j in 0..4 {
                let (a, b) = (p[j], p[(j + 1) % 4]);
                if a[1] < b[1] {
                    seams.push([a, b]);
                } else if b[1] < a[1] {
                    seams.push([b, a]);
                }
            }
        }
        let open = seams.iter().filter(|edge| {
            seams.iter().filter(|other| edge.iter().flatten().zip(other.iter().flatten())
                .all(|(a, b)| (a - b).abs() < 1e-4)).count() == 1
        }).count();
        assert_eq!(open, 2, "only the ends of the strip can be open");
        // Every arc meets the straight foam at the same distance from the land.
        let foam = &mesh.0["sea_gake02"];
        assert_eq!(foam.len(), 6);
        assert!(!mesh.0.contains_key("sea_gake01"));
        let ends: Vec<_> = foam
            .iter()
            .flat_map(|(p, _)| [(p[0], p[1])])
            .flat_map(|(a, b)| [a, b])
            .collect();
        for p in &ends {
            assert_eq!(p[1], WATER_LEVEL);
            // Joined on one side, except at the two outer ends.
            let shared = ends.iter().filter(|q| (0..3).all(|i| (p[i] - q[i]).abs() < 1e-4)).count();
            assert!(shared == 2 || p[0].fract() == 0. || p[2].fract() == 0., "{p:?}");
        }
        // The visible water edge never crosses the centre of a water tile.
        let limit = if cove { 9.5 } else { 9.62 };
        assert!(ends.iter().all(|p| p[0] > limit || p[2] > limit));
    }
}

#[test]
fn town_lawn_meets_the_meadow_under_a_fringe() {
    let mut rows = vec![vec![Cell::Texture("hg_grass".into()); 32]; 32];
    for row in &mut rows {
        row[20..].fill(Cell::Auto(Grass));
    }
    let mut atlas = Atlas::new();
    atlas.insert("hg_grass".into(), textures::Surface::new(btx::preview("hg_grass").unwrap()));
    let mut mesh = Mesh::default();
    mesh.ground_row(&rows, 10, 0, &atlas, None);
    assert_eq!(mesh.0["michi01a"].len(), 1);
    // One long strip, then the trimmed tile along the joint.
    assert_eq!(mesh.0["hg_grass"].len(), 2);
}

#[test]
fn a_road_stops_at_the_foot_of_a_fence() {
    let mut rows = vec![vec![Cell::Auto(Grass); 32]; 32];
    rows[10][10] = Cell::Verge {
        terrain: Fence,
        verge: "michi01b".into(),
        outer: None,
    };
    rows[10][11] = Cell::Auto(PathTile);
    let mut mesh = Mesh::default();
    mesh.verge(&rows, 10, 10, "michi01b");
    let span = |id: &str| {
        let xs = mesh.0[id][0].0.map(|p| p[0]);
        (xs[0].min(xs[1]), xs[0].max(xs[1]))
    };
    assert_eq!(span("grass01ax"), (10., 10.5));
    assert_eq!(span("michi01b"), (10.5, 11.));
    assert!(!turf(&rows, 10, 10, true));
}

#[test]
fn nugget_bridge_keeps_three_lanes_across_the_city_boundary() -> Result<()> {
    for (json, start, edge) in [
        (include_str!("../../../../../../maps/plans/route-24.json"), 32, 64.),
        (include_str!("../../../../../../maps/plans/cerulean.json"), 0, 0.),
    ] {
        let plan: Plan = serde_json::from_str(json)?;
        let blocked = plan.validate()?;
        let row = if start == 0 { 0 } else { 63 };
        // Isolate the join from city paving, which requires a separate texture atlas.
        let mut rows = vec![vec![Cell::Auto(Grass); 32]; 32];
        rows[row - start][5..12].clone_from_slice(&plan.rows[row][37..44]);
        for x in [37, 43] {
            assert_eq!(plan.rows[row][x].terrain(), Water);
        }
        let mesh = outdoor_geometry(
            &rows, [0, 0], &Atlas::new(), None, false, None, None,
            plan.nugget_bridge, &|_, _| 0.,
        );
        let i = row * plan.rows[0].len() + 38;
        assert_eq!(&blocked[i..i + 5], &[true, false, false, false, true]);
        for (name, x) in [("a12_gbb3", 38.5), ("a12_gbb2", 40.5), ("a12_gbb3", 42.5)] {
            assert!(mesh.0[name].iter().any(|(face, _)| face.contains(&[x - 32., 0.03125, edge - start as f32])));
        }
        assert!(mesh.0.contains_key("a12_gbb1"));
        assert!(mesh.0["sea_mizu1"].iter().any(|(face, _)| {
            face[0][0] <= 5. && face[1][0] >= 12. && face[0][1] == WATER_LEVEL
        }));
    }
    Ok(())
}
