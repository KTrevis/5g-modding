use super::*;
use crate::scenery::Surface;

impl Mesh {
    pub(super) fn margins(&mut self, plan: &Plan, index: usize) {
        let [bx, bz] = plan.block_origin(index, 0).map(|v| v as i32);
        for patch in &plan.scenery {
            let [x, z, w, h] = patch.bounds;
            // Each outer block owns its side and the adjacent corner, so
            // a rectangle crossing a block seam is emitted exactly once.
            let clip = |a: i32, len: i32, origin: i32, size: usize| {
                let lo = if origin == 0 { -14 } else { 0 };
                let hi = if origin + 32 == size as i32 { 46 } else { 32 };
                ((a - origin).max(lo), (a + len - origin).min(hi))
            };
            let (l, r) = clip(x, w, bx, plan.width());
            let (t, b) = clip(z, h, bz, plan.rows.len());
            if l >= r || t >= b {
                continue;
            }
            let [left, top, right, bottom] = [l, t, r, b].map(|n| n as f32);
            let width = right - left;
            let depth = bottom - top;
            match patch.terrain {
                Surface::Water => self.floor("sea_mizu1", left, top, WATER_LEVEL, width, depth),
                Surface::Grass | Surface::Forest => {
                    self.floor("grass01ax", left, top, 0., width, depth);
                    if patch.terrain == Surface::Forest {
                        for row in (t..b).step_by(2) {
                            for col in (l..r).step_by(2) {
                                self.plant(col as f32, row as f32, 2., plan.dominant_tree());
                            }
                        }
                    }
                }
                Surface::Cliff | Surface::UpperCliff => {
                    let height = if patch.terrain == Surface::UpperCliff {
                        3.75
                    } else {
                        1.875
                    };
                    self.floor(CLIFF_TOP, left, top, height, width, depth);
                    let corners = [[left, bottom], [right, bottom], [right, top], [left, top]];
                    // Only the four original edges need walls. A cut
                    // through a patch at a block boundary stays open.
                    let exposed = [b == z + h - bz, r == x + w - bx, t == z - bz, l == x - bx];
                    for (i, [u, v]) in corners.into_iter().enumerate() {
                        if !exposed[i] {
                            continue;
                        }
                        let [a, c] = corners[(i + 1) % 4];
                        self.quad(
                            CLIFF_FACE,
                            [[u, 0., v], [a, 0., c], [a, height, c], [u, height, v]],
                            16. * (a - u).hypot(c - v),
                            64. * height / 1.875,
                        );
                    }
                }
            }
        }
    }
}

#[test]
fn forest_is_split_across_blocks_without_duplicate_trees() {
    let mut plan = Plan::blank();
    plan.rows.resize(64, plan.rows[0].clone());
    plan.scenery.push(crate::scenery::Patch {
        bounds: [-4, 28, 4, 10],
        terrain: Surface::Forest,
    });
    for (index, trees) in [(0, 4), (1, 6)] {
        let mut mesh = Mesh::default();
        mesh.margins(&plan, index);
        assert_eq!(mesh.0["ki02c"].len(), trees);
        assert!(mesh.0.values().flatten().all(|(points, _)| points
            .iter()
            .all(|p| (-4.0..=0.0).contains(&p[0]) && (0.0..=32.0).contains(&p[2]))));
    }
}
