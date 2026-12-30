use super::*;

impl Mesh {
    fn arcade_panel(&mut self, p: [Point; 4], [u, v, w, h]: [f32; 4]) {
        self.0
            .entry(btx::ARCADE.into())
            .or_default()
            .push((p, [[u, v + h], [u + w, v + h], [u + w, v], [u, v]]));
    }

    pub(super) fn arcade_fixture(&mut self, fixture: &Arcade) {
        let [x, z, w, d] = fixture.bounds().map(|n| n as f32);
        if matches!(fixture, Arcade::Poster(_)) {
            // Use the print inside the transparent border of HeartGold's g_poster2.
            let wall = z + 1. - WALL_INSET + 0.0625;
            self.0.entry("hg_i_gamead".into()).or_default().push((
                [
                    [x - 0.25, 1.1, wall],
                    [x + 1.25, 1.1, wall],
                    [x + 1.25, 3.1, wall],
                    [x - 0.25, 3.1, wall],
                ],
                [[7., 26.], [25., 26.], [25., 6.], [7., 6.]],
            ));
            return;
        }
        // The native machine model spans all three banks. Slots only define
        // their separate collision rectangles, leaving both aisles open.
        if matches!(fixture, Arcade::Slots(_)) {
            return;
        }
        for col in 0..w as usize {
            let end = col == 0 || col + 1 == w as usize;
            let inset = if end { 0.28 } else { 0. };
            self.arcade_block(
                [x + col as f32, z - inset, 1., d],
                [0., 0.88],
                [16., 16.],
                [0., 16.],
            );
        }
        if matches!(fixture, Arcade::Cashier(_)) {
            self.arcade_block(
                [x + 0.25, z, 0.48, 0.38],
                [0.88, 1.33],
                [16., 16.],
                [16., 32.],
            );
            self.floor_patch(
                btx::ARCADE,
                [x + 2.5, z, 1.5, 1.],
                0.91,
                [32., 32., 16., 16.],
            );
        }
    }

    fn arcade_block(
        &mut self,
        [x, z, w, d]: [f32; 4],
        [base, h]: [f32; 2],
        [u, v]: [f32; 2],
        [s, t]: [f32; 2],
    ) {
        let corners = [(x, z + d), (x + w, z + d), (x + w, z), (x, z)];
        for (i, &(a, b)) in corners.iter().enumerate() {
            let (c, e) = corners[(i + 1) % 4];
            self.arcade_panel(
                [[a, base, b], [c, base, e], [c, h, e], [a, h, b]],
                [s, t, 16., 16.],
            );
        }
        self.floor_patch(btx::ARCADE, [x, z, w, d], h, [u, v, 16., 16.]);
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
    assert_eq!(m.0["hg_i_gamead"].len(), 1);
    assert!(plan
        .room
        .as_ref()
        .unwrap()
        .arcade
        .iter()
        .any(|f| matches!(f, Arcade::Poster([9, 3]))));
    assert_eq!(
        plan.props
            .iter()
            .filter(|p| p.model == 33575 && p.passable)
            .count(),
        24
    );
    assert!((2..20).all(|x| !blocked[13 * 32 + x]));
    assert!(blocked[3 * 32 + 9]);
    assert!((4..=8).all(|z| !blocked[z * 32 + 9]));
    for x in [8, 13] {
        assert!((6..=12).all(|z| !blocked[z * 32 + x]));
    }
    assert!((9..=15).all(|x| !blocked[6 * 32 + x]));
    assert!((15..=17).all(|x| !blocked[5 * 32 + x]));
    assert!(m.0[btx::ARCADE].iter().all(|face| face
        .1
        .iter()
        .flatten()
        .all(|v| (0.0..=64.0).contains(v))));
    for x in [5, 10, 15] {
        for z in 8..12 {
            assert!(blocked[z * 32 + x] && blocked[z * 32 + x + 1]);
            assert!(!blocked[z * 32 + x - 1] && !blocked[z * 32 + x + 2]);
        }
    }
    btx::preview(btx::ARCADE).unwrap();
}
