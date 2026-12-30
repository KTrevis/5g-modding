use super::*;

impl Mesh {
    // A single gatehouse with two independent east-west passages.
    pub(super) fn double_gate(&mut self, x: f32, z: f32) {
        let [roof, brick, glass, trim] = GATE_MATERIALS;
        let east = x + 6.;
        let south = z + 11.;
        // The two roof bays meet on the central flashing.
        for i in 0..6 {
            let left = x + i as f32;
            for j in 0..11 {
                let row = z + j as f32;
                let seam = j == 4 || j == 10;
                let end = if seam { row + 0.75 } else { row + 1. };
                self.floor(roof, left, row, 3., 1., end - row);
                if seam {
                    self.floor(trim, left, end, 3., 1., 0.25);
                }
            }
        }
        for (a, b, c) in [(x, east, south), (east, x, z)] {
            for (mat, base, top, w, h) in [
                (brick, 0., 2., 96., 32.),
                (glass, 2., 2.75, 32., 16.),
                (trim, 2.75, 3., 16., 4.),
            ] {
                self.quad(
                    mat,
                    [[a, base, c], [b, base, c], [b, top, c], [a, top, c]],
                    w,
                    h,
                );
            }
        }
        for (side, dir) in [(x, -1.), (east, 1.)] {
            for (a, b, entry) in [
                (0., 1., false),
                (1., 4., true),
                (4., 8., false),
                (8., 11., true),
            ] {
                let (u, v) = if dir < 0. {
                    (z + a, z + b)
                } else {
                    (z + b, z + a)
                };
                self.quad(
                    if entry { trim } else { brick },
                    [[side, 0., u], [side, 0., v], [side, 3., v], [side, 3., u]],
                    if entry { 16. } else { 32. },
                    if entry { 16. } else { 48. },
                );
                if entry {
                    let edge = side + dir * 0.5;
                    self.quad(
                        roof,
                        [
                            [edge, 2.5, u],
                            [edge, 2.5, v],
                            [side, 2.75, v],
                            [side, 2.75, u],
                        ],
                        16.,
                        8.,
                    );
                }
            }
        }
    }

    // Red bands run across the rug, purple bands down it. Repeat only the
    // central motif along the bordered axis. Across it, split at the 64-texel
    // sheet boundary unless the plan requests a stretched motif.
    pub(super) fn bordered_rug(&mut self, id: &str, [x, z, w, h]: [usize; 4], stretch: bool) {
        let red = id == "hg_i_rugred";
        let (length, span) = if red { (h, w) } else { (w, h) };
        let step = if stretch { span } else { 4 };
        for i in 0..length {
            let last = i + 1 == length;
            // Mirror the first red band at the far end. The purple sheet
            // already contains the opposite edge at columns 24..40.
            let (start, delta) = match (red, i, last) {
                (_, 0, _) => (0., 16.),
                (true, _, true) => (16., -16.),
                (true, _, false) => (16., 16.),
                (false, _, true) => (24., 16.),
                (false, _, false) => (8., 16.),
            };
            for j in (0..span).step_by(step) {
                let n = step.min(span - j);
                let texels = if stretch { 64. } else { (n * 16) as f32 };
                let (bounds, uv) = if red {
                    ([x + j, z + i, n, 1], [0., start, texels, delta])
                } else {
                    ([x + i, z + j, 1, n], [start, 0., delta, texels])
                };
                self.floor_patch(id, bounds.map(|v| v as f32), 0.025, uv);
            }
        }
    }

    pub(super) fn tiled_carpet(&mut self, id: &str, [x, z, w, h]: [usize; 4], size: [usize; 2]) {
        // Imported textures may clamp. Split at each repeat, clipping the last tile.
        let [tw, th] = size.map(|n| n as f32 / 16.);
        for row in 0..(h * 16).div_ceil(size[1]) {
            for col in 0..(w * 16).div_ceil(size[0]) {
                let (u, v) = (col as f32 * tw, row as f32 * th);
                self.floor(
                    id,
                    x as f32 + u,
                    z as f32 + v,
                    0.02,
                    tw.min(w as f32 - u),
                    th.min(h as f32 - v),
                );
            }
        }
    }

    // One continuous octagonal tower. Assign each panel to its nearest
    // chunk so the field renderer can stream the four quadrants independently.
    pub(super) fn mall(&mut self, [cx, cz]: [usize; 2], first: usize, start: usize) -> Vec<DoorLeaf> {
        let mut doors = Vec::new();
        let glass = [0., 0., 32., 32.];
        let trim = [0., 32., 64., 16.];
        let roof = [2., 33., 5., 2.];
        for side in 0..4 {
            let point = |mut x: f32, y: f32, mut z: f32| {
                for _ in 0..side {
                    (x, z) = (-z, x);
                }
                [
                    cx as f32 - first as f32 + x,
                    y,
                    cz as f32 - start as f32 + z,
                ]
            };
            let mut face = |p: [Point; 4], [u, v, w, h]: [f32; 4]| {
                if [0, 2]
                    .iter()
                    .any(|&axis| !(0.0..128.0).contains(&p.iter().map(|q| q[axis]).sum::<f32>()))
                {
                    return;
                }
                let (a, b, c, d) = (u + 0.25, v + 0.25, u + w - 0.25, v + h - 0.25);
                self.0
                    .entry(btx::MALL.into())
                    .or_default()
                    .push((p, [[a, d], [c, d], [c, b], [a, b]]));
            };
            // Each tier shares its edge with the diagonal return and terrace.
            for (r, half, base, levels) in [(9., 5., 0., 5), (8., 4., 15., 4), (6., 3., 27., 1)] {
                for n in 0..levels {
                    let y = base + n as f32 * 3.;
                    for (bottom, top, tex) in [(y, y + 2.6, glass), (y + 2.6, y + 3., trim)] {
                        for i in -2..2 {
                            let a = i as f32 * half / 2.;
                            let b = a + half / 2.;
                            face(
                                [
                                    point(a, bottom, r),
                                    point(b, bottom, r),
                                    point(b, top, r),
                                    point(a, top, r),
                                ],
                                tex,
                            );
                        }
                        face(
                            [
                                point(half, bottom, r),
                                point(r, bottom, half),
                                point(r, top, half),
                                point(half, top, r),
                            ],
                            tex,
                        );
                    }
                }
                let y = base + levels as f32 * 3.;
                // One eighth per triangle. Do not overlap the roof at the diagonals.
                for (a, b) in [((-half, r), (half, r)), ((half, r), (r, half))] {
                    face(
                        [
                            point(a.0, y, a.1),
                            point(b.0, y, b.1),
                            point(0., y, 0.),
                            point(0., y, 0.),
                        ],
                        roof,
                    );
                }
            }
            // Raised glass skylight with a brass rim.
            for (a, b) in [((-2., 4.), (2., 4.)), ((2., 4.), (4., 2.))] {
                let edge = |(x, z): (f32, f32), y: f32, k: f32| point(x * k, y, z * k);
                face(
                    [
                        edge(a, 30., 1.),
                        edge(b, 30., 1.),
                        edge(b, 30.5, 1.),
                        edge(a, 30.5, 1.),
                    ],
                    trim,
                );
                face(
                    [
                        edge(a, 30.5, 1.),
                        edge(b, 30.5, 1.),
                        edge(b, 31.75, 0.25),
                        edge(a, 31.75, 0.25),
                    ],
                    glass,
                );
                face(
                    [
                        edge(a, 31.75, 0.25),
                        edge(b, 31.75, 0.25),
                        point(0., 31.75, 0.),
                        point(0., 31.75, 0.),
                    ],
                    trim,
                );
            }
            // Recessed portal under a projecting marquee, built from the
            // same mullions and brass bands as the tower above.
            for (y, top, tex) in [
                (0., 3., glass),
                (3., 3.5, trim),
                (3.5, 6.5, glass),
                (6.5, 7., trim),
                (7., 10., glass),
                (10., 10.5, trim),
            ] {
                for (a, b) in [(-4., -1.5), (-1.5, 1.5), (1.5, 4.)] {
                    if y == 0. && a < 0. && b > 0. {
                        continue; // Leave the opening clear for the recessed doors.
                    }
                    face(
                        [
                            point(a, y, 16.),
                            point(b, y, 16.),
                            point(b, top, 16.),
                            point(a, top, 16.),
                        ],
                        tex,
                    );
                }
                for x in [-4., 4.] {
                    let (a, b) = if x < 0. { (9., 16.) } else { (16., 9.) };
                    face(
                        [
                            point(x, y, a),
                            point(x, y, b),
                            point(x, top, b),
                            point(x, top, a),
                        ],
                        tex,
                    );
                }
            }
            face(
                [
                    point(-4., 10.5, 16.),
                    point(4., 10.5, 16.),
                    point(4., 10.5, 9.),
                    point(-4., 10.5, 9.),
                ],
                roof,
            );
            // The door sits behind the facade. Wrap the reveals around
            // the two projecting metal jambs, with a raised sill below.
            let recess = 15.375;
            let front = 16.4375;
            let mut wall = |(a, za), (b, zb), material| {
                face(
                    [
                        point(a, 0., za),
                        point(b, 0., zb),
                        point(b, 3., zb),
                        point(a, 3., za),
                    ],
                    material,
                );
            };
            // The dark vestibule remains behind the moving glass.
            wall(
                (-1.5, recess - 0.125),
                (1.5, recess - 0.125),
                [16., 48., 16., 16.],
            );
            for (a, b, u, sign) in [(-1.5, 0., 32., -1), (0., 1.5, 48., 1)] {
                let p = [
                    point(a, 0., recess),
                    point(b, 0., recess),
                    point(b, 3., recess),
                    point(a, 3., recess),
                ];
                let [x, _, z] = point((a + b) * 0.5, 0., recess);
                if !(0.0..32.).contains(&x) || !(0.0..32.).contains(&z) {
                    continue;
                }
                let [x, _, z] = point(0., 0., 16.);
                let uv = [
                    [u + 0.25, 31.75],
                    [u + 15.75, 31.75],
                    [u + 15.75, 0.25],
                    [u + 0.25, 0.25],
                ];
                doors.push(DoorLeaf {
                    face: (p, uv),
                    center: [first as i32 + x as i32, start as i32 + z as i32],
                    direction: [1, 2, -1, -2][side] * sign,
                });
            }
            for sign in [-1., 1.] {
                let x = sign * 1.5;
                let outer = sign * 1.875;
                for (a, b, material) in [
                    ((x, recess - 0.125), (x, front), [16., 48., 16., 16.]),
                    ((x, front), (outer, front), [0., 48., 16., 16.]),
                    ((outer, front), (outer, 16.), [32., 48., 16., 16.]),
                ] {
                    if sign > 0. {
                        wall(a, b, material);
                    } else {
                        wall(b, a, material);
                    }
                }
            }
            face(
                [
                    point(-1.5, 0.0625, front),
                    point(1.5, 0.0625, front),
                    point(1.5, 0.0625, recess),
                    point(-1.5, 0.0625, recess),
                ],
                [48., 48., 16., 16.],
            );
            face(
                [
                    point(-1.5, 0., front),
                    point(1.5, 0., front),
                    point(1.5, 0.0625, front),
                    point(-1.5, 0.0625, front),
                ],
                [0., 38., 8., 2.],
            );
            let (y, top, z) = (3., 3.5, 17.);
            face(
                [
                    point(-3., y, z),
                    point(3., y, z),
                    point(3., top, z),
                    point(-3., top, z),
                ],
                trim,
            );
            face(
                [
                    point(-3., top, z),
                    point(3., top, z),
                    point(3., top, 16.),
                    point(-3., top, 16.),
                ],
                roof,
            );
            for x in [-3., 3.] {
                let (a, b) = if x < 0. { (16., z) } else { (z, 16.) };
                face(
                    [
                        point(x, y, a),
                        point(x, y, b),
                        point(x, top, b),
                        point(x, top, a),
                    ],
                    trim,
                );
            }
        }
        doors
    }
}
