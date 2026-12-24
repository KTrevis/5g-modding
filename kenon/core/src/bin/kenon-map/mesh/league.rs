//! Each 64×64 League sheet contains a wall (16×32), plinth (16×16),
//! crest (48×48), three floor tiles and sixteen solid 4×4 colour swatches.
use super::*;

struct Monument<'a> {
    faces: &'a mut Vec<Face>,
    center: [f32; 2],
}

impl Monument<'_> {
    // Taper, offset and shade each tier independently. Omit the underside.
    fn tier(&mut self, bottom: [f32; 5], top: [f32; 5], shades: [u8; 3]) {
        let ring = |[dx, y, dz, w, d]: [f32; 5]| {
            let [x, z] = self.center;
            let (x, z) = (x + dx, z + dz);
            [
                [x - w, y, z + d],
                [x + w, y, z + d],
                [x + w, y, z - d],
                [x - w, y, z - d],
            ]
        };
        let (a, b) = (ring(bottom), ring(top));
        let mut face = |points, index: u8| {
            let u = 50. + 4. * (index % 4) as f32;
            let v = 50. + 4. * (index / 4) as f32;
            self.faces.push((points, [[u, v]; 4]));
        };
        for i in 0..4 {
            let j = (i + 1) % 4;
            face([a[i], a[j], b[j], b[i]], shades[usize::from(i != 0)]);
        }
        face(b, shades[2]);
    }

    fn band(&mut self, y: f32, height: f32, radius: f32, shades: [u8; 3]) {
        self.tier(
            [0., y, 0., radius, radius],
            [0., y + height, 0., radius, radius],
            shades,
        );
    }

    fn ice(&mut self) {
        for (x, z, h, lean, w) in [
            (0., -0.1, 2.7, 0., 0.27),
            (-0.25, 0.12, 1.65, -0.23, 0.16),
            (0.24, 0.2, 1.25, 0.2, 0.17),
        ] {
            let shoulder = [x + lean * 0.7, h * 0.74, z, w, w];
            self.tier([x * 0.6, 0.2, z, w, w], shoulder, [5, 8, 11]);
            self.tier(
                shoulder,
                [x + lean, h, z - 0.06, 0.015, 0.015],
                [11, 10, 15],
            );
            // Narrow white reflection on the front facet.
            self.tier(
                [x * 0.6 - w * 0.5, 0.25, z + w, 0.02, 0.01],
                [x + lean * 0.7 - w * 0.5, h * 0.74, z + w, 0.04, 0.01],
                [7, 6, 7],
            );
        }
    }

    // Gilded plinth, dark fluted shaft and a luminous faceted finial.
    fn beacon(&mut self, hall: bool) {
        let height = if hall { 1.65 } else { 2.05 };
        self.band(0.25, 0.13, 0.4, [14, 12, 15]);
        self.band(0.38, height - 0.38, 0.29, [3, 1, 5]);
        for x in [-0.2, 0., 0.2] {
            self.tier(
                [x, 0.46, 0.3, 0.025, 0.015],
                [x, height - 0.08, 0.3, 0.025, 0.015],
                [if hall { 10 } else { 6 }, 4, 7],
            );
        }
        self.band(height, 0.12, 0.37, [13, 12, 15]);
        self.band(height + 0.12, 0.09, 0.44, [14, 13, 15]);
        if hall {
            // A short gold lantern lights the aisle without hiding the next pillar.
            self.band(height + 0.21, 0.46, 0.28, [15, 14, 15]);
            self.band(height + 0.67, 0.08, 0.33, [13, 12, 14]);
            self.tier(
                [0., height + 0.75, 0., 0.3, 0.3],
                [0., height + 0.91, 0., 0.13, 0.13],
                [14, 13, 15],
            );
            return;
        }
        let waist = [0., height + 0.65, 0., 0.32, 0.32];
        self.tier([0., height + 0.21, 0., 0.12, 0.12], waist, [9, 8, 10]);
        self.tier(waist, [0., height + 1.04, 0., 0.03, 0.03], [11, 10, 15]);
    }

    fn dojo(&mut self) {
        self.band(0.25, 1.85, 0.29, [9, 8, 10]);
        for y in [0.35, 1.15, 1.98] {
            self.band(y, 0.14, 0.34, [1, 0, 2]);
            self.band(y + 0.05, 0.045, 0.35, [14, 12, 15]);
        }
        // Lacquered lantern with a hipped roof.
        self.band(2.12, 0.53, 0.31, [15, 11, 14]);
        for x in [-0.29, 0., 0.29] {
            self.tier(
                [x, 2.12, 0.32, 0.026, 0.035],
                [x, 2.66, 0.32, 0.026, 0.035],
                [2, 1, 3],
            );
        }
        self.tier(
            [0., 2.65, 0., 0.51, 0.51],
            [0., 2.97, 0., 0.13, 0.13],
            [2, 0, 14],
        );
        self.band(2.97, 0.12, 0.07, [14, 13, 15]);
    }

    fn crypt(&mut self) {
        self.tier(
            [0., 0.24, 0., 0.36, 0.36],
            [0., 1.16, 0., 0.24, 0.24],
            [3, 1, 4],
        );
        self.band(0.38, 0.1, 0.37, [5, 2, 6]);
        self.band(1.05, 0.1, 0.29, [13, 12, 14]);
        self.tier(
            [0., 1.16, 0., 0.23, 0.23],
            [0., 1.46, 0., 0.48, 0.48],
            [4, 2, 9],
        );
        self.band(1.46, 0.09, 0.49, [6, 4, 10]);
        for (x, h) in [(-0.23, 2.21), (0.22, 2.05), (0., 2.65)] {
            let w = if x == 0. { 0.22 } else { 0.13 };
            let mid = [x, 1.87, 0., w, w];
            self.tier([x * 0.5, 1.55, 0., 0.10, 0.1], mid, [10, 8, 11]);
            self.tier(mid, [x + 0.10, h, 0., 0.01, 0.01], [11, 9, 11]);
        }
    }

    fn dragon(&mut self) {
        self.band(0.25, 1.22, 0.32, [8, 1, 9]);
        for y in [0.35, 1.28] {
            self.band(y, 0.15, 0.4, [13, 12, 14]);
        }
        // Jade guardian: swept horns, flared cheeks and a projecting muzzle.
        self.tier(
            [0., 1.42, 0., 0.29, 0.29],
            [0., 2.12, 0., 0.47, 0.42],
            [4, 3, 5],
        );
        self.tier(
            [0., 1.56, 0.4, 0.30, 0.27],
            [0., 1.85, 0.4, 0.35, 0.29],
            [5, 4, 6],
        );
        self.tier(
            [0., 1.49, 0.4, 0.26, 0.25],
            [0., 1.56, 0.4, 0.3, 0.27],
            [9, 8, 9],
        );
        for s in [-1., 1.] {
            self.tier(
                [0.25 * s, 2.11, -0.1, 0.15, 0.15],
                [0.46 * s, 2.95, -0.32, 0.025, 0.025],
                [14, 13, 15],
            );
            self.tier(
                [0.37 * s, 1.61, 0., 0.1, 0.15],
                [0.68 * s, 2.28, -0.22, 0.02, 0.03],
                [6, 4, 7],
            );
            self.tier(
                [0.21 * s, 1.88, 0.43, 0.10, 0.04],
                [0.29 * s, 2.02, 0.43, 0.12, 0.04],
                [15, 11, 14],
            );
            self.tier(
                [0.23 * s, 1.37, 0.65, 0.01, 0.01],
                [0.23 * s, 1.66, 0.65, 0.06, 0.06],
                [15, 14, 15],
            );
        }
    }
}

impl Mesh {
    pub(super) fn floor_patch(
        &mut self,
        id: &str,
        [x, z, w, h]: [f32; 4],
        y: f32,
        [u, v, du, dv]: [f32; 4],
    ) -> &mut [[f32; 2]; 4] {
        let faces = self.0.entry(id.into()).or_default();
        faces.push((
            [[x, y, z + h], [x + w, y, z + h], [x + w, y, z], [x, y, z]],
            [[u, v + dv], [u + du, v + dv], [u + du, v], [u, v]],
        ));
        &mut faces.last_mut().unwrap().1
    }

    // Use the Hall of Fame sheet's enamel, brass and turquoise swatches.
    pub(super) fn binoculars(&mut self, x: f32, z: f32) {
        let mut stand = Monument {
            faces: self.0.entry(btx::OPTICS.into()).or_default(),
            center: [x, z],
        };
        stand.band(0., 0.09, 0.41, [1, 0, 3]);
        stand.tier(
            [0., 0.09, 0., 0.34, 0.34],
            [0., 0.24, 0., 0.19, 0.19],
            [8, 2, 4],
        );
        stand.band(0.24, 0.76, 0.11, [8, 1, 3]);
        stand.band(0.9, 0.1, 0.16, [14, 12, 15]);
        stand.tier(
            [0., 1., 0., 0.12, 0.12],
            [0., 1.24, 0., 0.56, 0.16],
            [3, 1, 8],
        );
        for dx in [-0.32, 0.32] {
            // Octagonal barrels taper toward the eyepieces on the south side.
            let ring = |depth: f32, radius: f32| {
                [
                    (-0.4, 1.),
                    (0.4, 1.),
                    (1., 0.4),
                    (1., -0.4),
                    (0.4, -1.),
                    (-0.4, -1.),
                    (-1., -0.4),
                    (-1., 0.4),
                ]
                .map(|(a, b)| {
                    [
                        x + dx + a * radius,
                        1.42 + b * radius - depth * 0.15,
                        z + depth,
                    ]
                })
            };
            let mut prev = ring(-0.42, 0.32);
            for (depth, radius, colors) in [
                (-0.31, 0.32, [14, 13, 12]),
                (0.12, 0.29, [5, 8, 2]),
                (0.23, 0.21, [3, 2, 1]),
                (0.39, 0.21, [2, 1, 0]),
                (0.40, 0.14, [0, 0, 0]),
                (0.41, 0.07, [11, 10, 9]),
                (0.42, 0., [10, 9, 8]),
            ] {
                let next = ring(depth, radius);
                for i in 0..8 {
                    let j = (i + 1) % 8;
                    let c = colors[match i {
                        0 | 7 => 0,
                        1 | 2 | 6 => 1,
                        _ => 2,
                    }];
                    let uv = [50. + 4. * (c % 4) as f32, 50. + 4. * (c / 4) as f32];
                    stand
                        .faces
                        .push(([prev[i], next[i], next[j], prev[j]], [uv; 4]));
                }
                prev = next;
            }
        }
    }

    pub(super) fn league_gate(&mut self, id: &str, x: f32, z: f32) {
        let colour = match id {
            "km_lg_ice" => 10,
            "km_ghost" => 13,
            _ => 14,
        };
        let mut m = Monument {
            faces: self.0.entry(id.into()).or_default(),
            center: [x, z - 0.4],
        };
        for dx in [-0.73, 0.73] {
            m.tier(
                [dx, 0., 0., 0.15, 0.19],
                [dx, 2.4, 0., 0.13, 0.19],
                [3, 1, 5],
            );
            for y in [0.2, 2.1] {
                m.tier(
                    [dx, y, 0., 0.18, 0.21],
                    [dx, y + 0.14, 0., 0.18, 0.21],
                    [colour, 4, 7],
                );
            }
        }
        m.tier(
            [0., 2.35, 0., 1., 0.22],
            [0., 2.65, 0., 1.2, 0.3],
            [1, 0, colour],
        );
        m.tier(
            [0., 2.65, 0., 1.2, 0.3],
            [0., 2.74, 0., 1.2, 0.3],
            [colour, 4, 7],
        );
        m.tier(
            [0., 2.36, 0.33, 0.02, 0.04],
            [0., 2.64, 0.33, 0.24, 0.04],
            [15, colour, colour],
        );
    }

    pub(super) fn league_pillar(&mut self, id: &str, x: f32, z: f32, neighbours: [bool; 4]) {
        self.floor_patch(id, [x, z, 1., 1.], 0., [0., 32., 16., 16.]);
        let mut m = Monument {
            faces: self.0.get_mut(id).unwrap(),
            center: [x + 0.5, z + 0.5],
        };
        if neighbours.contains(&true) {
            m.band(0., 0.85, 0.5, [8, 1, 9]);
            m.band(0.85, 0.15, 0.5, [13, 12, 1]);
            self.floor_patch(id, [x, z, 1., 1.], 1.025, [0., 32., 16., 16.]);
            return;
        }
        m.band(0., 0.16, 0.47, [2, 1, 4]);
        m.band(0.16, 0.09, 0.42, [5, 3, 6]);
        match id {
            "km_lg_ice" => m.ice(),
            "km244_040king" | "km254_056hof" => m.beacon(id == "km254_056hof"),
            "km_dojo" => m.dojo(),
            "km_ghost" => m.crypt(),
            "km_dragon" => m.dragon(),
            _ => unreachable!(),
        }
    }
}

#[test]
fn league_sheets_survive_nitro_packing_and_keep_the_centre_lane_clear() {
    for id in [
        "km_lg_ice",
        "km_dojo",
        "km_ghost",
        "km_dragon",
        "km244_040king",
        "km254_056hof",
    ] {
        let image = btx::preview(id).unwrap();
        assert_eq!((image.width, image.height), (64, 64));
        assert_ne!(image.get(50, 50), image.get(62, 62));
        let mut mesh = Mesh::default();
        for x in [4., 12.] {
            mesh.league_pillar(id, x, 7., [false; 4]);
        }
        let faces = &mesh.0[id];
        assert!(faces
            .iter()
            .any(|(face, _)| face.iter().any(|p| p[1] > 2.5)));
        for (face, uv) in faces {
            assert!(face.iter().all(|p| p[0] < 6. || p[0] > 11.));
            assert!(uv.iter().flatten().all(|v| (0.0..=64.).contains(v)));
        }
        mesh.league_gate(id, 8.5, 3.);
        for (face, _) in &mesh.0[id] {
            assert!(face.iter().all(|p| p[1] > 2. || p[0] <= 8. || p[0] >= 9.));
        }
    }
    let sky = btx::preview("km_sky").unwrap();
    assert_eq!((sky.width, sky.height), (64, 64));
}
impl Monument<'_> {
    // Map one upright panel from its lower edge, keeping the lattice vertical
    // on both sides of the dojo.
    fn dojo_panel(
        &mut self,
        a: [f32; 2],
        b: [f32; 2],
        low: f32,
        high: f32,
        [top, bottom]: [f32; 2],
    ) {
        self.faces.push((
            [
                [a[0], low, a[1]],
                [b[0], low, b[1]],
                [b[0], high, b[1]],
                [a[0], high, a[1]],
            ],
            [[0., bottom], [16., bottom], [16., top], [0., top]],
        ));
    }

    fn dojo_bay(&mut self, a: [f32; 2], b: [f32; 2], base: f32) {
        self.dojo_panel(a, b, base, base + 1.2, [32., 48.]);
        self.dojo_panel(a, b, base + 1.2, base + 4.4, [0., 32.]);
    }

    fn punching_bag(&mut self, side: f32) {
        // Timber upright and cantilever, with two straps meeting the hook.
        let post = 1.15 * side;
        self.tier(
            [post, 0., 0., 0.17, 0.2],
            [post, 3.8, 0., 0.17, 0.2],
            [3, 1, 5],
        );
        self.tier(
            [post * 0.45, 3.5, 0., 0.93, 0.16],
            [post * 0.45, 3.8, 0., 0.93, 0.16],
            [4, 2, 6],
        );
        for dx in [-0.29, 0.29] {
            self.tier(
                [dx, 2.65, 0., 0.05, 0.05],
                [0., 3.55, 0., 0.045, 0.045],
                [1, 0, 6],
            );
        }
        let profile = [
            (0.52, 0.28),
            (0.66, 0.43),
            (0.88, 0.43),
            (0.98, 0.43),
            (2.24, 0.43),
            (2.35, 0.43),
            (2.55, 0.43),
            (2.7, 0.27),
        ];
        for (i, pair) in profile.windows(2).enumerate() {
            let [x, z] = self.center;
            let point = |(y, r): (f32, f32), n: usize| {
                let t = (n as f32 - 0.5) * std::f32::consts::FRAC_PI_4;
                [x + r * t.sin(), y, z + r * t.cos()]
            };
            for n in 0..8 {
                let shade = match i {
                    0 | 6 => 1,
                    2 | 4 => {
                        if n == 0 {
                            7
                        } else {
                            6
                        }
                    }
                    _ => [9, 8, 1, 1, 1, 8, 9, 10][n],
                };
                let uv = [50. + 4. * (shade % 4) as f32, 50. + 4. * (shade / 4) as f32];
                self.faces.push((
                    [
                        point(pair[0], n),
                        point(pair[0], n + 1),
                        point(pair[1], n + 1),
                        point(pair[1], n),
                    ],
                    [uv; 4],
                ));
            }
        }
        self.band(2.64, 0.06, 0.24, [1, 0, 2]);
        for y in [1.32, 1.58] {
            self.tier(
                [0., y, 0.41, 0.14, 0.01],
                [0., y + 0.12, 0.41, 0.14, 0.01],
                [15, 14, 7],
            );
        }
    }

    fn headstone(&mut self, h: f32) {
        self.band(-0.65, 0.72, 0.65, [2, 1, 4]);
        self.band(0.07, 0.22, 0.56, [4, 2, 6]);
        self.tier(
            [0., 0.29, 0., 0.45, 0.24],
            [0., h, 0., 0.41, 0.22],
            [4, 2, 6],
        );
        self.tier(
            [0., h, 0., 0.41, 0.22],
            [0., h + 0.26, 0., 0.22, 0.19],
            [5, 3, 6],
        );
        for (y, w) in [(0.56, 0.18), (0.76, 0.24), (0.96, 0.13)] {
            self.tier(
                [0., y, 0.25, w, 0.02],
                [0., y + 0.07, 0.25, w, 0.02],
                [1, 0, 2],
            );
        }
        self.tier(
            [0., h - 0.31, 0.25, 0.01, 0.02],
            [0., h - 0.13, 0.25, 0.14, 0.02],
            [9, 8, 10],
        );
        self.tier(
            [0., h - 0.13, 0.25, 0.14, 0.02],
            [0., h + 0.05, 0.25, 0.01, 0.02],
            [10, 9, 11],
        );
    }
}

impl Mesh {
    pub(super) fn league_sides(&mut self, land: usize, id: &str) {
        if land == 293 {
            self.skull(6.5, 2.3);
            for (p, _) in self.0.get_mut(id).unwrap() {
                for v in p {
                    v[1] += 2.;
                }
            }
            for (z, x, s) in [
                (8.6, 1.35, 0.86),
                (12.8, 1.45, 0.94),
                (15.8, 2.4, 1.),
                (18.6, 2.5, 0.8),
            ] {
                self.rib(x, z, 1., s);
                self.rib(13. - x, z, -1., s);
            }
            return;
        }
        // Repeat the original ice reflections or crypt paving down both pits.
        if matches!(land, 291 | 294) {
            for x in [0., 2.5, 8., 10.5] {
                for z in [13., 15., 17., 19.] {
                    let level = if land == 291 { -1.55 } else { -0.4 };
                    self.floor_patch(id, [x, z, 2.5, 2.], level, [0., 48., 16., 16.]);
                }
            }
        }
        if land == 292 {
            // Wood landing, two risers and a woven runner at both entrances.
            for row in 2..23 {
                if (8..16).contains(&row) {
                    continue;
                }
                let span = match row {
                    2..=5 => 1..12,
                    _ => 5..8,
                };
                for col in span {
                    let x = col as f32;
                    let z = row as f32;
                    let y = (8. - z).clamp(0., 2.);
                    let v = if col == 6 { 32. } else { 0. };
                    self.floor_patch(id, [x, z, 1., 1.], y, [v, 48., 16., 16.]);
                    if row == 6 || row == 7 {
                        let points = &mut self.0.get_mut(id).unwrap().last_mut().unwrap().0;
                        points[0][1] -= 1.;
                        points[1][1] -= 1.;
                    }
                }
            }
        }
        let faces = self.0.entry(id.into()).or_default();

        for sign in [-1., 1.] {
            let x = |offset: f32| 6.5 + sign * offset;
            let mut m = Monument {
                faces,
                center: [0.; 2],
            };
            match land {
                291 => {
                    m.center = [x(4.4), 16.5];
                    m.tier(
                        [0., -2.9, 0., 2.85, 3.5],
                        [0., -1.6, 0., 2.85, 3.5],
                        [1, 1, 2],
                    );
                    for (z, offset, h) in [
                        (5., 5.9, 1.6),
                        (8.2, 5.8, 1.2),
                        (11., 5.9, 1.65),
                        (13.8, 4.7, 1.35),
                        (15.1, 3.1, 0.82),
                        (17., 4.5, 1.85),
                        (19., 3.3, 1.15),
                    ] {
                        m.center = [x(offset), z];
                        m.tier(
                            [0., -2.6, 0., 1.25, 1.3],
                            [0., 0.04, 0., 0.68, 0.64],
                            [3, 2, 6],
                        );
                        let start = m.faces.len();
                        m.ice();
                        for (points, _) in &mut m.faces[start..] {
                            for p in points {
                                p[0] = x(offset) + (p[0] - x(offset)) * 1.6 + sign * p[1] * 0.1;
                                p[1] = p[1] * h - 0.2;
                            }
                        }
                    }
                }
                292 => {
                    // Panel the dojo beyond the ropes, including the low battle camera's horizon.
                    m.center = [x(3.4), 2.4];
                    m.tier(
                        [0., -3., 0., 2.1, 0.12],
                        [0., 5.8, 0., 2.1, 0.12],
                        [2, 1, 3],
                    );
                    // Follow the floor outline with vertical shoji screens. Leave
                    // the south edge open to the camera on either side of the door.
                    for (offset, start, end, bays) in
                        [(5.5, 2.5, 6., 2), (1.5, 6., 8., 1), (5.5, 8., 16., 4)]
                    {
                        let step = (end - start) / bays as f32;
                        let edge = |z| [x(offset), z];
                        for i in 0..bays {
                            let mid = start + (i as f32 + 0.5) * step;
                            let half = sign * step * 0.5;
                            m.dojo_bay(edge(mid - half), edge(mid + half), 0.);
                        }
                        for i in (0..=bays).step_by(2) {
                            m.center = edge(start + i as f32 * step);
                            m.band(0., 4.5, 0.12, [4, 3, 6]);
                            m.band(3.9, 0.1, 0.14, [14, 12, 15]);
                        }
                    }
                    for offset in [2.5, 4.5] {
                        for (z, base) in [(2.55, 2.), (8., 0.)] {
                            m.dojo_bay([x(offset) - 1., z], [x(offset) + 1., z], base);
                        }
                    }
                    m.center = [x(3.5), 4.25];
                    let start = m.faces.len();
                    m.dojo();
                    for (face, _) in &mut m.faces[start..] {
                        for v in face {
                            v[1] += 2.;
                        }
                    }
                    m.band(2., 0.26, 0.44, [2, 1, 6]);
                    m.center = [x(3.5), 5.85];
                    m.tier([0., -0.8, 0., 2., 0.14], [0., 2., 0., 2., 0.14], [2, 1, 4]);
                    for y in [0.2, 1.65] {
                        m.tier(
                            [0., y, 0., 2., 0.18],
                            [0., y + 0.12, 0., 2., 0.18],
                            [5, 3, 7],
                        );
                    }
                    m.center = [x(3.4), 12.];
                    m.tier([0., -0.65, 0., 2.12, 4.], [0., 0., 0., 2.12, 4.], [3, 1, 2]);
                    for z in [9.5, 14.5] {
                        m.center = [x(4.), z];
                        m.punching_bag(sign);
                    }
                    for z in [8.25, 15.75] {
                        m.center = [x(5.2), z];
                        m.band(0., 1.5, 0.16, [2, 1, 5]);
                        m.band(1.5, 0.14, 0.2, [14, 12, 15]);
                    }
                    m.center = [x(5.2), 12.];
                    for (y, c) in [(0.4, 9), (0.88, 7), (1.36, 9)] {
                        m.tier(
                            [0., y, 0., 0.05, 3.75],
                            [0., y + 0.08, 0., 0.05, 3.75],
                            [c, c, c],
                        );
                    }
                }
                294 => {
                    for (z, offset, w, depth) in [(9., 5.85, 1.12, 4.), (16.5, 4.65, 2.75, 3.5)] {
                        m.center = [x(offset), z];
                        m.tier(
                            [0., -2., 0., w, depth],
                            [0., -0.44, 0., w, depth],
                            [1, 0, 1],
                        );
                    }
                    for (z, d, h) in [
                        (7., 5.3, 2.2),
                        (10., 5.7, 1.7),
                        (13.9, 4.7, 2.3),
                        (14.6, 3.25, 1.5),
                        (16.3, 5.1, 1.8),
                        (18.7, 3.8, 2.1),
                    ] {
                        m.center = [x(d), z];
                        m.headstone(h);
                    }
                    for (z, d) in [(8.5, 5.4), (12., 5.3), (16.5, 2.7), (19., 5.3)] {
                        m.center = [x(d), z];
                        m.band(-0.6, 0.88, 0.52, [2, 1, 4]);
                        m.crypt();
                    }
                }
                _ => unreachable!(),
            }
        }
    }
}
