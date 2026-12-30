//! Small field interaction cues. The supporting furniture owns the collision.
use super::*;

impl Mesh {
    // Separate the two covers and striped page edges from the desk atlas.
    pub(super) fn books(&mut self, x: f32, y: f32, z: f32) {
        for (i, id) in BOOKS.into_iter().enumerate() {
            let offset = i as f32 * 0.125;
            let (l, b) = (x - 0.3125 + offset, z - 0.3125 - offset);
            let (r, f) = (l + 0.5, b + 0.75);
            let bottom = y + offset;
            let top = bottom + 0.125;
            self.floor_patch(id, [l, b, r - l, f - b], top, [0., 0., 9., 15.]);
            for ([a, c], [d, e]) in [
                ([l, f], [r, f]), ([r, f], [r, b]),
                ([r, b], [l, b]), ([l, b], [l, f]),
            ] {
                self.0.get_mut(id).unwrap().push((
                    [[a, bottom, c], [d, bottom, e], [d, top, e], [a, top, c]],
                    [[12., 1.], [12., 7.], [9., 7.], [9., 1.]],
                ));
            }
        }
    }

    pub(super) fn pokedex(&mut self, x: f32, z: f32) {
        // Keep the supplied sprite intact. Inset the UVs on the lid to thin
        // the outline, and let the case replace the sprite's bottom shadow.
        let top = 0.79;
        let left = x - 7. / 16.;
        let back = z - 5. / 16.;
        // Narrow the hinge at texture column 4 to half a field pixel.
        for [offset, width, u, du] in [
            [0., 2.75, 1.625, 2.375],
            [2.75, 0.5, 4., 1.],
            [3.25, 10.75, 5., 9.375],
        ] {
            self.floor_patch(
                btx::POKEDEX,
                [left + offset / 16., back, width / 16., 10. / 16.],
                top,
                [u, 2.625, du, 8.5],
            );
        }

        // Follow the stepped right edge around the protruding latch.
        let rim = [
            [0., 10.],
            [14., 10.],
            [14., 6.25],
            [12.5, 6.25],
            [12.5, 5.125],
            [12., 5.125],
            [12., 0.],
            [0., 0.],
        ];
        let faces = self.0.entry(btx::POKEDEX.into()).or_default();
        for i in 0..rim.len() {
            let at = |j: usize, y| {
                let [u, v] = rim[j % rim.len()];
                [left + u / 16., y, back + v / 16.]
            };
            // Wrap the sprite's red lower edge and thin shadow over the front.
            let uv = if i == 0 {
                [[8.5, 12.375], [8.5, 12.375], [8.5, 11.], [8.5, 11.]]
            } else {
                [[4.5, 7.5]; 4]
            };
            faces.push((
                [at(i, 0.59), at(i + 1, 0.59), at(i + 1, top), at(i, top)],
                uv,
            ));
        }
    }
}

#[test]
fn pokedex_rim_closes_under_the_lid() {
    let mut mesh = Mesh::default();
    mesh.pokedex(6.5, 2.5);
    let faces = &mesh.0[btx::POKEDEX];
    let top = faces[0].0[0][1];
    let sides = &faces[3..];
    assert!(sides.len() >= 4);
    for (i, (points, _)) in sides.iter().enumerate() {
        let next = &sides[(i + 1) % sides.len()].0;
        assert!(points[0][1] < top);
        assert_eq!(points[2][1], top);
        assert_eq!(points[1], next[0]);
        assert_eq!(points[2], next[3]);
    }
}
