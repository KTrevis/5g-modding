//! Volcanic chamber. Geometry uses the same tile coordinates as the walking grid.
use super::*;
const ROCK: &str = "km_basalt";
const BONE: &str = "km_fossil";
const DEPTH: f32 = -0.5;

impl Mesh {
    fn tomb_face(&mut self, material: &str, points: [Point; 4], [x, y, w, h]: [f32; 4]) {
        self.0
            .entry(material.into())
            .or_default()
            .push((points, [[x, y + h], [x + w, y + h], [x + w, y], [x, y]]));
    }

    pub(super) fn tomb_tile(&mut self, rows: &[Row], a: usize, b: usize, z: f32, h: f32) {
        let x = a as f32;
        let lava = |x: usize, y: usize| {
            rows.get(y)
                .and_then(|r| r.get(x))
                .is_some_and(|c| c.texture() == Some(ROCK) && c.terrain() == Blocked)
        };
        if lava(a, b) {
            self.floor_patch(
                "km_magma",
                [x, z, 1., h],
                DEPTH,
                [
                    8. * (a % 8) as f32,
                    8. * ((b % 8) as f32 + 1. - h),
                    8.,
                    8. * h,
                ],
            );
            if h < 1. {
                self.tomb_face(
                    ROCK,
                    [
                        [x, DEPTH, z],
                        [x + 1., DEPTH, z],
                        [x + 1., 0., z],
                        [x, 0., z],
                    ],
                    [0., 32., 16., 16.],
                );
            } else if (a * 17 + b * 23 + a * b * 5) % 7 == 1 {
                let rock = |y, w: f32| {
                    [
                        [x + 0.5 - w, y, z + 0.5 + w],
                        [x + 0.5 + w, y, z + 0.5 + w],
                        [x + 0.5 + w, y, z + 0.5 - w],
                        [x + 0.5 - w, y, z + 0.5 - w],
                    ]
                };
                let bottom = rock(DEPTH, 0.44);
                let top = rock(-0.15, 0.23);
                for i in 0..4 {
                    let j = (i + 1) % 4;
                    self.tomb_face(
                        ROCK,
                        [bottom[i], bottom[j], top[j], top[i]],
                        [0., 0., 16., 16.],
                    );
                }
                self.tomb_face(ROCK, top, [16., 0., 16., 16.]);
            }
            return;
        }
        self.floor_patch(
            ROCK,
            [x, z, 1., h],
            0.,
            [
                16. + 16. * (a % 3) as f32,
                16. * (b % 3) as f32,
                16.,
                16. * h,
            ],
        );
        let corners = [[x, z + h], [x + 1., z + h], [x + 1., z], [x, z]];
        for (i, (dx, dz)) in [(0, 1), (1, 0), (0, -1), (-1, 0)].into_iter().enumerate() {
            if (h < 1. && dz != 0) || !lava(a.wrapping_add_signed(dx), b.wrapping_add_signed(dz)) {
                continue;
            }
            let [u, v] = corners[i];
            let [s, t] = corners[(i + 1) % 4];
            self.tomb_face(
                ROCK,
                [[u, DEPTH, v], [s, DEPTH, t], [s, 0., t], [u, 0., v]],
                [0., 32., 16., 16.],
            );
        }
    }

    // A chain of four-sided rings. The south face is bright and the
    // flanks are ochre. The camera never sees the back or the underside.
    fn fossil(&mut self, sections: &[[f32; 5]], light: bool) {
        let ring = |[x, y, z, w, d]: [f32; 5]| {
            [
                [x - w, y, z + d],
                [x + w, y, z + d],
                [x + w, y, z - d],
                [x - w, y, z - d],
            ]
        };
        for pair in sections.windows(2) {
            let a = ring(pair[0]);
            let b = ring(pair[1]);
            for i in [0, 1, 3] {
                let j = (i + 1) % 4;
                let u = if i == 0 {
                    if light {
                        32.
                    } else {
                        0.
                    }
                } else {
                    16.
                };
                self.tomb_face(BONE, [a[i], a[j], b[j], b[i]], [u, 48., 16., 16.]);
            }
        }
        self.tomb_face(BONE, ring(*sections.last().unwrap()), [32., 48., 16., 16.]);
    }

    fn rib(&mut self, x: f32, z: f32, s: f32, scale: f32) {
        let curve = [
            [0., DEPTH, 0., 0.46, 0.46],
            [-0.40, 0.66, 0.12, 0.43, 0.36],
            [-0.48, 1.94, 0.08, 0.36, 0.31],
            [-0.05, 3.10, -0.1, 0.29, 0.27],
            [0.78, 3.90, -0.34, 0.18, 0.18],
            [1.73, 4.36, -0.46, 0.02, 0.02],
        ]
        .map(|[dx, y, dz, w, d]| {
            [
                x + s * dx * scale,
                if y < 0. { DEPTH } else { y * scale },
                z + dz,
                w * scale,
                d * scale,
            ]
        });
        self.fossil(&curve, false);
    }

    fn brazier(&mut self, x: f32, z: f32) {
        let mut tier = |lo: f32, hi: f32, r: f32, s: f32, front: usize, side: usize| {
            let ring = |y, w| {
                [
                    [x - w, y, z + w],
                    [x + w, y, z + w],
                    [x + w, y, z - w],
                    [x - w, y, z - w],
                ]
            };
            let a = ring(lo, r);
            let b = ring(hi, s);
            for i in [0, 1, 3] {
                let j = (i + 1) % 4;
                let c = if i == 0 { front } else { side };
                self.tomb_face(
                    BONE,
                    [a[i], a[j], b[j], b[i]],
                    [49. + 4. * (c % 4) as f32, 49. + 4. * (c / 4) as f32, 1., 1.],
                );
            }
        };
        tier(0., 0.74, 0.4, 0.25, 4, 1);
        tier(0.74, 1.06, 0.25, 0.50, 6, 4);
        tier(1.06, 1.19, 0.50, 0.50, 8, 6);
        tier(1.19, 1.44, 0.49, 0.23, 14, 12);
        // Three tongues of flame and a bright core facing the camera.
        for (dx, w, tip, y, c, offset) in [
            (-0.22, 0.22, -0.46, 1.81, 13, 0.),
            (0., 0.33, 0.12, 2.24, 13, 0.),
            (0.23, 0.2, 0.46, 1.99, 13, 0.),
            (0., 0.29, -0.09, 1.92, 14, 0.04),
            (0., 0.17, 0.06, 1.66, 15, 0.08),
        ] {
            let base = z + 0.47 + offset;
            let peak = base - (y - 1.23) * 0.43;
            self.tomb_face(
                BONE,
                [
                    [x + dx - w, 1.23, base],
                    [x + dx + w, 1.23, base],
                    [x + tip + 0.02, y, peak],
                    [x + tip - 0.02, y, peak],
                ],
                [49. + 4. * (c % 4) as f32, 61., 1., 1.],
            );
        }
    }

    fn skull(&mut self, x: f32, z: f32) {
        // Recessed mouth. A one-tile lane in front of it activates the exit.
        self.quad(
            BACKDROP,
            [
                [x - 2., 0., z - 0.54],
                [x + 2., 0., z - 0.54],
                [x + 2., 3., z - 0.54],
                [x - 2., 3., z - 0.54],
            ],
            16.,
            16.,
        );
        for s in [-1., 1.] {
            // Cheekbones and swept horns.
            self.fossil(
                &[
                    [x + s * 1.94, 0., z, 0.52, 0.55],
                    [x + s * 1.80, 1.14, z + 0.13, 0.4, 0.62],
                    [x + s * 2.15, 2.24, z + 0.19, 0.67, 0.65],
                    [x + s * 1.94, 3.25, z + 0.05, 0.45, 0.55],
                ],
                false,
            );
            self.fossil(
                &[
                    [x + s * 1.72, 2.64, z, 0.53, 0.52],
                    [x + s * 2.68, 3.34, z - 0.20, 0.40, 0.38],
                    [x + s * 3.26, 4.17, z - 0.36, 0.25, 0.24],
                    [x + s * 3.42, 5.08, z - 0.39, 0.02, 0.02],
                ],
                true,
            );
            for (dx, base, drop, w) in [
                (1.26, 2.06, 1.43, 0.28),
                (0.76, 1.95, 0.75, 0.19),
                (0.32, 1.86, 0.42, 0.14),
            ] {
                let a = x + s * dx;
                self.fossil(
                    &[
                        [a - s * 0.12, base - drop, z + 1.23, 0.018, 0.018],
                        [a, base - drop * 0.42, z + 1.40, w * 0.69, 0.13],
                        [a, base + 0.16, z + 1.28, w, 0.21],
                    ],
                    true,
                );
            }
        }
        // Fold the bone texture over a projecting muzzle, slanted eye
        // sockets and forehead. Shared end points keep the facets joined.
        let columns = [-1., -0.66, -0.31, 0., 0.31, 0.66, 1.];
        let face = |u: f32, v: usize| {
            let (w, h, d) = [
                (2.40, 2.22, 0.76),
                (2.31, 2.93, 0.67),
                (1.72, 3.88, 0.09),
                (1.41, 4.18, -0.49),
            ][v];
            let nose = (1. - u.abs()) * (1. - v as f32 / 3.);
            [x + u * w, h - 0.41 * nose, z + d + 0.96 * nose]
        };
        for u in columns.windows(2) {
            for (v, t) in [37., 21., 5., 0.].windows(2).enumerate() {
                self.tomb_face(
                    BONE,
                    [
                        face(u[0], v),
                        face(u[1], v),
                        face(u[1], v + 1),
                        face(u[0], v + 1),
                    ],
                    [(1. + u[0]) * 32., t[1], (u[1] - u[0]) * 32., t[0] - t[1]],
                );
            }
        }
    }

    pub(super) fn tomb_decor(&mut self, tomb: &Tomb, warps: &[events::Warp]) {
        for &[left, right, row] in &tomb.ribs {
            let scale = if right - left >= 8 { 1. } else { 0.72 };
            self.rib(left as f32 + 0.5, row as f32 + 0.5, 1., scale);
            self.rib(right as f32 + 0.5, row as f32 + 0.5, -1., scale);
        }
        for &[a, b] in &tomb.braziers {
            self.brazier(a as f32 + 0.5, b as f32 + 0.5);
        }
        for w in warps {
            let [a, b] = w.at.map(|v| v as f32);
            match w.kind {
                events::Kind::Door => self.skull(a + 0.5, b),
                events::Kind::Exit => {
                    self.floor_patch(ROCK, [a - 1., b, 3., 1.], 0.04, [0., 32., 16., 8.]);
                }
                _ => {}
            }
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn peter() -> Plan {
        serde_json::from_str(include_str!(
            "../../../../../../maps/plans/plateau-indigo-peter.json"
        ))
        .unwrap()
    }

    #[test]
    fn tomb_has_a_square_arena_and_a_straight_aisle() {
        let mut plan = peter();
        plan.expand_room().unwrap();
        let blocked = plan.validate().unwrap();
        let solid = |x: usize, z: usize| blocked[z * plan.width() + x];
        assert!((4..=15).all(|z| !solid(8, z)));
        for i in 4..=12 {
            assert!((5..=13).all(|z| !solid(i, z)));
            assert!(solid(3, i + 1) && solid(13, i + 1));
            if !(7..=9).contains(&i) {
                assert!(solid(i, 4) && solid(i, 14));
            }
        }
    }

    #[test]
    fn tomb_rejects_ribs_across_the_aisle() {
        let mut plan = peter();
        plan.room.as_mut().unwrap().tomb.as_mut().unwrap().ribs[0] = [4, 8, 7];
        assert!(plan.expand_room().is_err());
    }
}
