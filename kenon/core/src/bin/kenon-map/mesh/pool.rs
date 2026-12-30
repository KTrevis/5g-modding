use super::*;

impl Mesh {
    pub(super) fn pool_quad(&mut self, points: [Point; 4], [u, v, w, h]: [f32; 4]) {
        self.0
            .entry(btx::POOL.into())
            .or_default()
            .push((points, [[u, v + h], [u + w, v + h], [u + w, v], [u, v]]));
    }

    // Keep the walkable surface and actors at the field's native height.
    // Recess the water and close only the exposed sides of each platform.
    pub(super) fn pool_tile(&mut self, rows: &[Row], room: &Room, a: usize, b: usize) {
        let [left, top, w, h] = room.bounds;
        let (x, z) = (a as f32, b as f32);
        if rows[b][a].terrain() != Water {
            let surround = a == left || a + 1 == left + w || b < top + 2 || b + 1 == top + h;
            let u = if surround { 48. } else { 32. };
            self.pool_quad(
                [
                    [x, 0., z + 1.],
                    [x + 1., 0., z + 1.],
                    [x + 1., 0., z],
                    [x, 0., z],
                ],
                [u, 0., 16., 16.],
            );
            return;
        }
        // The native area animation scrolls sea_mizu1 by material name.
        // Keep the coping, ladders and shadows on the static pool sheet.
        let y = WATER_LEVEL;
        self.ground_strip("sea_mizu1", x, x + 1., z, y, 0.);
        for (dx, dz) in [(0, -1), (1, 0), (0, 1), (-1, 0)] {
            let Some(tile) = rows
                .get(b.wrapping_add_signed(dz))
                .and_then(|row| row.get(a.wrapping_add_signed(dx)))
            else {
                continue;
            };
            if tile.terrain() == Water {
                continue;
            }
            let (dx, dz) = (dx as f32, dz as f32);
            let edge = |t: f32, y: f32, inset: f32| {
                [
                    x + 0.5 + dx * (0.5 - inset) - dz * t,
                    y,
                    z + 0.5 + dz * (0.5 - inset) + dx * t,
                ]
            };
            self.pool_quad(
                [
                    edge(-0.5, y, 0.),
                    edge(0.5, y, 0.),
                    edge(0.5, 0., 0.),
                    edge(-0.5, 0., 0.),
                ],
                [32., 16., 16., 8.],
            );
            // Narrow shadow on the water just below the rim.
            self.pool_quad(
                [
                    edge(-0.5, y + 0.015625, 0.125),
                    edge(0.5, y + 0.015625, 0.125),
                    edge(0.5, y + 0.015625, 0.),
                    edge(-0.5, y + 0.015625, 0.),
                ],
                [32., 20., 16., 2.],
            );
        }
    }

    pub(super) fn pool_ladder(&mut self, x: f32, z: f32, direction: f32) {
        // Tubular rails curve over the coping and descend into the water.
        for u in [x + 0.16, x + 0.84] {
            let profile = [
                (-0.27, 0.),
                (-0.27, 0.42),
                (-0.2, 0.53),
                (-0.08, 0.59),
                (0.08, 0.59),
                (0.2, 0.53),
                (0.27, 0.42),
                (0.27, WATER_LEVEL),
            ];
            for pair in profile.windows(2) {
                let [a, b] = [pair[0], pair[1]];
                let point = |(d, y): (f32, f32), s: f32| [u + s, y, z + d * direction];
                let mut face = [
                    point(a, -0.0625),
                    point(a, 0.0625),
                    point(b, 0.0625),
                    point(b, -0.0625),
                ];
                self.pool_quad(face, [32., 24., 8., 8.]);
                face.reverse();
                self.pool_quad(face, [32., 24., 8., 8.]);
            }
        }
        for y in [0.125, -0.125] {
            let z = z + direction * 0.27;
            self.pool_quad(
                [
                    [x + 0.16, y, z],
                    [x + 0.84, y, z],
                    [x + 0.84, y + 0.09, z],
                    [x + 0.16, y + 0.09, z],
                ],
                [34., 25., 3., 5.],
            );
        }
    }
}
