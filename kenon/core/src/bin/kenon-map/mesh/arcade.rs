use super::*;

impl Mesh {
    // Inset the central carpet by a tile at each side of the main aisle.
    pub(super) fn casino_tile(&mut self, r: &Room, x: usize, z: usize, top: f32, h: f32) {
        let [left, back, w, depth] = r.bounds;
        let edge = (x - left).min(left + w - 1 - x);
        let patch = match edge {
            _ if z < back + 3 || z + 2 >= back + depth => 16.,
            0 | 5 => 16.,
            6 => 48.,
            _ => 32.,
        };
        let uv = self.floor_patch(
            btx::CASINO,
            [x as f32, top, 1., h],
            0.,
            [patch, 0., 16., 16. * h],
        );
        if edge == 6 && x >= left + w / 2 {
            uv.swap(0, 1);
            uv.swap(2, 3);
        }
    }

    fn arcade_panel(&mut self, p: [Point; 4], [u, v, w, h]: [f32; 4]) {
        self.0
            .entry(btx::ARCADE.into())
            .or_default()
            .push((p, [[u, v + h], [u + w, v + h], [u + w, v], [u, v]]));
    }

    pub(super) fn arcade_fixture(&mut self, fixture: &Arcade) {
        let [x, z, w, d] = fixture.bounds().map(|n| n as f32);
        if matches!(fixture, Arcade::Poster(_)) {
            // Keep the paper parallel to the wall, one depth step in front.
            let wall = z + 1. - WALL_INSET + 0.0625;
            self.arcade_panel(
                [
                    [x - 0.625, 0.625, wall],
                    [x + 1.625, 0.625, wall],
                    [x + 1.625, 3.125, wall],
                    [x - 0.625, 3.125, wall],
                ],
                [40., 0., 24., 24.],
            );
            return;
        }
        let slots = matches!(fixture, Arcade::Slots(_));
        let table = matches!(fixture, Arcade::Table(_));
        let height = if slots { 1.8 } else { 0.8 };
        let front = z + d;
        let back = z + 0.06;
        let side = [24., 0., 16., 32.];
        let fascia = [48., 32., 16., 16.];
        for (a, l, r) in [(x, back, front), (x + w, front, back)] {
            self.arcade_panel(
                [[a, 0., l], [a, 0., r], [a, height, r], [a, height, l]],
                if slots { side } else { fascia },
            );
        }
        self.arcade_panel(
            [
                [x + w, 0., back],
                [x, 0., back],
                [x, height, back],
                [x + w, height, back],
            ],
            side,
        );
        for i in 0..4 {
            let a = x + i as f32;
            let b = a + 1.;
            let face = |y, depth| [[a, 0., front], [b, 0., front], [b, y, depth], [a, y, depth]];
            if slots {
                let rim = front - 0.31;
                self.arcade_panel(face(0.55, front), [0., 23., 22., 9.]);
                self.floor_patch(btx::ARCADE, [a, rim, 1., 0.31], 0.55, [0., 56., 24., 8.]);
                // Split the sloped face at the reel strip to avoid overlapping polygons.
                let band = |v: f32| {
                    let t = (23. - v) / 23.;
                    (0.55 + (height - 0.55) * t, rim + (back + 0.38 - rim) * t)
                };
                let alternate = (i + x as usize / 4 + z as usize / 4) % 3 != 0;
                for (v, end) in [(0., 12.), (12., 20.), (20., 23.)] {
                    let (lo, near) = band(end);
                    let (hi, far) = band(v);
                    let patch = if v == 12. && alternate {
                        [24., 56., 19., 8.]
                    } else {
                        [0., v, 22., end - v]
                    };
                    self.arcade_panel(
                        [[a, lo, near], [b, lo, near], [b, hi, far], [a, hi, far]],
                        patch,
                    );
                }
                self.floor_patch(btx::ARCADE, [a, back, 1., 0.38], height, [24., 0., 16., 8.]);
            } else {
                self.arcade_panel(face(height, front), fascia);
                if !table {
                    self.floor_patch(
                        btx::ARCADE,
                        [a, back, 1., d - 0.06],
                        height,
                        [48., 48., 16., 16.],
                    );
                }
            }
        }
        if table {
            self.floor_patch(
                btx::ARCADE,
                [x, back, w, d - 0.06],
                height,
                [0., 32., 48., 24.],
            );
        }
    }
}

#[test]
fn casino_fixtures_leave_both_aisles_and_the_secret_exit_clear() {
    let source = include_str!("../../../../../../maps/plans/celadon-casino.json");
    let mut plan: Plan = serde_json::from_str(source).unwrap();
    plan.expand_room().unwrap();
    let blocked = plan.validate().unwrap();
    let mut m = Mesh::default();
    for fixture in &plan.room.as_ref().unwrap().arcade {
        m.arcade_fixture(fixture);
        let [x, z, w, h] = fixture.bounds();
        for row in z..z + h {
            assert!((x..x + w).all(|a| blocked[row * 32 + a]));
        }
    }
    assert!(blocked[3 * 32 + 9]);
    assert!((4..=8).all(|z| !blocked[z * 32 + 9]));
    for x in [7, 14] {
        assert!((6..=14).all(|z| !blocked[z * 32 + x]));
    }
    assert!((9..=15).all(|x| !blocked[6 * 32 + x]));
    assert!((15..=17).all(|x| !blocked[5 * 32 + x]));
    assert!(m.0[btx::ARCADE].iter().all(|face| face
        .1
        .iter()
        .flatten()
        .all(|v| (0.0..=64.0).contains(v))));
    for id in [btx::CASINO, btx::ARCADE] {
        btx::preview(id).unwrap();
    }
}
