use super::*;
use kenon_core::trees;

#[derive(Clone, Copy, Debug, PartialEq, Eq, Serialize, Deserialize)]
#[serde(rename_all = "snake_case")]
pub enum TreeKind {
    Green,
    Round,
    Fir,
    Amber,
    Blue,
    Floccesy,
}

impl TreeKind {
    pub(crate) fn layers(self) -> [&'static str; 3] {
        match self {
            Self::Green => trees::GREEN,
            Self::Round => trees::ROUND,
            Self::Fir => trees::FIR,
            Self::Amber => trees::AMBER,
            Self::Blue => trees::BLUE,
            Self::Floccesy => trees::FLOCCESY,
        }
    }
}

impl Plan {
    pub(super) fn dominant_tree(&self) -> TreeKind {
        self.trees.unwrap_or(TreeKind::Green)
    }
}

impl Mesh {
    pub(super) fn hedge(&mut self, rows: &[Row], x: usize, z: usize) {
        let joined = |x: usize, z: usize| {
            rows.get(z)
                .and_then(|row| row.get(x))
                .is_some_and(|t| t.terrain() == Hedge)
        };
        // Every tile sharing a vertex must compute the same bevel, even at a bend
        // or across a block boundary. Pull the crown towards the occupied cells.
        let crown = |[x, z]: [usize; 2]| {
            let west = x.wrapping_sub(1);
            let north = z.wrapping_sub(1);
            let [nw, ne, sw, se] = [
                joined(west, north),
                joined(x, north),
                joined(west, z),
                joined(x, z),
            ]
            .map(i32::from);
            let inset = |v: i32| v.signum() as f32 * 0.1875;
            [
                x as f32 + inset(ne + se - nw - sw),
                0.875,
                z as f32 + inset(sw + se - nw - ne),
            ]
        };
        let corners = [[x, z + 1], [x + 1, z + 1], [x + 1, z], [x, z]];
        let top = corners.map(crown);
        self.0
            .entry("ki02bx".into())
            .or_default()
            .push((top, [[8., 24.], [24., 24.], [24., 8.], [8., 8.]]));
        for (i, (dx, dz)) in [(0, 1), (1, 0), (0, -1), (-1, 0)].into_iter().enumerate() {
            if joined(x.wrapping_add_signed(dx), z.wrapping_add_signed(dz)) {
                continue;
            }
            let j = (i + 1) % 4;
            let [l, t] = corners[i].map(|v| v as f32);
            let [r, u] = corners[j].map(|v| v as f32);
            let edge = [[l, 0.625, t], [r, 0.625, u]];
            self.quad(
                "mori01a",
                [[l, 0., t], [r, 0., u], edge[1], edge[0]],
                16.,
                10.,
            );
            self.quad("mori01a", [edge[0], edge[1], top[j], top[i]], 16., 5.);
        }
    }

    // Continue the forest beyond the playable block, including the corners
    // visible when looking north. The northern approach owns its full width.
    pub(super) fn forest_edges(&mut self, kind: TreeKind) {
        for x in [-12., 32.] {
            self.floor("grass01ax", x, -10., 0., 12., 42.);
        }
        for z in (-8..24).step_by(2) {
            let west = if z < 0 { -2 } else { -1 };
            for offset in [0, 2, 4, 6] {
                let x = west - offset;
                self.plant(x as f32, z as f32, 2., kind);
                self.plant((30 - x) as f32, z as f32, 2., kind);
            }
        }
    }

    /// A run of one row, drawn from `corner`.
    pub(super) fn tall_grass(&mut self, x: usize, end: usize, z: usize, [left, top]: [f32; 2]) {
        // Route 1 layers leaf textures at three different heights.
        for (texture, y) in [("kusa_ec3", 0.125), ("kusa_ec2", 0.375), ("kusa_ec1", 0.5)] {
            if !wind::sways(texture) {
                self.floor(texture, left, top, y, (end - x) as f32, 1.);
                continue;
            }
            // Whole repeats of the picture tell the wind when each
            // patch moves. They do not show when it is still.
            for (from, to, repeats) in wind::runs(x, end, z) {
                self.floor(texture, left + (from - x) as f32, top, y, (to - from) as f32, 1.);
                for uv in &mut self.0.get_mut(texture).unwrap().last_mut().unwrap().1 {
                    uv[0] += repeats[0] as f32 * 16.;
                    uv[1] += repeats[1] as f32 * 16.;
                }
            }
        }
    }

    pub(super) fn tree(&mut self, x: f32, z: f32, width: f32) {
        self.plant(x, z, width, TreeKind::Green);
    }

    pub(super) fn plant(&mut self, x: f32, z: f32, width: f32, kind: TreeKind) {
        let [side, crown, top] = kind.layers();
        let depth = width.min(2.);
        let scale = if width == 1. { 0.3 } else { 1. };
        // Crossed vertical sheets and horizontal crowns, like ki02 on Route 1.
        for (mat, y) in [("ki02c", 0.0625), (crown, 1.375), (top, 2.90625)] {
            self.quad(
                mat,
                [
                    [x, y * scale, z + depth],
                    [x + width, y * scale, z + depth],
                    [x + width, y * scale, z],
                    [x, y * scale, z],
                ],
                32.,
                32.,
            );
        }
        self.quad(
            side,
            [
                [x, 0., z + depth / 2.],
                [x + width, 0., z + depth / 2.],
                [x + width, 3.5 * scale, z + depth / 2.],
                [x, 3.5 * scale, z + depth / 2.],
            ],
            32.,
            64.,
        );
        self.quad(
            side,
            [
                [x + width / 2., 0., z],
                [x + width / 2., 0., z + depth],
                [x + width / 2., 3.5 * scale, z + depth],
                [x + width / 2., 3.5 * scale, z],
            ],
            32.,
            64.,
        );
    }
}
