use super::*;

impl Mesh {
    // hashi01a contains a post cap, a dark beam and a board with a nail at the left.
    fn timber(&mut self, points: [Point; 4], [u, v, w, h]: [f32; 4]) {
        self.0
            .entry("hashi01a".into())
            .or_default()
            .push((points, [[u, v + h], [u + w, v + h], [u + w, v], [u, v]]));
    }

    pub(super) fn bridge_deck(&mut self, row: &Row, x: usize, end: usize, z: f32) {
        let rail = |i| row.get(i).is_some_and(|c: &Cell| c.terrain() == Fence);
        let left = x as f32 - if rail(x.wrapping_sub(1)) { 0.5 } else { 0. };
        let right = end as f32 + if rail(end) { 0.5 } else { 0. };
        // A stock board spans at most four tiles including rail overhangs.
        // Measure from the real bank, not from the current block boundary.
        let mut bank = x;
        while bank > 0 && row[bank - 1].terrain() == BridgeTile {
            bank -= 1;
        }
        let origin = bank as f32 - if rail(bank.wrapping_sub(1)) { 0.5 } else { 0. };
        let mut far = end;
        while row.get(far).is_some_and(|c| c.terrain() == BridgeTile) {
            far += 1;
        }
        let limit = far as f32 + if rail(far) { 0.5 } else { 0. };
        let half = ((limit - origin) / 2.).min(2.);
        let y = 0.03125;
        let mut a = left;
        while a < right {
            let index = ((a - origin) / half).floor();
            let start = origin + index * half;
            // Nails sit at the outer end of each pair of boards. Past the 21
            // texels of the nailed end, the grain runs back on itself.
            let (nail, away) = if index as usize % 2 == 0 {
                (start, 1.)
            } else {
                (start + half, -1.)
            };
            let fold = nail + away * NAILED_END;
            let mut b = (start + half).min(right);
            if fold > a + 0.001 && fold < b - 0.001 {
                b = fold;
            }
            let grain = |x: f32| {
                let t = (x - nail).abs();
                11. + 16. * if t > NAILED_END { 2. * NAILED_END - t } else { t }
            };
            let (from, to) = (grain(a), grain(b));
            self.timber(
                [[a, y, z + 1.], [b, y, z + 1.], [b, y, z], [a, y, z]],
                [from, 0., to - from, 16.],
            );
            a = b;
        }
    }

    // Rotate the boards of a two-tile deck by 90 degrees.
    // Read the neighbouring row across chunk boundaries to keep nails outside.
    pub(super) fn bridge_ew(&mut self, rows: &[Row], x: usize, z: usize) {
        let south = z > 0 && rows[z - 1][x].terrain() == BridgeEw;
        let middle = south
            && rows
                .get(z + 1)
                .is_some_and(|row| row[x].terrain() == BridgeEw);
        let (u, w) = if middle {
            // The centre board of a wide pier has no nail on either end.
            (16., 16.)
        } else if south {
            (27., -16.)
        } else {
            (11., 16.)
        };
        let y = 0.03125;
        let (left, top) = (x as f32, z as f32);
        let (right, bottom) = (left + 1., top + 1.);
        self.timber(
            [
                [left, y, top],
                [left, y, bottom],
                [right, y, bottom],
                [right, y, top],
            ],
            [u, 0., w, 16.],
        );
    }

    pub(super) fn bridge_rail(&mut self, rows: &[Row], x: usize, z: usize) {
        let mid = x as f32 + 0.5;
        let back = z as f32;
        let front = back + 1.;
        let (l, r) = (mid - 0.09375, mid + 0.09375);
        let y = 11. / 16.;
        // The beam runs to the cell edge, at the same height as the bank fence.
        self.timber(
            [[l, y, front], [r, y, front], [r, y, back], [l, y, back]],
            [7., 0., 4., 16.],
        );
        for (a, b, c) in [(l, back, front), (r, front, back)] {
            self.timber(
                [[a, y - 0.1875, b], [a, y - 0.1875, c], [a, y, c], [a, y, b]],
                [11., 0., 16., 3.],
            );
        }
        let continues = |row: usize| rows.get(row).is_some_and(|r| bridge_side(r, x));
        let mut post = |start: f32| {
            let (l, r) = (mid - 0.125, mid + 0.125);
            let stop = start + 0.25;
            let corners = [[l, stop], [r, stop], [r, start], [l, start]];
            self.timber(corners.map(|[x, z]| [x, 0.875, z]), [0., 0., 6., 6.]);
            for i in 0..4 {
                let [a, b] = corners[i];
                let [c, d] = corners[(i + 1) % 4];
                self.timber(
                    [[a, 0., b], [c, 0., d], [c, 0.875, d], [a, 0.875, b]],
                    [6., 0., 5., 16.],
                );
            }
        };
        if z % 2 == 0 || !continues(z.wrapping_sub(1)) {
            post(back);
        }
        if !continues(z + 1) {
            post(front - 0.25);
        }
    }

    pub(super) fn fence(&mut self, [x, z]: [f32; 2], [u, v]: [f32; 2]) {
        // saku01a is sideways. Columns 7..11 form the crossbar, 11..15
        // the pointed tips. The cap must meet the bar, not float above them.
        let faces = self.0.entry("saku01a".into()).or_default();
        let width = (u - x).hypot(v - z);
        let (dx, dz) = if x == u { (-0.0625, 0.) } else { (0., 0.0625) };
        let rail = 11. / 16.;
        faces.push((
            [[x, 0., z], [u, 0., v], [u, 1., v], [x, 1., z]],
            [[0., 0.], [0., width * 32.], [16., width * 32.], [16., 0.]],
        ));
        // Only columns 27 and 28 contain the top of the rail.
        faces.push((
            [
                [x + dx, rail, z + dz],
                [u + dx, rail, v + dz],
                [u - dx, rail, v - dz],
                [x - dx, rail, z - dz],
            ],
            [[27., 0.], [27., width * 32.], [29., width * 32.], [29., 0.]],
        ));
    }
}
