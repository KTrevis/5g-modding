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
