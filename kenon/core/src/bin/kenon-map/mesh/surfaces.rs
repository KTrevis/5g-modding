use super::*;

impl Mesh {
    pub(super) fn quad(&mut self, material: &str, p: [Point; 4], w: f32, h: f32) {
        self.0
            .entry(material.into())
            .or_default()
            .push((p, [[0., h], [w, h], [w, 0.], [0., 0.]]));
    }

    pub(super) fn floor(&mut self, name: &str, x: f32, z: f32, y: f32, w: f32, h: f32) {
        self.quad(
            name,
            [[x, y, z + h], [x + w, y, z + h], [x + w, y, z], [x, y, z]],
            w * 16.,
            h * 16.,
        );
    }

    pub(super) fn room_backdrop(&mut self, [x, _, width, _]: [usize; 4], first: usize) {
        // The wide field camera can see 15 tiles past the player. Keep
        // coordinates below 48 to fit signed VTX_16 relative to (16,16).
        if x + width > first + 21 || x < first + 2 {
            self.floor(BACKDROP, -15., -15., -2., 62., 62.);
        } else {
            self.floor(BACKDROP, -12., -12., -2., 48., 48.);
        }
    }

    // Imported textures may clamp. Use one complete source image per cell,
    // cropping the UVs with the geometry at stair openings and wall insets.
    pub(super) fn surface_tile(
        &mut self,
        id: &str,
        info: &textures::Surface,
        [x, y, z]: Point,
        w: f32,
        h: f32,
    ) {
        debug_assert!(w <= 1. && h <= 1.);
        self.quad(
            id,
            [[x, y, z + h], [x + w, y, z + h], [x + w, y, z], [x, y, z]],
            w * info.width as f32,
            h * info.height as f32,
        );
    }
}
