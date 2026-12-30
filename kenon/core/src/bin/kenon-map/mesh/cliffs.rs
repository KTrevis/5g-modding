use super::*;

impl Mesh {
    // A one-tile rise. Compute the inset from all four cells meeting at a
    // corner so neighbouring blocks share exactly the same crest.
    pub(super) fn plateau(&mut self, rows: &[Row], x: i32, z: i32, atlas: &Atlas) {
        let tile = |a: i32, b: i32| {
            rows.get(b as usize)
                .and_then(|row| row.get(a as usize))
                .map(Cell::terrain)
        };
        let raised = |a, b| {
            matches!(
                tile(a, b),
                Some(Plateau | PlateauEdge | CavePlateau | CaveLadderDown | CaveLadderUp)
            )
        };
        let corners = [[x, z + 1], [x + 1, z + 1], [x + 1, z], [x, z]];
        let crest = corners.map(|[u, v]| {
            let mut dx = 0;
            let mut dz = 0;
            for a in [-1, 1] {
                for b in [-1, 1] {
                    // The landing and the side walls meet the steps without a bevel.
                    if tile(u + (a - 1) / 2, v + (b - 1) / 2) == Some(StairsNorth) {
                        return [u as f32, 1., v as f32];
                    }
                    if raised(u + (a - 1) / 2, v + (b - 1) / 2) {
                        dx += a;
                        dz += b;
                    }
                }
            }
            [
                u as f32 + dx as f32 * 0.1875,
                1.,
                v as f32 + dz as f32 * 0.1875,
            ]
        });
        let cave = matches!(
            tile(x, z),
            Some(CavePlateau | CaveLadderDown | CaveLadderUp)
        );
        if cave {
            self.quad(CAVE_FLOOR, crest, 16., 16.);
        } else {
            if let Some(texture) = rows[z as usize][x as usize].texture() {
                let info = &atlas[texture];
                self.quad(texture, crest, info.width as f32, info.height as f32);
            } else {
                self.quad(PLATEAU_TOP, crest, 64., 64.);
            }
        }
        for (i, (dx, dz)) in [(0, 1), (1, 0), (0, -1), (-1, 0)].into_iter().enumerate() {
            if dz == 1 && tile(x, z + 1) == Some(StairsNorth) {
                continue;
            }
            if !raised(x + dx, z + dz) {
                let j = (i + 1) % 4;
                let foot = |k: usize| [corners[k][0] as f32, 0., corners[k][1] as f32];
                self.quad(
                    if cave { ROCK_FACE } else { PLATEAU_ROCK },
                    [foot(i), foot(j), crest[j], crest[i]],
                    16.,
                    16.,
                );
            }
        }
    }

    pub(super) fn stairs_north(&mut self, x: f32, z: f32, width: f32) {
        // Both treads and risers use the stone strip between the side trims.
        let faces = self.0.entry(STAIR_STONE.into()).or_default();
        for column in 0..width as usize {
            let x = x + column as f32;
            let right = x + 1.;
            for step in 0..8 {
                let low = step as f32 / 8.;
                let high = low + 0.125;
                let front = z + 1. - low;
                let back = front - 0.125;
                faces.push((
                    [
                        [x, low, front],
                        [right, low, front],
                        [right, high, front],
                        [x, high, front],
                    ],
                    [[5., 8.], [21., 8.], [21., 6.], [5., 6.]],
                ));
                faces.push((
                    [
                        [x, high, front],
                        [right, high, front],
                        [right, high, back],
                        [x, high, back],
                    ],
                    [[5., 6.], [21., 6.], [21., 4.], [5., 4.]],
                ));
            }
        }
    }

    // Evaluate each shared corner in matrix space, including across chunk seams.
    pub(super) fn cliff(&mut self, rows: &[Row], x: i32, z: i32) {
        let terrain = rows[z as usize][x as usize].terrain();
        let underground = matches!(terrain, CaveWall | CaveRim);
        let level = |u: i32, v: i32| {
            rows.get(v as usize)
                .and_then(|r| r.get(u as usize))
                .map_or(0, |c| match c.terrain() {
                    UpperCliff | CaveWall => 2,
                    CaveRim => 1,
                    Cliff | CliffEntrance => 1,
                    _ => 0,
                })
        };
        let height_level = level(x, z);
        let corners = [[x, z + 1], [x + 1, z + 1], [x + 1, z], [x, z]];
        let mut previous = None;
        for tier in 1..=height_level {
            let profile = |[u, v]: [i32; 2]| {
                let mut dx = 0;
                let mut dz = 0;
                for a in [-1, 1] {
                    for b in [-1, 1] {
                        if level(u + (a - 1) / 2, v + (b - 1) / 2) >= tier {
                            dx += a;
                            dz += b;
                        }
                    }
                }
                // Round exposed corners and slope the face away from the trail.
                let corner = dx != 0 && dz != 0;
                let inset = if corner { 0.4375 } else { 0.125 };
                let base = if corner { 0.25 } else { 0. };
                let ridge = (u as f32 * 0.52 + v as f32 * 0.32).sin()
                    + (v as f32 * 0.81 - u as f32 * 0.19).cos();
                let height = if dx == 0 && dz == 0 { 2.125 } else { 1.5 };
                let foot = [u as f32 + dx as f32 * base, 0., v as f32 + dz as f32 * base];
                let rim = [
                    u as f32 + dx as f32 * inset,
                    if underground {
                        // Keep the near lip below the player and ladder on the last row.
                        let rise = if dz > 0 { 0.25 } else { 0.875 };
                        0.375 + ridge * 0.06 + (tier - 1) as f32 * rise
                    } else {
                        height + ridge * 0.18 + (tier - 1) as f32 * 1.875
                    },
                    v as f32 + dz as f32 * inset,
                ];
                (foot, rim)
            };
            let points = corners.map(profile);
            let crest = points.map(|(_, rim)| rim);
            // The lower rim is also the exact base of the next wall.
            let feet = previous.unwrap_or_else(|| points.map(|(foot, _)| foot));
            previous = Some(crest);
            if tier == height_level {
                let uv = if underground {
                    [[0., 16.], [16., 16.], [16., 0.], [0., 0.]]
                } else {
                    corners
                        .map(|[u, v]| [(u - x / 2 * 2) as f32 * 16., (v - z / 2 * 2) as f32 * 16.])
                };
                self.0
                    .entry(if underground { ROCK } else { CLIFF_TOP }.into())
                    .or_default()
                    .push((crest, uv));
            }
            for (i, (dx, dz)) in [(0, 1), (1, 0), (0, -1), (-1, 0)].into_iter().enumerate() {
                if level(x + dx, z + dz) >= tier {
                    continue;
                }
                let j = (i + 1) % 4;
                let u = if underground {
                    0.
                } else {
                    ((if dx == 0 { x } else { z }) % 2) as f32 * 16.
                };
                let bottom = if underground { 15. } else { 63. };
                self.0
                    .entry(if underground { ROCK_FACE } else { CLIFF_FACE }.into())
                    .or_default()
                    .push((
                        [feet[i], feet[j], crest[j], crest[i]],
                        [[u, bottom], [u + 16., bottom], [u + 16., 0.], [u, 0.]],
                    ));
            }
        }
    }

    pub(super) fn cliff_entrance(&mut self, x: f32, z: f32) {
        self.wall_opening(x, z, (0, 1));
    }

    pub(super) fn wall_opening(&mut self, x: f32, z: f32, (dx, dz): (isize, isize)) {
        // Rotate the dark arch toward the landing, just ahead of the rock face.
        let (dx, dz) = (dx as f32, dz as f32);
        let point = |u: f32, h: f32| {
            [
                x + 0.5 + (u - 0.5) * dz + dx * 0.53125,
                h,
                z + 0.5 - (u - 0.5) * dx + dz * 0.53125,
            ]
        };
        self.quad(
            BACKDROP,
            [
                point(0.06, 0.),
                point(0.94, 0.),
                point(0.94, 0.875),
                point(0.06, 0.875),
            ],
            12.,
            12.,
        );
        self.quad(
            BACKDROP,
            [
                point(0.06, 0.875),
                point(0.94, 0.875),
                point(0.73, 1.1875),
                point(0.27, 1.1875),
            ],
            12.,
            4.,
        );
    }

    pub(super) fn side_ledge(&mut self, x: f32, z: f32, east: bool, caps: [bool; 2]) {
        let mut strip = Mesh::default();
        strip.ledge(0., 0., 1., if east { [caps[1], caps[0]] } else { caps });
        for (mat, faces) in strip.0 {
            self.0
                .entry(mat)
                .or_default()
                .extend(faces.into_iter().map(|(p, uv)| {
                    (
                        p.map(|[u, h, v]| {
                            if east {
                                [x + v, h, z + 1. - u]
                            } else {
                                [x + 1. - v, h, z + u]
                            }
                        }),
                        uv,
                    )
                }));
        }
    }

    // Sweep the same crest and slopes as a straight ledge through a quarter
    // circle. The horizontal tile owns the bend, even across a block seam.
    pub(super) fn ledge_bend(&mut self, x: f32, z: f32, east: bool) {
        let center = if east { x } else { x + 1. };
        for (mat, depth, crest_v, foot_v) in LEDGE_SLOPES {
            let faces = self.0.entry(mat.into()).or_default();
            let point = |i: usize, d: f32, h: f32| {
                let angle = i as f32 * std::f32::consts::FRAC_PI_8;
                let (sin, cos) = angle.sin_cos();
                let radius = 0.5 + d;
                [
                    center + if east { radius * sin } else { -radius * cos },
                    h,
                    z + if east { radius * cos } else { radius * sin },
                ]
            };
            for i in 0..4 {
                let mut strip = [
                    point(i, depth, 0.),
                    point(i + 1, depth, 0.),
                    point(i + 1, 0., LEDGE_HEIGHT),
                    point(i, 0., LEDGE_HEIGHT),
                ];
                let u = i as f32 * 4.;
                let mut uv = [
                    [u, foot_v],
                    [u + 4., foot_v],
                    [u + 4., crest_v],
                    [u, crest_v],
                ];
                if depth < 0. {
                    strip.reverse();
                    uv.reverse();
                }
                faces.push((strip, uv));
            }
        }
    }

    pub(super) fn ledge(&mut self, x: f32, z: f32, width: f32, caps: [bool; 2]) {
        const RADIUS: f32 = 0.375;

        let (left, right, center) = (
            x + if caps[0] { RADIUS } else { 0. },
            x + width - if caps[1] { RADIUS } else { 0. },
            z + 0.5,
        );
        let u = (right - left) * 16.;
        // The first two rows of sea_gake01 are cut out for the shoreline.
        // Leave a texel of margin so the crest stays opaque at every angle.
        for (mat, depth, crest_v, foot_v) in LEDGE_SLOPES {
            let faces = self.0.entry(mat.into()).or_default();
            let crest = |cx| [cx, LEDGE_HEIGHT, center];
            let mut strip = [
                [left, 0., center + depth],
                [right, 0., center + depth],
                crest(right),
                crest(left),
            ];
            let mut uv = [[0., foot_v], [u, foot_v], [u, crest_v], [0., crest_v]];
            if depth < 0. {
                strip.reverse();
                uv.reverse();
            }
            faces.push((strip, uv));

            // Close each end with two quarter ellipses. Two arc segments
            // per GX quad keep the split diagonal running from crest to foot.
            for ((cx, side, base_u), cap) in [(left, -1., 0.), (right, 1., u)].into_iter().zip(caps)
            {
                if !cap {
                    continue;
                }
                for start in [0, 2] {
                    let mut points = [crest(cx); 4];
                    let mut tex = [[base_u, crest_v]; 4];
                    for i in 0..3 {
                        let angle = (start + i) as f32 * std::f32::consts::FRAC_PI_8;
                        let (sin, cos) = angle.sin_cos();
                        points[i + 1] = [cx + side * RADIUS * sin, 0., center + depth * cos];
                        tex[i + 1] = [base_u + side * RADIUS * angle * 16., foot_v];
                    }
                    if side * depth < 0. {
                        points.swap(1, 3);
                        tex.swap(1, 3);
                    }
                    faces.push((points, tex));
                }
            }
        }
    }
}
