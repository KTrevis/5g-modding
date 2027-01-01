use super::*;

impl Mesh {
    pub(super) fn spiral(&mut self, landing: Option<&Building>) -> usize {
        use std::f32::consts::PI;
        // Match flight_at in patch_ov021_field_camera.c, in tile units.
        let (cx, cz, side, radius, steps, rise) = match landing {
            None => (16., 16., 0., 6., 48, 9.),
            Some(p) => {
                let [left, row, _, _] = p.bounds;
                let side = if row >= 16 { 0. } else if left > 14 { 1. } else { -1. };
                (left as f32 - 0.5 - side * 7.5,
                 row as f32 + 0.5 - if side == 0. { 7.5 } else { 0. },
                 side, 7.5, 64, 10.)
            }
        };
        let sign = if side < 0. { -1. } else { 1. };
        let point = |i: usize, r: f32, h| {
            let a = side * PI / 2. + sign * i as f32 * PI / 32.;
            let t = if landing.is_some() { (i as f32 / 16.).min(1.) } else { 0. };
            [cx + (14.5 - cx) * t + r * a.sin(), h, cz + (13.5 - cz) * t + r * a.cos()]
        };
        let faces = self.0.entry(btx::GRAVES.into()).or_default();
        let tile = |u, v, w, h| [[u, v+h], [u+w, v+h], [u+w, v], [u, v]];
        let stone = tile(2., 0., 12., 4.);
        let dark = tile(2., 17., 12., 12.);
        let gold = tile(18., 0., 12., 4.);
        let width = if landing.is_some() { 0.92 } else { 1.5 };
        let (inner, outer) = (radius-width, radius+width);
        let height = |i: usize| rise * i as f32 / steps as f32;
        // Continue just beyond the warp so the last tread stays out of view.
        let drawn = if landing.is_some() { steps + 8 } else { steps };
        for i in 0..drawn {
            let y = height(i);
            let top = height(i+1);
            let panel = |r, low, high| [point(i, r, y+low), point(i+1, r, top+low),
                                       point(i+1, r, top+high), point(i, r, y+high)];
            faces.push(([point(i, outer, top), point(i+1, outer, top),
                         point(i+1, inner, top), point(i, inner, top)], stone));
            faces.push(([point(i, inner, y), point(i, outer, y),
                         point(i, outer, top), point(i, inner, top)], dark));
            faces.push((panel(outer, -0.5, 0.2), dark));
            faces.push((panel(outer, 0.7, 0.82), gold));
            if i % 2 == 0 {
                faces.push(([point(i, outer, y), point(i, outer-0.18, y),
                             point(i, outer-0.18, y+0.8), point(i, outer, y+0.8)], dark));
                faces.push((panel(outer-0.02, 0., 0.74), tile(1., 16., 3., 12.)));
            }
            if landing.is_some() {
                let mut inside = panel(inner, -0.5, 0.2);
                inside.reverse();
                faces.push((inside, dark));
                faces.push((panel(inner, 0.2, 0.32), gold));
            }
        }
        if landing.is_none() {
            for i in 0..64 {
                let column = |r, low, high| [point(i, r, low), point(i+1, r, low),
                                              point(i+1, r, high), point(i, r, high)];
                faces.push((column(inner, -20., 22.), dark));
                if i % 4 == 0 {
                    faces.push((column(inner+0.08, -20., 22.), tile(2., 3., 12., 9.)));
                    let y = height(i);
                    faces.push((column(inner+0.12, y+1.5, y+2.9), tile(16., 0., 16., 16.)));
                }
            }
        }
        if sign < 0. {
            for (points, _) in faces { points.reverse(); }
        }
        drawn
    }

    pub(super) fn grave(&mut self, [x, z]: [usize; 2], gold: bool) {
        let (x, z) = (x as f32, z as f32);
        let u = if gold { 16. } else { 0. };
        let mut face = |points, v: f32| {
            self.0.entry(btx::GRAVES.into()).or_default().push((
                points,
                [[u, v + 16.], [u + 16., v + 16.], [u + 16., v], [u, v]],
            ))
        };
        let ring = |d: f32, y| {
            [
                [x + d, y, z + 0.8 - d],
                [x + 1. - d, y, z + 0.8 - d],
                [x + 1. - d, y, z + 0.2 + d],
                [x + d, y, z + 0.2 + d],
            ]
        };
        let bottom = ring(0.06, 0.);
        let top = ring(0.14, 0.875);
        for i in 0..4 {
            let j = (i + 1) % 4;
            face(
                [bottom[i], bottom[j], top[j], top[i]],
                if i == 0 { 0. } else { 16. },
            );
        }
        face(top, 32.);
    }

    // Join neighbouring sections of a recessed back wall, facing the room.
    pub(super) fn lift_frame(&mut self, x: f32, z: f32) -> Result<()> {
        let source = rom_asset!("assets/models/hgss/silph/303.nsbmd");
        let model = nsbmd::parse(source).ok_or("Invalid lobby model")?;
        let draw = model.draws.iter()
            .find(|d| model.materials[d.material].texture.as_deref() == Some("ele_ent"))
            .ok_or("Missing elevator entrance")?;
        let faces = self.0.entry(btx::LIFT_FRAME.into()).or_default();
        for tri in &model.shapes[draw.shape] {
            let verts = [tri[0], tri[1], tri[2], tri[2]];
            // Original entry is centred at x=3.5, z=2.5 on the upper gallery.
            let points = verts.map(|v| [
                x + v.pos[0] * 4. + 12.5,
                v.pos[1] * 4. - 1.8125,
                z + v.pos[2] * 4. + 13.5,
            ]);
            let offset = if tri[0].uv[1] < 0. { 32. } else { 0. };
            faces.push((points, verts.map(|v| [v.uv[0], v.uv[1] + offset])));
        }
        let front = z + 0.0625;
        self.quad(BACKDROP, [
            [x - 0.875, 0., front], [x + 0.875, 0., front],
            [x + 0.875, 1.8125, front], [x - 0.875, 1.8125, front],
        ], 16., 16.);
        Ok(())
    }

    /// Local u follows the wall. Positive depth faces the room.
    pub(super) fn gate_passage(&mut self, [x, z]: [f32; 2], [dx, dz]: [f32; 2], width: f32) {
        let [wood, trim, cap] = GATE_FRAME;
        let p = |u: f32, h: f32, d: f32| [x + dx * u - dz * d, h, z + dz * u + dx * d];
        let (left, right, top) = (0.25, width - 0.25, 2.5);
        let face = |a, b, low, high, d| [p(a, low, d), p(b, low, d), p(b, high, d), p(a, high, d)];
        self.quad(BACKDROP, face(left, right, 0., top, -0.75), 8., 8.);
        // A raised sill makes the opening readable even when the camera looks along the wall.
        self.quad(cap, [p(left, 0.04, 0.375), p(right, 0.04, 0.375),
            p(right, 0.04, -0.75), p(left, 0.04, -0.75)], 32., 18.);
        for (a, b, inner, outer) in [(0., left, left, 0.), (right, width, right, width)] {
            self.quad(trim, face(a, b, 0., top, 0.125), 8., 16.);
            let side = |u, near, far| [p(u, 0., near), p(u, 0., far), p(u, top, far), p(u, top, near)];
            let (near, far) = if a == 0. { (0.125, -0.75) } else { (-0.75, 0.125) };
            self.quad(wood, side(inner, near, far), 16., 16.);
            let (start, end) = if a == 0. { (0., 0.125) } else { (0.125, 0.) };
            self.quad(wood, side(outer, start, end), 2., 16.);
            // Hide the outside of the recess against the black room surround.
            self.quad(BACKDROP, side(outer, far.min(0.), near.min(0.)), 8., 8.);
        }
        self.quad(BACKDROP, [p(0., top, 0.), p(width, top, 0.),
            p(width, top, -0.75), p(0., top, -0.75)], 8., 8.);
        self.quad(wood, face(0., width, top, 3.25, 0.), 16., 16.);
        self.quad(cap, face(0., width, top, top + 0.25, 0.1875), 32., 4.);
        self.quad(wood, [p(0., top, -0.75), p(width, top, -0.75), p(width, top, 0.1875), p(0., top, 0.1875)], 16., 16.);
        self.quad(cap, [p(0., top + 0.25, 0.1875), p(width, top + 0.25, 0.1875),
            p(width, top + 0.25, 0.), p(0., top + 0.25, 0.)], 32., 3.);
    }

    /// The dark opening behind a leaf on a side wall, one tile along `[dx, dz]`.
    pub(super) fn doorway(&mut self, [x, z]: [f32; 2], [dx, dz]: [f32; 2]) {
        let [left, right, top] = CABIN_OPENING;
        let point = |u: f32, h: f32| [x + dx * u, h, z + dz * u];
        self.quad(
            BACKDROP,
            [point(left, 0.), point(right, 0.), point(right, top), point(left, top)],
            12.,
            12.,
        );
    }

    /// Black's wooden frame around a cabin door, one tile along `[dx, dz]`.
    pub(super) fn door_frame(&mut self, [x, z]: [f32; 2], [dx, dz]: [f32; 2]) {
        let faces = DOOR_FRAME_FACES.map(|face| {
            let points = face.map(|[u, h, d, _, _]| [x + dx * u - dz * d, h, z + dz * u + dx * d]);
            (points, face.map(|[_, _, _, s, t]| [s, t]))
        });
        self.0.entry(DOOR_FRAME.into()).or_default().extend(faces);
    }

    /// Low posts on both sides of a notch: the cabin door's frame, cut like the
    /// near walls of a room so that it does not hide the player.
    pub(super) fn notch_posts(&mut self, x: f32, z: f32) {
        let faces = self.0.entry(DOOR_FRAME.into()).or_default();
        for [a, b] in [[-0.5, CABIN_OPENING[0]], [CABIN_OPENING[1], 1.5]] {
            let (a, b, far, top) = (x + a, x + b, z + NOTCH_DEPTH, NOTCH_POST);
            let low = 31.125 - top * 16.;
            faces.extend([
                (
                    [[a, top, far], [b, top, far], [b, top, z], [a, top, z]],
                    [[23.3125, 23.], [20.3125, 23.], [20.3125, 15.], [23.3125, 15.]],
                ),
                (
                    [[a, 0., far], [b, 0., far], [b, top, far], [a, top, far]],
                    [[16.5625, 31.125], [22.5625, 31.125], [22.5625, low], [16.5625, low]],
                ),
                (
                    [[b, 0., far], [b, 0., z], [b, top, z], [b, top, far]],
                    [[17.5, 31.125], [22.5, 31.125], [22.5, low], [17.5, low]],
                ),
                (
                    [[a, 0., z], [a, 0., far], [a, top, far], [a, top, z]],
                    [[17.5, 31.125], [22.5, 31.125], [22.5, low], [17.5, low]],
                ),
            ]);
        }
    }

    /// One tile of back wall. A door leaves a hole over the dark backdrop, so
    /// the player walks into it instead of through a surface.
    pub(super) fn back_wall(&mut self, material: &str, [x, z]: [f32; 2], opening: Option<[f32; 3]>) {
        let Some([left, right, top]) = opening else {
            return self.wall_panel(material, [x, z], [x + 1., z]);
        };
        let (left, right) = (left.clamp(x, x + 1.), right.clamp(x, x + 1.));
        for [a, b, low] in [[x, left, 0.], [left, right, top], [right, x + 1., 0.]] {
            if a < b {
                let points = [[a, low, z], [b, low, z], [b, 3.25, z], [a, 3.25, z]];
                let uv = points.map(|[u, h, _]| [(u - x) * 16., (1. - h / 3.25) * 32.]);
                self.0.entry(material.into()).or_default().push((points, uv));
            }
        }
    }

    pub(super) fn wall_step(&mut self, material: &str, x: f32, from: usize, to: usize) {
        for row in from.min(to)..from.max(to) {
            let z = row as f32 - WALL_INSET;
            let (a, b) = if from < to { (z, z + 1.) } else { (z + 1., z) };
            self.wall_panel(material, [x, a], [x, b]);
        }
    }

    pub(super) fn wall_panel(&mut self, material: &str, [x, z]: [f32; 2], [u, v]: [f32; 2]) {
        let points = [[x, 0., z], [u, 0., v], [u, 3.25, v], [x, 3.25, z]];
        if material == btx::POOL {
            self.pool_quad(points, [0., 32., 16., 32.]);
        } else {
            self.quad(material, points, 16., 32.);
        }
    }

    // Use the same union of rectangles for collisions and visible edges.
    pub(super) fn partition(&mut self, p: &Partitions, x: f32, z: f32, neighbours: [bool; 4], south_corners: [bool; 2]) {
        let [north, east, south, west] = neighbours;
        if p.railings {
            let (left, right) = (x + 0.4375, x + 0.5625);
            self.floor(&p.cap, left, z, 0.75, right - left, 1.);
            for (a, b) in [(left, z), (right, z + 1.)] {
                let end = if a == left { z + 1. } else { z };
                self.quad(&p.side, [[a, 0., b], [a, 0., end], [a, 0.75, end], [a, 0.75, b]], 16., 32.);
            }
            for (joined, a, b, end) in [(north, right, left, z), (south, left, right, z + 1.)] {
                if !joined {
                    self.quad(&p.trim, [[a, 0., end], [b, 0., end], [b, 0.75, end], [a, 0.75, end]], 2., 12.);
                }
            }
            return;
        }
        // Leave clearance for field sprites in the row facing the wall.
        let setback = p.south_setback();
        let depth = if south { 1. } else { 1. - setback };
        let end = z + depth;
        let edge = |joined| if joined { 0. } else { 0.0625 };
        let (left, right) = (x + edge(west), x + 1. - edge(east));
        let (back, front) = (z + edge(north), end - edge(south));
        let height = if p.tall || (p.pillars && !neighbours.contains(&true)) {
            2.
        } else {
            1.
        };
        self.floor(&p.trim, x, z, height, 1., depth);
        // Sample inside the slab so its bevel does not repeat at each join.
        let y = height + 0.03125;
        self.0.entry(p.cap.clone()).or_default().push((
            [
                [left, y, front],
                [right, y, front],
                [right, y, back],
                [left, y, back],
            ],
            [[3., 13.], [13., 13.], [13., 3.], [3., 3.]],
        ));
        // At an inside corner part of the adjoining side
        // becomes visible where the neighbouring facade steps back.
        let [se, sw] = south_corners;
        let side_start = |joined| if joined { z + 1. - setback } else { z };
        for (joined, [a, b], [c, d]) in [
            (south, [x, end], [x + 1., end]),
            (east && (setback == 0. || !south || se), [x + 1., end], [x + 1., side_start(east)]),
            (north, [x + 1., z], [x, z]),
            (west && (setback == 0. || !south || sw), [x, side_start(west)], [x, end]),
        ] {
            if joined {
                continue;
            }
            for (mat, low, high) in [
                (&p.side, 0., height - 0.25),
                (&p.trim, height - 0.25, height),
            ] {
                self.quad(
                    mat,
                    [[a, low, b], [c, low, d], [c, high, d], [a, high, b]],
                    16.,
                    (high - low) * 16.,
                );
            }
        }
    }

    // Octagonal contours keep the ledge continuous around the clipped corners.
    pub(super) fn cave(&mut self, x: f32, z: f32) {
        let contour = |inset: f32, y: f32, cut: f32| {
            let (l, r) = (x + inset, x + 8. - inset);
            let (n, s) = (z + inset, z + 6. - inset);
            [
                [l + cut, y, s],
                [r - cut, y, s],
                [r, y, s - cut],
                [r, y, n + cut],
                [r - cut, y, n],
                [l + cut, y, n],
                [l, y, n + cut],
                [l, y, s - cut],
            ]
        };
        let base = contour(0., 0., 0.5);
        let ledge = contour(0.375, 1.875, 0.375);
        let upper = contour(1.125, 1.875, 0.375);
        let summit = contour(1.5, 3.125, 0.375);
        for (lower, higher, material, height, start) in [
            (base, ledge, "yamagake01", 32., 1),
            (ledge, upper, "gake_futa", 12., 0),
            (upper, summit, "yamagake01", 24., 0),
        ] {
            for i in start..8 {
                let j = (i + 1) % 8;
                let [a, b] = [lower[i], lower[j]];
                let width = (b[0] - a[0]).hypot(b[2] - a[2]);
                self.quad(material, [a, b, higher[j], higher[i]], width * 16., height);
            }
        }

        // Leave the opening in the south wall and recess the shadow behind it.
        // Lift the threshold above the grass plane to avoid depth fighting.
        let left = [x + 3.875, 0.03125, z + 6.];
        let right = [x + 5.125, 0.03125, z + 6.];
        let lintel_l = [x + 3.875, 1.875, z + 5.625];
        let lintel_r = [x + 5.125, 1.875, z + 5.625];
        self.quad("yamagake01", [base[0], left, lintel_l, ledge[0]], 54., 32.);
        self.quad("yamagake01", [right, base[1], ledge[1], lintel_r], 38., 32.);
        let mouth = [
            left,
            right,
            [x + 5.125, 1.25, z + 5.75],
            [x + 4.875, 1.625, z + 5.675],
            [x + 4.125, 1.625, z + 5.675],
            [x + 3.875, 1.25, z + 5.75],
        ];
        let arch_l = [x + 4.125, 1.875, z + 5.625];
        let arch_r = [x + 4.875, 1.875, z + 5.625];
        self.quad(
            "yamagake01",
            [mouth[5], mouth[4], arch_l, lintel_l],
            4.,
            10.,
        );
        self.quad("yamagake01", [mouth[4], mouth[3], arch_r, arch_l], 12., 4.);
        self.quad(
            "yamagake01",
            [mouth[3], mouth[2], lintel_r, arch_r],
            4.,
            10.,
        );
        self.floor("gake01a2", x + 3.875, z + 5.8125, 0.0625, 1.25, 0.1875);
        let back = mouth.map(|[u, y, _]| [u, y, z + 5.25]);
        for i in 0..6 {
            let j = (i + 1) % 6;
            self.quad(BACKDROP, [mouth[i], mouth[j], back[j], back[i]], 16., 12.);
        }
        self.quad(BACKDROP, [back[0], back[1], back[2], back[5]], 16., 16.);
        self.quad(BACKDROP, [back[5], back[2], back[3], back[4]], 16., 16.);

        self.floor("gake_futa", x + 1.5, z + 1.875, 3.125, 5., 2.25);
        for [a, b, c, d] in [[0, 1, 2, 7], [6, 3, 4, 5]] {
            self.quad(
                "gake_futa",
                [summit[a], summit[b], summit[c], summit[d]],
                80.,
                6.,
            );
        }
    }

    pub(super) fn pipe(&mut self, [left, right, row]: [usize; 3]) {
        let (l, r, z) = (left as f32 + 0.5, right as f32 + 0.5, row as f32);
        // Taper the collars into the tube. Both ends terminate inside the machines.
        let profile = [
            (l, 0.31),
            (l + 1., 0.31),
            (l + 1.0625, 0.375),
            (l + 1.25, 0.375),
            (l + 1.3125, 0.25),
            (r - 1.3125, 0.25),
            (r - 1.25, 0.375),
            (r - 1.0625, 0.375),
            (r - 1., 0.31),
            (r, 0.31),
        ];
        for i in 0..8 {
            let point = |(x, radius): (f32, f32), side: usize| {
                let angle = (side as f32 - 2.) * std::f32::consts::FRAC_PI_4;
                [x, 2.25 + radius * angle.sin(), z + radius * angle.cos()]
            };
            let v = (i * 2) as f32;
            for (j, pair) in profile.windows(2).enumerate() {
                let u = if j == 4 { 0. } else { 16. };
                self.0.entry(btx::PIPE.into()).or_default().push((
                    [
                        point(pair[0], i),
                        point(pair[1], i),
                        point(pair[1], i + 1),
                        point(pair[0], i + 1),
                    ],
                    [[u, v], [u + 16., v], [u + 16., v + 2.], [u, v + 2.]],
                ));
            }
        }
    }
}
