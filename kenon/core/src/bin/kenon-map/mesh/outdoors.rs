use super::*;

#[cfg(test)]
pub(super) fn geometry(rows: &[Row], origin: [usize; 2], atlas: &Atlas) -> Mesh {
    outdoor_geometry(rows, origin, atlas, None, false, None, None, false, &|x, z| details::heading(ZONE, x, z))
}

#[allow(clippy::too_many_arguments)]
pub(super) fn outdoor_geometry(
    rows: &[Row],
    [first, start]: [usize; 2],
    atlas: &Atlas,
    road: Option<&RingRoad>,
    ice_cave: bool,
    margin: Option<PassMargin>,
    trees: Option<TreeKind>,
    nugget_bridge: bool,
    // Heading of the rock on a tile, counted from the corner of the block.
    heading: &dyn Fn(usize, usize) -> f32,
) -> Mesh {
    let mut m = Mesh::default();

    // Continue the pass behind the warp without adding any walkable cells.
    // Keep the extra rows in the cliff neighbourhood so the rim stays open.
    let north = matches!(margin, Some(PassMargin::North)) && start == 0;
    let south = matches!(margin, Some(PassMargin::South)) && start + 32 == rows.len();
    let mut padded = Vec::new();
    let extra = if north || south { 6 } else { 0 };
    let rows = if extra > 0 {
        if north {
            padded.resize(extra, rows[0].clone());
        }
        padded.extend_from_slice(rows);
        if south {
            padded.resize(rows.len() + extra, rows[rows.len() - 1].clone());
        }
        padded.as_slice()
    } else {
        rows
    };
    // The ground and shore pass sees one uninterrupted river. The deck,
    // rails and collision grid still use the original walkable cells.
    let mut river;
    let ground = if nugget_bridge {
        river = rows.to_vec();
        for (row, bed) in rows.iter().zip(&mut river) {
            for (x, cell) in bed.iter_mut().enumerate() {
                if row[x].terrain() == BridgeTile || bridge_side(row, x) {
                    *cell = Cell::Auto(Water);
                }
            }
        }
        river.as_slice()
    } else {
        rows
    };
    let open = open_air(rows);
    let north_rows = if north { extra } else { 0 };
    let heading = |x: usize, z: usize| heading(x - first, (z - start).saturating_sub(north_rows));
    for (z, row) in rows.iter().enumerate().skip(start).take(32 + extra) {
        m.ground_row(ground, z, first, atlas, road);
        if nugget_bridge {
            for col in first..first + 32 {
                if row[col].terrain() == BridgeTile || bridge_side(row, col) {
                    m.banks(ground, col as i32, z as i32, open, true);
                }
            }
        }
        let mut x = first;
        while x < first + 32 {
            let tile = row[x].terrain();
            let mut end = x + 1;
            // The substrate may change along a single continuous ledge.
            let ledge = horizontal_ledge;
            while end < first + 32
                && (row[end].terrain() == tile || ledge(tile) && ledge(row[end].terrain()))
            {
                end += 1;
            }
            let (left, top, w) = (x as f32, z as f32, (end - x) as f32);
            match tile {
                Water | SeaRock => {
                    for col in x..end {
                        if tile == SeaRock {
                            m.sea_rock(col, z, heading(col, z));
                        }
                        let river_edge = nugget_bridge && (col.saturating_sub(1)..=col + 1)
                            .any(|i| i < row.len() && bridge_side(row, i));
                        m.banks(ground, col as i32, z as i32, open, river_edge);
                    }
                }
                BowNorth | BowSouth => {
                    // Interpolate across the entire run, even at a block boundary.
                    let start = row[..x]
                        .iter()
                        .rposition(|c| c.terrain() != tile)
                        .map_or(0, |i| i + 1);
                    let stop = end
                        + row[end..]
                            .iter()
                            .take_while(|c| c.terrain() == tile)
                            .count();
                    let edge = |i| {
                        let t = (i - start) as f32 / (stop - start) as f32;
                        top + if tile == BowNorth { 1. - t } else { t }
                    };
                    let inside = if tile == BowNorth { top + 1. } else { top };
                    for i in x..end {
                        let (a, b) = (i as f32, (i + 1) as f32);
                        let (l, r) = (edge(i), edge(i + 1));
                        let (near, far) = if tile == BowNorth {
                            ([inside, inside], [l, r])
                        } else {
                            ([l, r], [inside, inside])
                        };
                        m.quad(
                            DECK_PLANKS,
                            [
                                [a, 0., near[0]],
                                [b, 0., near[1]],
                                [b, 0., far[1]],
                                [a, 0., far[0]],
                            ],
                            16.,
                            16.,
                        );
                        m.quad(
                            DECK_PLANKS,
                            [
                                [a, WATER_LEVEL, l],
                                [b, WATER_LEVEL, r],
                                [b, 0., r],
                                [a, 0., l],
                            ],
                            16.,
                            6.,
                        );
                        m.fence([a, l], [b, r]);
                    }
                }
                Deckhouse => {
                    for col in x..end {
                        let a = col as f32;
                        m.floor(CABIN_ROOF, a, top, 3.25, 1., 1.);
                        let corners = [[a, top], [a, top + 1.], [a + 1., top + 1.], [a + 1., top]];
                        for (i, (u, v)) in [
                            (col.wrapping_sub(1), z),
                            (col, z + 1),
                            (col + 1, z),
                            (col, z.wrapping_sub(1)),
                        ]
                        .into_iter()
                        .enumerate()
                        {
                            if !rows
                                .get(v)
                                .and_then(|r| r.get(u))
                                .is_some_and(|c| c.terrain() == Deckhouse)
                            {
                                m.wall_panel(CABIN_WALL, corners[i], corners[(i + 1) % 4]);
                            }
                        }
                    }
                }
                TallGrass => {
                    m.tall_grass(x, end, z, [left, top]);
                }
                EastLedge | WestLedge => {
                    for col in x..end {
                        m.side_ledge(
                            col as f32,
                            top,
                            tile == EastLedge,
                            [
                                z == 0 || rows[z - 1][col].terrain() != tile,
                                !rows.get(z + 1).is_some_and(|r| r[col].terrain() == tile)
                                    && ledge_corner(rows, col, z + 1) != Some(tile),
                            ],
                        );
                    }
                }
                Ledge | PathLedge => {
                    let bend_left = ledge_corner(rows, x, z) == Some(WestLedge);
                    let bend_right = ledge_corner(rows, end - 1, z) == Some(EastLedge);
                    if bend_left {
                        m.ledge_bend(left, top, false);
                    }
                    if bend_right {
                        m.ledge_bend((end - 1) as f32, top, true);
                    }
                    let begin = x + usize::from(bend_left);
                    let stop = end - usize::from(bend_right);
                    if stop > begin {
                        m.ledge(
                            begin as f32,
                            top,
                            (stop - begin) as f32,
                            [
                                !bend_left && (x == 0 || !ledge(row[x - 1].terrain())),
                                !bend_right && !row.get(end).is_some_and(|c| ledge(c.terrain())),
                            ],
                        );
                    }
                }
                BridgeTile if nugget_bridge => m.gold_deck(left, end as f32, top),
                BridgeTile => m.bridge_deck(row, x, end, top),
                BridgeEw => {
                    for col in x..end {
                        m.bridge_ew(rows, col, z);
                    }
                }
                Fence if end == x + 1 && bridge_side(row, x) => {
                    if nugget_bridge {
                        let last = rows.get(z + 1).is_some_and(|next| !bridge_side(next, x));
                        m.gold_rail(left + 0.5, z, last);
                    } else {
                        m.bridge_rail(rows, x, z);
                    }
                }
                Fence => {
                    let fence = |m: &mut Mesh, from: [f32; 2], to: [f32; 2]| {
                        if row[x].texture() == Some("hg_sa_walk") {
                            let [a, b] = from;
                            let [c, d] = to;
                            let u = (a - c).hypot(b - d) * 32.;
                            m.0.entry(btx::SAFFRON_FENCE.into()).or_default().push((
                                [[a, 0., b], [c, 0., d], [c, 1., d], [a, 1., b]],
                                [[0., 0.], [0., u], [16., u], [16., 0.]],
                            ));
                        } else {
                            m.fence(from, to);
                        }
                    };
                    let adjacent = |col: usize| {
                        let north = z > 0 && rows[z - 1][col].terrain() == Fence;
                        let south = rows.get(z + 1).is_some_and(|r| r[col].terrain() == Fence);
                        (north, south)
                    };
                    // The run is clipped to this block. Only inset a true endpoint,
                    // never a rail continuing into the neighbouring block.
                    let before = x.checked_sub(1).map(|i| row[i].terrain());
                    let after = row.get(end).map(Cell::terrain);
                    let (north, south) = adjacent(x);
                    let bank = end == x + 1
                        && north != south
                        && bridge_side(&rows[if north { z - 1 } else { z + 1 }], x);
                    let continues = |tile| tile == Some(Fence) || (bank && tile == Some(Water));
                    let west = continues(before);
                    let east = continues(after);
                    let horizontal = end - x > 1 || west || east;
                    if horizontal || (!north && !south) {
                        let inset = |col, connected: bool| {
                            if connected || adjacent(col) == (false, false) {
                                0.
                            } else {
                                0.5
                            }
                        };
                        fence(&mut m,
                            [left + inset(x, west), top + 0.5],
                            [left + w - inset(end - 1, east), top + 0.5],
                        );
                    }
                    for col in x..end {
                        let (north, south) = adjacent(col);
                        if north || south {
                            let mid = col as f32 + 0.5;
                            let from = if horizontal && !north { top + 0.5 } else { top };
                            let to = if horizontal && !south {
                                top + 0.5
                            } else {
                                top + 1.
                            };
                            fence(&mut m, [mid, from], [mid, to]);
                        }
                    }
                }
                Flowers => m.floor("hana01.1", left, top, 0.125, w, 1.),
                CaveSwitch => {
                    // The transparent corners reveal the cave floor underneath.
                    for col in x..end {
                        m.floor(CAVE_SWITCH, col as f32, top, 0.03125, 1., 1.);
                    }
                }
                CavePit => {
                    for col in x..end {
                        m.cave_pit(col as f32, top, ice_cave);
                    }
                }
                LadderUp | LadderDown | CaveLadderDown | CaveLadderUp => {
                    for col in x..end {
                        let x = col as f32;
                        let base = if matches!(tile, CaveLadderUp | CaveLadderDown) {
                            m.plateau(rows, col as i32, z as i32, atlas);
                            1.
                        } else {
                            0.
                        };
                        let down = matches!(tile, LadderDown | CaveLadderDown);
                        if down {
                            m.floor(BACKDROP, x, top, base + 0.03125, 1., 1.);
                        }
                        let h = base + if down { 0.625 } else { 1.875 };
                        let z = top + 0.625;
                        m.quad(
                            LADDER,
                            [
                                [x, base + 0.0625, z],
                                [x + 1., base + 0.0625, z],
                                [x + 1., h, z - 0.25],
                                [x, h, z - 0.25],
                            ],
                            32.,
                            if down { 24. } else { 64. },
                        );
                    }
                }
                CaveWall | CaveRim | Cliff | UpperCliff | CliffEntrance => {
                    for col in x..end {
                        m.cliff(rows, col as i32, z as i32);
                        if tile == CliffEntrance {
                            m.cliff_entrance(col as f32, top);
                        }
                    }
                }
                LeagueWall | LeagueArch => {
                    for col in x..end {
                        m.league_wall(rows, col, z);
                    }
                }
                StonePost => {
                    for col in x..end {
                        m.stone_post(col as f32, top);
                    }
                }
                CaveRock => {
                    for col in x..end {
                        if ice_cave {
                            m.crystals(col, z, heading(col, z));
                        } else {
                            m.rubble([col, z], heading(col, z));
                        }
                    }
                }
                Plateau | PlateauEdge | CavePlateau => {
                    for col in x..end {
                        m.plateau(rows, col as i32, z as i32, atlas);
                    }
                }
                StairsNorth => m.stairs_north(left, top, w),
                Cave => m.cave(left, top),
                Hedge => {
                    for col in x..end {
                        m.hedge(rows, col, z);
                    }
                }
                Shrub => {
                    for col in x..end {
                        m.tree(col as f32, top, 1.);
                    }
                }
                Tree | ForestTree => {
                    for col in x..end {
                        let kind = trees.unwrap_or(TreeKind::Green);
                        m.plant(col as f32, top, if tile == ForestTree { 3. } else { 2. }, kind);
                    }
                }
                _ => {}
            }
            x = end;
        }
    }
    if ice_cave {
        m.freeze_cave();
    }
    // Resolve neighbours across the seam before converting to block coordinates.
    for (points, _) in m.0.values_mut().flatten() {
        for p in points {
            p[0] -= first as f32;
            p[2] -= (start + north_rows) as f32;
        }
    }
    m
}
