use super::*;

impl Mesh {
    // A water tile owns only its shores against land. The outside of
    // the block is open, so a canal can continue into the next block.
    pub(super) fn banks(&mut self, rows: &[Row], x: i32, z: i32, open: bool, river: bool) {
        let water = |dx: i32, dz: i32| {
            rows.get((z + dz) as usize)
                .and_then(|row| row.get((x + dx) as usize))
                .map(|tile| matches!(tile.terrain(), Water | SeaRock | BowNorth | BowSouth))
        };
        for (nx, nz) in [(0, -1), (1, 0), (0, 1), (-1, 0)] {
            if water(nx, nz) != Some(false) {
                continue;
            }
            // Traverse clockwise. Miter both ends, shortening at an
            // inside corner and extending around a projecting land tile.
            let (tx, tz) = (-nz, nx);
            // A beach slides under the foam. Its sheet darkens from sand to wet
            // ground across the third patch of the first row.
            let sandy = |dx, dz| {
                open && ground_id(rows, x + dx, z + dz, open) == Some(btx::CAVE_SAND)
            };
            let beach = sandy(nx, nz);
            // Two beaches meeting around the water share a rounded cove. A
            // one-tile inlet leaves less room for the arcs.
            let cove = |side: i32| {
                let (dx, dz) = (side * tx, side * tz);
                (beach && water(dx, dz) == Some(false) && sandy(dx, dz)).then(|| {
                    if water(-dx, -dz) == Some(false) || water(-nx, -nz) == Some(false) {
                        0.5
                    } else {
                        0.65
                    }
                })
            };
            let end = |side: i32, inset: f32, height: f32| {
                let (dx, dz) = (side * tx, side * tz);
                let length = match water(dx, dz) {
                    _ if cove(side).is_some() => 0.5 - cove(side).unwrap_or(inset),
                    // The rounded headland closes this end.
                    Some(true) if beach && water(dx + nx, dz + nz) == Some(true) => 0.5,
                    Some(false) => 0.5 - inset,
                    Some(true) if water(dx + nx, dz + nz) == Some(true) => 0.5 + inset,
                    _ => 0.5,
                };
                [
                    x as f32 + 0.5 + nx as f32 * (0.5 - inset) + dx as f32 * length,
                    height,
                    z as f32 + 0.5 + nz as f32 * (0.5 - inset) + dz as f32 * length,
                ]
            };
            // The straight edge and its rounded ends must use the same
            // cross-section. An extra flat lip on the straight edge opens
            // a triangular gap where it meets the sloping arc.
            // The narrow river lip is just under a tenth of a tile deep.
            // Two texels keep the waterline in scale even around the bends.
            let bottom = if river { 7. } else { 11. };
            let rock = [
                ("sea_gake01", (0., 0., 3.), (0.125, 0., 6.)),
                ("sea_gake01", (0.125, 0., 6.), (0.25, -0.3125, 16.)),
                ("sea_gake02", (0.25, -0.3125, 5.), (0.3125, WATER_LEVEL, bottom)),
            ];
            let profile = if beach { &BEACH_PROFILE[..] } else { &rock[..] };
            for &(material, (a, y, v), (b, h, w)) in profile {
                let [u, t] = if material == btx::CAVE_SAND { [48.5, 63.5] } else { [0., 16.] };
                self.0.entry(material.into()).or_default().push((
                    [end(-1, b, h), end(1, b, h), end(1, a, y), end(-1, a, y)],
                    [[u, w], [t, w], [t, v], [u, v]],
                ));
            }
            if beach {
                self.beach_turn([x, z], [nx, nz], [tx, tz], &water, cove(1));
            }
        }
    }

    // Close the clockwise end of a beach with quarter rings: around the corner
    // of a headland, or inside a cove whose sand fills the square corner.
    fn beach_turn(
        &mut self,
        [x, z]: [i32; 2],
        [nx, nz]: [i32; 2],
        [tx, tz]: [i32; 2],
        water: &impl Fn(i32, i32) -> Option<bool>,
        cove: Option<f32>,
    ) {
        const ARCS: usize = 4;
        let headland = water(tx, tz) == Some(true) && water(tx + nx, tz + nz) == Some(true);
        if cove.is_none() && !headland {
            return;
        }
        // The corner shared by the two beaches, on the edge of this tile.
        let corner = [
            x as f32 + 0.5 + (nx + tx) as f32 * 0.5,
            z as f32 + 0.5 + (nz + tz) as f32 * 0.5,
        ];
        let reach = cove.unwrap_or(0.);
        let center = [
            corner[0] - (nx + tx) as f32 * reach,
            corner[1] - (nz + tz) as f32 * reach,
        ];
        // A cove runs from this shore to the next one, a headland around the land.
        let (from, to) = if headland {
            ([-nx as f32, -nz as f32], [tx as f32, tz as f32])
        } else {
            ([nx as f32, nz as f32], [tx as f32, tz as f32])
        };
        let point = |step: usize, inset: f32, height: f32| {
            let (sin, cos) =
                (step as f32 / ARCS as f32 * std::f32::consts::FRAC_PI_2).sin_cos();
            let radius = if headland { inset } else { reach - inset };
            [
                center[0] + radius * (from[0] * cos + to[0] * sin),
                height,
                center[1] + radius * (from[1] * cos + to[1] * sin),
            ]
        };
        for (material, (a, y, v), (b, h, w)) in BEACH_PROFILE {
            let faces = self.0.entry(material.into()).or_default();
            let origin = if material == btx::CAVE_SAND { 49. } else { 0. };
            for step in 0..ARCS {
                let u = [step, step + 1].map(|i| origin + i as f32 * 3.5);
                faces.push((
                    [
                        point(step, b, h),
                        point(step + 1, b, h),
                        point(step + 1, a, y),
                        point(step, a, y),
                    ],
                    [[u[0], w], [u[1], w], [u[1], v], [u[0], v]],
                ));
            }
        }
        if cove.is_some() {
            let faces = self.0.entry(btx::CAVE_SAND.into()).or_default();
            for step in 0..ARCS {
                let points = [
                    point(step, 0., 0.),
                    point(step + 1, 0., 0.),
                    [corner[0], 0., corner[1]],
                    [corner[0], 0., corner[1]],
                ];
                // Pure sand, in the last patch of the sheet.
                let uv = points.map(|[px, _, pz]| {
                    [
                        48.5 + (px - x as f32) * 15.,
                        48.5 + (pz - z as f32) * 15.,
                    ]
                });
                faces.push((points, uv));
            }
        }
    }
}
