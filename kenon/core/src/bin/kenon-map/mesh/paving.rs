use super::*;

impl Mesh {
    // Cut only the tiles crossed by a kerb. Interpolate squared distance
    // on each edge so both neighbours emit the same vertex. Keep the
    // original tile UVs, including across splits and chunk boundaries.
    pub(super) fn road_tile(&mut self, road: &RingRoad, x: f32, z: f32, atlas: &Atlas) -> bool {
        let [cx, cz] = road.center.map(|a| a as f32);
        if (x + 0.5 - cx).abs().min((z + 0.5 - cz).abs()) < road.crossing_half_width as f32 {
            return false;
        }
        let corners = [[0., 1.], [1., 1.], [1., 0.], [0., 0.]].map(|[u, v]| {
            let (dx, dz) = (x + u - cx, z + v - cz);
            [u, v, dx * dx + dz * dz]
        });
        let cuts = road.radii.map(|r| (r as f32).powi(2));
        if !cuts
            .iter()
            .any(|&r| corners.iter().any(|p| p[2] < r) && corners.iter().any(|p| p[2] > r))
        {
            return false;
        }
        let mut outer = corners.to_vec();
        for (id, cut) in road
            .materials
            .iter()
            .zip(cuts.into_iter().chain([f32::INFINITY]))
        {
            let mut inside = Vec::new();
            let mut outside = Vec::new();
            for (&a, &b) in outer.iter().zip(outer.iter().cycle().skip(1)) {
                if a[2] <= cut {
                    inside.push(a);
                }
                if a[2] >= cut {
                    outside.push(a);
                }
                if (a[2] - cut) * (b[2] - cut) < 0. {
                    let t = (cut - a[2]) / (b[2] - a[2]);
                    let p = [a[0] + t * (b[0] - a[0]), a[1] + t * (b[1] - a[1]), cut];
                    inside.push(p);
                    outside.push(p);
                }
            }
            // GX takes quads. Fan a pentagon into a quad and one triangle.
            let info = &atlas[id];
            for i in (2..inside.len()).step_by(2) {
                let poly = [
                    inside[0],
                    inside[i - 1],
                    inside[i],
                    inside[(i + 1).min(inside.len() - 1)],
                ];
                let pos = poly.map(|[u, v, _]| [x + u, 0., z + v]);
                let uv = poly.map(|[u, v, _]| [u * info.width as f32, v * info.height as f32]);
                self.0.entry(id.clone()).or_default().push((pos, uv));
            }
            outer = outside;
            if outer.len() < 3 {
                break;
            }
        }
        true
    }

    pub(super) fn ground_strip(&mut self, texture: &str, x: f32, right: f32, z: f32, y: f32, first: f32) {
        let pos = [[x, y, z + 1.], [right, y, z + 1.], [right, y, z], [x, y, z]];
        // Keep both ends of a quad in the same UV period.
        // GX texture coordinates are signed 12.4 fixed point.
        let origin = (z / 32.).floor() * 32.;
        let uv = pos.map(|[x, _, z]| [(x - first) * 16., (z - origin) * 16.]);
        self.0.entry(texture.into()).or_default().push((pos, uv));
    }

    pub(super) fn verge(&mut self, rows: &[Row], col: i32, row: usize, road: &str) {
        let cell = &rows[row][col as usize];
        let is_road = |x: i32| {
            rows[row].get(x as usize).is_some_and(|c| {
                c.texture() == Some(road) || road == "michi01b" && c.terrain() == PathTile
            })
        };
        let west = is_road(col - 1);
        for (from, inner) in [(0., west), (0.5, !west)] {
            let id = if inner { road } else { cell.texture().unwrap_or("grass01ax") };
            let uv = [[from, 1.], [from + 0.5, 1.], [from + 0.5, 0.], [from, 0.]];
            let town = btx::town_sheet(id).is_some();
            self.0.entry(id.into()).or_default().push((
                uv.map(|[u, v]| [col as f32 + u, 0., row as f32 + v]),
                uv.map(|[u, v]| {
                    if town {
                        [((col & 1) as f32 + u) * 16., ((row & 1) as f32 + v) * 16.]
                    } else {
                        [u * 16., v * 16.]
                    }
                }),
            ));
        }
    }

    // Map a quarter of each surrounding four-centre patch onto this tile.
    fn cave_sand(&mut self, rows: &[Row], x: usize, z: usize) {
        for dz in 0..=1 {
            for dx in 0..=1 {
                let mut mask = 0;
                let mut walls = 0;
                for bit in 0..4 {
                    let col = (x + dx + bit % 2).saturating_sub(1).min(rows[0].len() - 1);
                    let row = (z + dz + bit / 2).saturating_sub(1).min(rows.len() - 1);
                    let cell = &rows[row][col];
                    if cell.texture() == Some(btx::CAVE_SAND) {
                        mask |= 1 << bit;
                    } else if matches!(cell.terrain(), CaveWall | CaveRim) {
                        walls |= 1 << bit;
                    }
                }
                // Extend the nearest ground across a wall, without seeding new sand.
                for bit in 0..4 {
                    if walls & (1 << bit) != 0 {
                        if let Some(other) = [bit ^ 1, bit ^ 2, bit ^ 3]
                            .into_iter()
                            .find(|i| walls & (1 << i) == 0)
                        {
                            mask |= ((mask >> other) & 1) << bit;
                        }
                    }
                }
                let left = x as f32 + dx as f32 * 0.5;
                let top = z as f32 + dz as f32 * 0.5;
                let u = (mask % 4 * 16 + (1 - dx) * 8) as f32;
                let v = (mask / 4 * 16 + (1 - dz) * 8) as f32;
                let corners = [(0., 1.), (1., 1.), (1., 0.), (0., 0.)];
                self.0.entry(btx::CAVE_SAND.into()).or_default().push((
                    corners.map(|(a, b)| [left + a * 0.5, 0., top + b * 0.5]),
                    corners.map(|(a, b)| [u + a * 8., v + b * 8.]),
                ));
            }
        }
    }

    // A convex corner is a quarter disk centred on the inner vertex.
    // Keep the original texture coordinates instead of squeezing the image.
    fn rounded_corner(
        &mut self,
        rows: &[Row],
        x: usize,
        z: usize,
        id: &str,
        info: &textures::Surface,
    ) -> bool {
        let same = |dx: isize, dz: isize| {
            rows.get(z.wrapping_add_signed(dz))
                .and_then(|row| row.get(x.wrapping_add_signed(dx)))
                .and_then(Cell::texture)
                == Some(id)
        };
        let axis = |a, b| match (a, b) {
            (true, false) => Some(0.),
            (false, true) => Some(1.),
            _ => None,
        };
        let (Some(cx), Some(cz)) = (axis(same(-1, 0), same(1, 0)), axis(same(0, -1), same(0, 1)))
        else {
            return false;
        };
        let (x, z) = (x as f32, z as f32);
        self.floor("grass01ax", x, z, 0., 1., 1.);
        let quads = self.0.entry(id.into()).or_default();
        let edge = |v: f32| (1. - (v - cz) * (v - cz)).sqrt();
        let span = |v| {
            if cx == 0. {
                [0., edge(v)]
            } else {
                [1. - edge(v), 1.]
            }
        };
        for i in 0..4 {
            let v = i as f32 / 4.;
            let [l, r] = span(v);
            let [a, b] = span(v + 0.25);
            let points = [[a, v + 0.25], [b, v + 0.25], [r, v], [l, v]];
            quads.push((
                points.map(|[u, v]| [x + u, 1. / 32., z + v]),
                points.map(|[u, v]| [u * info.width as f32, v * info.height as f32]),
            ));
        }
        true
    }

    // Clip the paving to its original UVs. The first rows of the seasonal
    // dirt path contain grass and shadow, before the sand starts.
    pub(super) fn pavement(
        &mut self,
        x: i32,
        z: i32,
        id: &str,
        info: &textures::Surface,
        path: impl Fn(i32, i32) -> bool,
    ) {
        let kerb = if btx::town_sheet(id).is_some() {
            (id, 32., 48., 5. / 16.)
        } else {
            TURF_KERB
        };
        self.kerbed(x, z, id, info, kerb, path);
    }

    fn kerbed(
        &mut self,
        x: i32,
        z: i32,
        id: &str,
        info: &textures::Surface,
        (edge, v0, v1, depth): (&str, f32, f32, f32),
        path: impl Fn(i32, i32) -> bool,
    ) {
        // HGSS curbs share a sheet with their pavement. Sample the fill
        // in world coordinates, so the two-tile pattern survives block seams.
        let town = btx::town_sheet(id).is_some();
        let inset = |dx, dz| if path(x + dx, z + dz) { 0. } else { depth };
        let (l, r) = (inset(-1, 0), 1. - inset(1, 0));
        let (t, b) = (inset(0, -1), 1. - inset(0, 1));
        let outer = [[0., 1.], [1., 1.], [1., 0.], [0., 0.]];
        let inner = [[l, b], [r, b], [r, t], [l, t]];
        let world = |[u, v]: [f32; 2]| [x as f32 + u, 0., z as f32 + v];
        // A diagonal patch of grass needs a return even when both sides
        // are paved. Cut its square out of the slab before folding the edge.
        let corner = |dx, dz| inset(dx, 0) == 0. && inset(0, dz) == 0. && !path(x + dx, z + dz);
        let (nw, ne) = (corner(-1, -1), corner(1, -1));
        let (sw, se) = (corner(-1, 1), corner(1, 1));
        let top = if nw || ne { depth } else { t };
        let bottom = if sw || se { 1. - depth } else { b };
        let slabs = self.0.entry(id.into()).or_default();
        for (start, end, left, right) in [
            (t, top, nw, ne),
            (top, bottom, false, false),
            (bottom, b, sw, se),
        ] {
            if start == end {
                continue;
            }
            let a = if left { depth } else { l };
            let c = if right { 1. - depth } else { r };
            let rect = [[a, end], [c, end], [c, start], [a, start]];
            slabs.push((
                rect.map(world),
                rect.map(|[u, v]| {
                    if town {
                        [((x & 1) as f32 + u) * 16., ((z & 1) as f32 + v) * 16.]
                    } else {
                        [u * info.width as f32, v * info.height as f32]
                    }
                }),
            ));
        }
        for (i, turn) in [sw, se, ne, nw].into_iter().enumerate() {
            if turn {
                let [u, v] = outer[i];
                let mut square = outer.map(|[a, b]| [u + (a - u) * depth, v + (b - v) * depth]);
                square.rotate_left(i);
                let uv = [[0., v0], [0., v1], [5., v1], [0., v1]];
                self.0
                    .entry(edge.into())
                    .or_default()
                    .push((square.map(world), uv));
            }
        }
        // Adjacent strips share their diagonal at each exposed corner.
        for (i, exposed) in [b < 1., r < 1., t > 0., l > 0.].into_iter().enumerate() {
            if exposed {
                let j = (i + 1) % 4;
                let strip = [outer[i], outer[j], inner[j], inner[i]];
                self.0
                    .entry(edge.into())
                    .or_default()
                    .push((strip.map(world), [[0., v0], [32., v0], [32., v1], [0., v1]]));
            }
        }
    }

    // Partition a row into disjoint grass, water, sand and border surfaces. Use
    // world-aligned UVs so splitting a run never restarts the texture.
    pub(super) fn ground_row(
        &mut self,
        rows: &[Row],
        row: usize,
        first: usize,
        atlas: &Atlas,
        road: Option<&RingRoad>,
    ) {
        let path = |x: i32, z: i32| {
            rows.get(z as usize)
                .and_then(|r| r.get(x as usize))
                .is_some_and(|t| matches!(t.terrain(), PathTile | PathLedge) || t.verge() == Some("michi01b"))
        };
        let open = open_air(rows);
        let sand = |col: i32| {
            if open {
                return false;
            }
            let cell = &rows[row][col as usize];
            cell.texture() == Some(btx::CAVE_SAND)
                // The rounded corner of a wall reveals the ground under it.
                || ((cell == &Cell::Auto(CaveFloor)
                    || cell.texture() == Some(CAVE_FLOOR)
                    || cell.texture() == Some("km218_024")
                    || matches!(cell, Cell::Auto(CaveWall | CaveRim)))
                    && (-1..=1).any(|dz| {
                        (-1..=1).any(|dx| {
                            rows.get((row as i32 + dz) as usize)
                                .and_then(|r| r.get((col + dx) as usize))
                                .and_then(Cell::texture)
                                == Some(btx::CAVE_SAND)
                        })
                    }))
        };
        let surface = |col: i32| {
            let cell = &rows[row][col as usize];
            if cell.verge().is_some() || ground_id(rows, col, row as i32, open).is_some() || sand(col) {
                None
            } else if (!open && cell.terrain() == CaveRock) || matches!(
                cell.terrain(),
                CaveWall
                    | CaveRim
                    | CaveFloor
                    | CavePlateau
                    | CaveLadderDown
                    | CaveLadderUp
                    | CaveSwitch
                    | CavePit
                    | LadderUp
                    | LadderDown
            ) {
                Some(CAVE_FLOOR)
            } else if matches!(cell.terrain(), Water | SeaRock | BowNorth | BowSouth) {
                Some("sea_mizu1")
            } else if !path(col, row as i32) {
                Some("grass01ax")
            } else if (-1..=1).all(|dx| (-1..=1).all(|dz| path(col + dx, row as i32 + dz))) {
                Some("michi01b")
            } else {
                None
            }
        };
        let first = first as i32;
        let mut col = first;
        while col < first + 32 {
            let cell = &rows[row][col as usize];
            if let Some(road) = cell.verge() {
                self.verge(rows, col, row, road);
                col += 1;
            } else if sand(col) {
                self.cave_sand(rows, col as usize, row);
                col += 1;
            } else if let Some(id) = ground_id(rows, col, row as i32, open)
                .filter(|&id| open && matches!(id, btx::CAVE_SAND | "michi01b"))
            {
                // Sand and dirt fade into the seasonal grass. They stay flush
                // against cliffs, water, stairs and other paving. The last
                // patch of the cave sheet holds pure sand.
                let origin = if id == btx::CAVE_SAND { 48. } else { 0. };
                if (-1..=1).all(|dx| {
                    (-1..=1).all(|dz| !turf(rows, col + dx, row as i32 + dz, open))
                }) {
                    let (x, z, far) = (col as f32, row as f32, origin + 16.);
                    self.0.entry(id.into()).or_default().push((
                        [[x, 0., z + 1.], [x + 1., 0., z + 1.], [x + 1., 0., z], [x, 0., z]],
                        [[origin, far], [far, far], [far, origin], [origin, origin]],
                    ));
                    col += 1;
                    continue;
                }
                self.path_border(col, row as i32, ["michi01a", id], origin, |dx, dz| {
                    !turf(rows, col + dx, row as i32 + dz, open)
                });
                col += 1;
            } else if cell.texture() == Some("michi03b") && cell.terrain() == Grass {
                // Use the seasonal grass-to-lawn strip, including across block edges.
                self.path_border(col, row as i32, ["michi03a", "michi03b"], 0., |dx, dz| {
                    rows.get((row as i32 + dz) as usize)
                        .and_then(|r| r.get((col + dx) as usize))
                        .is_some_and(|c| c.texture() == Some("michi03b") && c.terrain() == Grass)
                });
                col += 1;
            } else if let Some(id) = ground_id(rows, col, row as i32, open) {
                let info = &atlas[id];
                // Outdoor quays and slabs get the same grass kerb as town paving.
                if open && matches!(id, "km219_041" | "km010_068" | "km220_029" | "km222_029") {
                    self.pavement(col, row as i32, id, info, |x, z| !turf(rows, x, z, open));
                    col += 1;
                    continue;
                }
                if btx::town_sheet(id).is_some() {
                    if matches!(id, "hg_cy_gate" | "hg_grass" | "hg_ve_sand" | "hg_sa_walk" | "hg_sa_tile" | "hg_sa_cover") {
                        // These sheets have no curb of their own. Tufts of the
                        // meadow outside, or of the town lawn, cover the joint.
                        let joint = |col: i32| {
                            let near = |test: &dyn Fn(i32, i32) -> bool| {
                                (-1..=1).any(|dz| {
                                    (-1..=1).any(|dx| test(col + dx, row as i32 + dz))
                                })
                            };
                            if near(&|x, z| turf(rows, x, z, open)) {
                                Some(TURF_KERB)
                            } else if matches!(id, "hg_ve_sand" | "hg_sa_walk")
                                && near(&|x, z| ground_id(rows, x, z, open) == Some("hg_grass"))
                            {
                                Some(LAWN_KERB)
                            } else {
                                None
                            }
                        };
                        if let Some(kerb) = joint(col) {
                            self.kerbed(col, row as i32, id, info, kerb, |x, z| {
                                if kerb == TURF_KERB {
                                    !turf(rows, x, z, open)
                                } else {
                                    ground_id(rows, x, z, open) != Some("hg_grass")
                                }
                            });
                            col += 1;
                            continue;
                        }
                        let mut end = col + 1;
                        while end < first + 32
                            && ground_id(rows, end, row as i32, open) == Some(id)
                            && rows[row][end as usize].verge().is_none()
                            && joint(end).is_none()
                        {
                            end += 1;
                        }
                        self.ground_strip(id, col as f32, end as f32, row as f32, 0., first as f32);
                        col = end;
                    } else {
                        self.pavement(col, row as i32, id, info, |x, z| {
                            let Some(neighbor) = rows.get(z as usize).and_then(|r| r.get(x as usize)) else {
                                return true;
                            };
                            let other = neighbor.verge().or(neighbor.texture()).unwrap_or("");
                            other == id || match id {
                                "hg_ve_ns" | "hg_ve_ew" => matches!(other, "hg_ve_ns" | "hg_ve_ew"),
                                "hg_sa_path" => other == "hg_sa_cover",
                                "hg_lavender" | "hg_lavbrick" => other != "hg_grass",
                                "hg_ce_path" | "hg_ce_walk" | "hg_pave" => {
                                    other != "hg_grass" && !turf(rows, x, z, open)
                                }
                                _ => false,
                            }
                        });
                        col += 1;
                    }
                    continue;
                }
                if matches!(cell, Cell::Pavement { .. }) && !info.transparent {
                    self.pavement(col, row as i32, id, info, path);
                    col += 1;
                    continue;
                }
                if matches!(cell, Cell::Rounded { .. })
                    && self.rounded_corner(rows, col as usize, row, id, info)
                {
                    col += 1;
                    continue;
                }
                let (x, z) = (col as f32, row as f32);
                if road.is_some_and(|r| {
                    r.materials.iter().any(|m| m == id) && self.road_tile(r, x, z, atlas)
                }) {
                    col += 1;
                    continue;
                }
                let mut y = if matches!(cell.terrain(), Water | SeaRock | BowNorth | BowSouth) {
                    WATER_LEVEL
                } else {
                    0.
                };
                // Transparent texels reveal the underlying ground, never the void.
                if info.transparent {
                    match cell.terrain() {
                        Water => self.ground_strip("sea_mizu1", x, x + 1., z, y, first as f32),
                        CaveFloor => self.floor(CAVE_FLOOR, x, z, y, 1., 1.),
                        // Keep the meadow in phase, or the tile shows as a pale square.
                        _ => self.ground_strip("grass01ax", x, x + 1., z, y, first as f32),
                    }
                    y += 1. / 32.;
                }
                self.surface_tile(id, info, [x, y, z], 1., 1.);
                col += 1;
            } else if let Some(texture) = surface(col) {
                let mut end = col + 1;
                while end < first + 32 && surface(end) == Some(texture) {
                    end += 1;
                }
                let (x, right, z) = (col as f32, end as f32, row as f32);
                let y = if texture == "sea_mizu1" {
                    WATER_LEVEL
                } else {
                    0.
                };
                self.ground_strip(texture, x, right, z, y, first as f32);
                col = end;
            } else {
                self.path_border(col, row as i32, ["michi01a", "michi01b"], 0., |dx, dz| {
                    path(col + dx, row as i32 + dz)
                });
                col += 1;
            }
        }
    }

    // Each quarter has two incident edges and one diagonal neighbour.
    // Split along corner -> centre so both triangles share the same UV seam.
    pub(super) fn path_border(
        &mut self,
        col: i32,
        row: i32,
        [edge, fill]: [&str; 2],
        origin: f32,
        path: impl Fn(i32, i32) -> bool,
    ) {
        let (x, z) = (col as f32, row as f32);
        for (dx, dz) in [(-1, -1), (1, -1), (1, 1), (-1, 1)] {
            let (u, v) = (dx as f32 * 0.5, dz as f32 * 0.5);
            let points = [(u, v), (u, 0.), (0., 0.), (0., v)];
            let mut pos = points.map(|(a, b)| [x + 0.5 + a, 0., z + 0.5 + b]);
            // The edge strip repeats along U (32 texels). V goes from grass
            // to the fill across half a tile. Fold the strip at 90° turns.
            let (texture, mut uv) = match (path(dx, 0), path(0, dz)) {
                (false, false) => (edge, [[0., 0.], [16., 0.], [16., 16.], [16., 0.]]),
                (true, false) => (
                    edge,
                    points.map(|(a, b)| [16. + a * 32., 16. - b.abs() * 32.]),
                ),
                (false, true) => (
                    edge,
                    points.map(|(a, b)| [16. + b * 32., 16. - a.abs() * 32.]),
                ),
                (true, true) if !path(dx, dz) => {
                    (edge, [[0., 0.], [0., 16.], [16., 16.], [0., 16.]])
                }
                (true, true) => (fill, points.map(|(a, b)| [origin + 8. + a * 16., origin + 8. + b * 16.])),
            };
            if dx != dz {
                pos.swap(1, 3);
                uv.swap(1, 3);
            }
            self.0.entry(texture.into()).or_default().push((pos, uv));
        }
    }
}
