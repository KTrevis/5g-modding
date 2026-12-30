use super::*;

impl Mesh {
    // Turn a rock around the middle of its tile, given its shape at the
    // origin. Shrink it where a corner would reach a neighbour, so rocks side
    // by side never overlap and nothing leaves the blocked tile.
    fn set_rock(&mut self, rock: Mesh, [x, z]: [usize; 2], heading: f32) {
        let (sin, cos) = heading.to_radians().sin_cos();
        let turn = |[a, y, b]: Point| {
            let (a, b) = (a - 0.5, b - 0.5);
            [a * cos + b * sin, y, b * cos - a * sin]
        };
        let reach = rock.0.values().flatten().flat_map(|(points, _)| points)
            .map(|&p| turn(p))
            .fold(0.5f32, |far, [a, _, b]| far.max(a.abs()).max(b.abs()));
        let scale = 0.5 / reach;
        let side = |a: Point, b: Point| (0..3).map(|i| (a[i] - b[i]).powi(2)).sum::<f32>().sqrt();
        for (material, faces) in rock.0 {
            // Reefs and crystals join their faces into strips by equal UVs.
            let joined = !matches!(material.as_str(), ROCK | ROCK_FACE);
            self.0.entry(material).or_default().extend(faces.into_iter().map(|(from, uv)| {
                let points = from.map(|p| {
                    let [a, y, b] = turn(p);
                    [x as f32 + 0.5 + a * scale, y, z as f32 + 0.5 + b * scale]
                });
                // A smaller side shows less of its picture, not a squeezed one.
                let height = if joined { 1. } else { side(points[3], points[0]) / side(from[3], from[0]) };
                let left = uv.iter().map(|t| t[0]).fold(f32::MAX, f32::min);
                (points, uv.map(|[u, v]| [left + (u - left) * scale, v * height]))
            }));
        }
    }

    // Taper the outcrop into the water. Use the light part of the rock
    // texture at the summit and the dark edge at the waterline.
    pub(super) fn sea_rock(&mut self, x: usize, z: usize, heading: f32) {
        let mut rock = Mesh::default();
        let h = 0.375 + ((x + 3 * z) % 4) as f32 / 16.;
        let rim = [
            [0.2, 0.95],
            [0.75, 1.],
            [1., 0.7],
            [0.9, 0.25],
            [0.65, 0.],
            [0.25, 0.1],
            [0., 0.35],
            [0.05, 0.75],
        ];
        let base = rim.map(|[u, v]| [u, WATER_LEVEL, v]);
        let peak = rim.map(|[u, v]| [0.28 + u * 0.4, h - v * 0.15, 0.25 + v * 0.4]);
        for i in 0..8 {
            let j = (i + 1) % 8;
            // Mirror every other side. The ring then has no seam and packs as
            // one strip, which keeps reefs within the block budget.
            let [u, v] = if i % 2 == 0 { [0., 12.] } else { [12., 0.] };
            rock.0.entry(SEA_ROCK.into()).or_default().push((
                [base[i], base[j], peak[j], peak[i]],
                [[u, 32.], [v, 32.], [v, 0.], [u, 0.]],
            ));
        }
        for i in [1, 3, 5] {
            rock.quad(
                SEA_ROCK,
                [peak[0], peak[i], peak[i + 1], peak[i + 2]],
                12.,
                6.,
            );
        }
        self.set_rock(rock, [x, z], heading);
    }

    // Three unequal prisms on one blocked tile. Each face has its own
    // highlight so the points stay distinct under the field camera.
    pub(super) fn crystals(&mut self, x: usize, z: usize, heading: f32) {
        let mut rock = Mesh::default();
        let flip = (x + z) % 2 == 0;
        // The cluster takes the full turn. Each prism only turns a little, so
        // its lit facets and its missing rear faces stay on the same side.
        let twist = ((heading + 45.) % 90. - 45.) * 0.5;
        let (sin, cos) = (twist - heading).to_radians().sin_cos();
        for (cx, cz, r, h) in [
            (0.46, 0.39, 0.34, 1.15 + (x % 3) as f32 * 0.12),
            (0.78, 0.64, 0.21, 0.77),
            (0.26, 0.75, 0.20, 0.52),
        ] {
            let center = if flip { 1. - cx } else { cx };
            let tilt = (center - 0.5) * 0.38;
            let ring = |scale: f32, rise: f32| {
                [[-1., 0.], [0., 1.], [1., 0.], [0., -1.]].map(|[a, b]: [f32; 2]| {
                    [
                        center + (a * cos + b * sin) * r * scale + tilt * rise,
                        h * rise,
                        cz + (b * cos - a * sin) * r * scale,
                    ]
                })
            };
            let base = ring(1., 0.);
            let rim = ring(0.82, 0.66);
            let tip = ring(0., 1.);
            for i in 0..4 {
                let j = (i + 1) % 4;
                for (a, b, u) in [(base, rim, 33.), (rim, tip, 49.)] {
                    // The rear vertical faces are hidden from the field camera.
                    // Keep all four sloping facets of the pointed cap.
                    if i >= 2 && u == 33. {
                        continue;
                    }
                    let u = u + i as f32 * 4.;
                    rock.0.entry(btx::ICE.into()).or_default().push((
                        [a[i], a[j], b[j], b[i]],
                        [[u, 63.], [u + 1., 63.], [u + 1., 32.], [u, 32.]],
                    ));
                }
            }
        }
        self.set_rock(rock, [x, z], heading);
    }

    pub(super) fn cave_palette(&mut self, palette: CavePalette) {
        for (src, dst) in [CAVE_FLOOR, ROCK, ROCK_FACE].into_iter().zip(palette.materials()) {
            if src == dst {
                continue;
            }
            let Some(mut faces) = self.0.remove(src) else { continue };
            if src == ROCK && matches!(palette, CavePalette::Crystal) {
                // Sample all four quadrants of Black's 32 px rock sheet.
                for (points, uv) in &mut faces {
                    let [x, _, z] = points[3];
                    for [u, v] in uv {
                        *u += x.round().rem_euclid(2.) * 16.;
                        *v += z.round().rem_euclid(2.) * 16.;
                    }
                }
            }
            if src == ROCK && matches!(palette, CavePalette::Slate | CavePalette::DarkSlate) {
                // Skip the bright ledge and its fringe when tiling the crest.
                for (_, uv) in &mut faces {
                    for [_, v] in uv {
                        *v = 6. + 0.625 * *v;
                    }
                }
            }
            if src == ROCK_FACE {
                let crystal = matches!(palette, CavePalette::Crystal);
                let columns = if crystal { 4. } else { 2. };
                for (points, uv) in &mut faces {
                    let offset = (points[0][0] + points[0][2]).round().rem_euclid(columns) * 16.;
                    for [u, v] in uv {
                        *u += offset;
                        if crystal || matches!(palette, CavePalette::Slate | CavePalette::DarkSlate) {
                            *v *= 2.;
                        }
                    }
                }
            }
            self.0.entry(dst.into()).or_default().extend(faces);
        }
    }

    // Keep the walk plane intact. Offset the opening towards the viewer
    // to expose more of the far wall, even at the field camera's low angle.
    pub(super) fn cave_pit(&mut self, x: f32, z: f32, ice: bool) {
        const OUTLINE: [(f32, f32); 9] = [
            (-4., -7.), (3., -7.), (7., -4.), (8., 1.), (5., 6.),
            (0., 8.), (-6., 6.), (-8., 2.), (-7., -3.),
        ];
        let point = |(a, b): (f32, f32), scale: f32, drop: f32| {
            [x + 0.5 + a * scale / 16., 0.03125, z + 0.5 + b * scale / 16. + drop]
        };
        let uv = |(a, b): (f32, f32), scale: f32| {
            [32. + a * 3.65 * scale, 32. + b * 3.55 * scale]
        };
        let center = point((0., 0.), 0., 0.125);
        for (i, &a) in OUTLINE.iter().enumerate() {
            let b = OUTLINE[(i + 1) % OUTLINE.len()];
            let f = point(a, 0.79, 0.06);
            let g = point(b, 0.79, 0.06);
            let inner_a = point(a, 0.56, 0.125);
            let inner_b = point(b, 0.56, 0.125);
            self.quad(BACKDROP, [inner_b, inner_a, center, center], 8., 8.);
            self.0.entry(PIT_WALL.into()).or_default().push((
                [inner_a, inner_b, g, f],
                [uv(a, 0.53), uv(b, 0.53), uv(b, 1.), uv(a, 1.)],
            ));
            // The rock face follows the plan's palette. Ice uses the same
            // four strips as the surrounding frozen cliffs.
            let rim = [f, g, point(b, 1., 0.), point(a, 1., 0.)];
            if ice {
                let u = (i % 4) as f32 * 16.;
                self.0.entry(btx::ICE.into()).or_default().push((
                    rim,
                    [[u, 30.], [u + 16., 30.], [u + 16., 0.], [u, 0.]],
                ));
            } else {
                self.quad(ROCK_FACE, rim, 16., 15.);
            }
        }
    }

    pub(super) fn freeze_cave(&mut self) {
        if let Some(floor) = self.0.remove(CAVE_FLOOR) {
            self.0.insert(btx::FROST.into(), floor);
        }
        for material in [ROCK, ROCK_FACE, "sea_gake01"] {
            let Some(mut faces) = self.0.remove(material) else {
                continue;
            };
            for (p, uv) in &mut faces {
                let shift = (p[0][0] + p[0][2]).round().rem_euclid(4.) * 16.;
                for [u, v] in uv {
                    if material == ROCK {
                        *u = *u * 1.94;
                        *v = 32. + *v * 1.94;
                    } else {
                        *u = shift + *u * 0.98;
                        *v *= 1.95;
                    }
                }
            }
            self.0.entry(btx::ICE.into()).or_default().extend(faces);
        }
    }

    pub(super) fn league_wall(&mut self, rows: &[Row], x: usize, z: usize) {
        let [roof, stone, gold, trim, cap] = LEAGUE_MATERIALS;
        let wall = |dx: isize, dz: isize| {
            rows.get(z.wrapping_add_signed(dz))
                .and_then(|r| r.get(x.wrapping_add_signed(dx)))
                .is_some_and(|c| matches!(c.terrain(), LeagueWall | LeagueArch))
        };
        let (a, b) = (x as f32, z as f32);
        let height = 1.75;
        self.floor(roof, a, b, height, 1., 1.);
        if x % 3 == 0 || !wall(-1, 0) || !wall(1, 0) {
            self.floor(cap, a + 0.25, b, height + 0.0625, 0.5, 1.);
        }
        for (dx, dz, u, v, s, t) in [
            (0, 1, a, b + 1., a + 1., b + 1.),
            (0, -1, a + 1., b, a, b),
            (-1, 0, a, b, a, b + 1.),
            (1, 0, a + 1., b + 1., a + 1., b),
        ] {
            if wall(dx, dz) {
                continue;
            }
            let pier = if dx == 0 {
                x % 3 == 0 || !wall(-1, 0) || !wall(1, 0)
            } else {
                z % 3 == 0
            };
            for (mat, low, high) in [
                (if pier { gold } else { stone }, 0., 1.5),
                (trim, 1.5, height),
            ] {
                self.quad(
                    mat,
                    [[u, low, v], [s, low, t], [s, high, t], [u, high, v]],
                    16.,
                    (high - low) * 16.,
                );
            }
            if dz == 1 || dx != 0 {
                self.floor(
                    cap,
                    a + if dx == 1 { 0.8 } else { 0. },
                    b + if dz == 1 { 0.8 } else { 0. },
                    height + 0.04,
                    if dx == 0 { 1. } else { 0.2 },
                    if dx == 0 { 0.2 } else { 1. },
                );
            }
        }
        if rows[z][x].terrain() == LeagueArch {
            for i in 0..5 {
                let left = a + i as f32;
                let right = left + 1.;
                let rise = |j: usize| {
                    if j == 0 || j == 5 {
                        height
                    } else {
                        height + 0.75
                    }
                };
                let (l, r) = (rise(i), rise(i + 1));
                self.quad(
                    roof,
                    [
                        [left, l + 0.25, b + 1.],
                        [right, r + 0.25, b + 1.],
                        [right, r + 0.25, b],
                        [left, l + 0.25, b],
                    ],
                    16.,
                    16.,
                );
                for (mat, lo, hi) in [(gold, 0., 0.1), (stone, 0.1, 0.25)] {
                    // Project onto the facade so the rising ends keep the same
                    // texel density as the horizontal lintel.
                    let front = [
                        [left, l + lo, b + 1.],
                        [right, r + lo, b + 1.],
                        [right, r + hi, b + 1.],
                        [left, l + hi, b + 1.],
                    ];
                    let uv = front.map(|[x, y, _]| [(x - left) * 16., (height + 1. - y) * 16.]);
                    self.0.entry(mat.into()).or_default().push((front, uv));
                }
            }
        }
    }

    pub(super) fn stone_post(&mut self, x: f32, z: f32) {
        // A single tapered shaft and cap keep the northern maze within
        // the field map buffer. The camera never sees the north face.
        // Dressed stone: the plain cap texture reads as a missing one outdoors.
        let [_, stone, ..] = LEAGUE_MATERIALS;
        let ring = |i: f32, y| {
            [
                [x + i, y, z + i],
                [x + i, y, z + 1. - i],
                [x + 1. - i, y, z + 1. - i],
                [x + 1. - i, y, z + i],
            ]
        };
        let base = ring(0.06, 0.);
        let top = ring(0.16, 0.9);
        for i in 0..3 {
            self.quad(stone, [base[i], base[i + 1], top[i + 1], top[i]], 16., 16.);
        }
        self.floor(stone, x + 0.1, z + 0.1, 0.9, 0.8, 0.8);
    }

    // Bake rubble into the floor to keep dense rooms within the field object budget.
    pub(super) fn rubble(&mut self, [x, z]: [usize; 2], heading: f32) {
        let mut rock = Mesh::default();
        let h = 0.5 + ((x + 3 * z) % 4) as f32 * 0.0625;
        let base = [[0., 0., 0.9], [0.9, 0., 1.], [1., 0., 0.12], [0.1, 0., 0.]];
        let top = [
            [0.23, h, 0.72],
            [0.76, h - 0.1, 0.8],
            [0.82, h, 0.3],
            [0.34, h + 0.1, 0.16],
        ];
        for i in 0..4 {
            let j = (i + 1) % 4;
            rock.quad(ROCK_FACE, [base[i], base[j], top[j], top[i]], 16., 11.);
        }
        rock.quad(ROCK, top, 16., 16.);
        self.set_rock(rock, [x, z], heading);
    }

    // Eight uneven sides of bare rock, and snow that overhangs them a little.
    // Each tile turns and stretches its own.
    pub(super) fn snowy_rock(&mut self, [x, z]: [f32; 2], tile: [i32; 2]) {
        let seed = (tile[0] * 7 + tile[1] * 13).rem_euclid(16);
        let tall = 0.85 + (seed % 4) as f32 * 0.1;
        let ring = |radius: f32, y: f32| -> [Point; 8] {
            std::array::from_fn(|i| {
                let angle = (i as f32 + seed as f32 / 16.) * std::f32::consts::FRAC_PI_4;
                let radius = radius * (1. - ((i as i32 * 5 + seed) % 3) as f32 * 0.07);
                [x + 0.5 - angle.cos() * radius, y * tall, z + 0.5 + angle.sin() * radius]
            })
        };
        let (foot, shoulder) = (ring(0.49, 0.), ring(0.4, 0.52));
        let (brim, crown) = (ring(0.43, 0.49), ring(0.22, 0.72));
        let snow = |p: Point| [p[0] * 16., p[2] * 16.];
        for i in 0..8 {
            let j = (i + 1) % 8;
            let u = (i % 4) as f32 * 8.;
            self.0.entry(SEA_ROCK.into()).or_default().push((
                [foot[i], foot[j], shoulder[j], shoulder[i]],
                [[u, 14.], [u + 6., 14.], [u + 5., 5.], [u, 5.]],
            ));
            let cap = [brim[i], brim[j], crown[j], crown[i]];
            self.0.entry("grass01ax".into()).or_default().push((cap, cap.map(snow)));
        }
        for i in [0, 2, 4] {
            let top = [crown[0], crown[i + 1], crown[i + 2], crown[(i + 3) % 8]];
            self.0.entry("grass01ax".into()).or_default().push((top, top.map(snow)));
        }
    }
}
