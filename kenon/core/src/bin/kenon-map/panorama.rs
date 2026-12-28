//! Cycling Road as seen from the bow of the S.S. Anne. The ship lies east of
//! Route 17, so the lane under the arches faces the player and north is on
//! the right. Every piece comes from HeartGold: the deck, rails, piers and
//! lamp posts of the route, its field arches and the Ecruteak sky.
use super::*;
use kenon_core::{g3d, nsbmd};
use nsbmd::{Triangle, Vertex};
use std::sync::OnceLock;

/// A code above the HGSS field numbers. The model never appears elsewhere.
pub const MODEL: u16 = 0xcf17;
/// Height of the sea around the bow, in tiles.
const SEA: f32 = -3.4;
/// Vermilion lies about as far from Route 17 as the route is long, across the
/// whole bay. The bridge therefore spans most of the view, low on the horizon.
/// Deck tiles covered by one route tile along the ground, and in height.
const SCALE: f32 = 0.75;
const RISE: f32 = 0.85;
/// The road stands higher than in HeartGold, so that a liner seems to fit
/// below. Three tiers of cliff.
const LIFT: f32 = 3. * TIER;
const TIER: f32 = 1.05;
/// The ship faces the route a little from the south.
const YAW: f32 = 0.2;
/// The whole crossing, from Route 16 to Route 18.
const ROWS: std::ops::Range<f32> = 12.0..128.;
const MIDDLE: f32 = 69.5;
/// Edge of the bridge nearest the ship: route column and distance.
const EDGE: f32 = 45.;
const NEAR: f32 = -84.;
/// The sea of the deck runs that far, to the foot of the sky (mesh.rs).
pub const HORIZON: f32 = -125.;
pub const SIDE: f32 = 110.;
const STERN: f32 = 20.;
/// Left end of the horizon, from where the flank turns towards the ship.
const WEST: f32 = -76.;
/// World units of a vertex unit. 16 units make a tile.
const UNIT: u16 = 256;

// Materials of the route block. The sea, islets and lane marks out of sight
// give up their slots.
const SKY: &str = "sea_on";
const HILLS: &str = "sea_un";
const BEAM: &str = "sea_line02";
const PILLAR: &str = "pond_line";
const LIGHTS: &str = "cl_bg08";
const CLIFF: &str = "wall01_d";
const FOREST: &str = "cl_bg06";

pub fn model() -> &'static [u8] {
    static DATA: OnceLock<Vec<u8>> = OnceLock::new();
    DATA.get_or_init(|| build().unwrap_or_else(|e| panic!("Cycling Road panorama: {e}")))
}

/// Tiles along and across the bridge to tiles around the centre of the deck.
fn turned(along: f32, y: f32, across: f32) -> [f32; 3] {
    let (sin, cos) = YAW.sin_cos();
    [along * cos + across * sin, y, NEAR - along * sin + across * cos]
}

/// Route tiles to tiles around the centre of the deck.
fn seen([x, y, z]: [f32; 3]) -> [f32; 3] {
    // The few piers of the route end under the road. Taller ones replace them.
    let y = y.max(-1.1);
    turned((MIDDLE - z) * SCALE, (y + 3.8) * RISE + SEA + LIFT, (x - EDGE) * SCALE)
}

fn away(slot: &str, t: &Triangle) -> bool {
    let [a, b, c] = [t[0].pos, t[1].pos, t[2].pos];
    let [u, v] = [b, c].map(|p| [p[0] - a[0], p[1] - a[1], p[2] - a[2]]);
    let normal = [
        u[1] * v[2] - u[2] * v[1],
        u[2] * v[0] - u[0] * v[2],
        u[0] * v[1] - u[1] * v[0],
    ];
    let size = normal.iter().map(|n| n * n).sum::<f32>().sqrt();
    // From the middle of the deck. Faces seen edge-on are thinner than a pixel,
    // and the tops of the posts are too small to show.
    let eye = [-a[0], 1. - a[1], 24. - a[2]];
    let far = eye.iter().map(|c| c * c).sum::<f32>().sqrt();
    let facing = normal.iter().zip(eye).map(|(n, e)| n * e).sum::<f32>();
    let top = normal[1] > 0.8 * size;
    let edge = [u, v, [b[0] - c[0], b[1] - c[1], b[2] - c[2]]]
        .iter().map(|e| e.iter().map(|c| c * c).sum::<f32>()).fold(0., f32::max).sqrt();
    size < 1e-6 || edge < 0.45 || facing < 0. || !top && facing < 0.22 * size * far
        || top && matches!(slot, PILLAR | "cl_stlp2" | "cl_bg09")
}

/// Columns of km_farlight, by the ground the lights hide on.
const COAST: usize = 0;
const WOOD: usize = 1;
const TOWN: usize = 2;
const DECK: usize = 3;

fn peak(x: f32, at: f32, width: f32, height: f32) -> f32 {
    height * (1. - ((x - at) / width).abs()).max(0.)
}

/// Position, texel and colour as the list stores them.
type Corner = ([i16; 3], [i16; 2], u32);

#[derive(Default)]
struct Scene(BTreeMap<&'static str, Vec<Triangle>>);

impl Scene {
    fn quad(&mut self, slot: &'static str, p: [[f32; 3]; 4], uv: [[f32; 2]; 4], color: [f32; 3]) {
        let v = |i: usize| Vertex { pos: p[i], uv: uv[i], color, normal: [0., 0., 1.] };
        self.0.entry(slot).or_default().extend([[v(0), v(1), v(2)], [v(0), v(2), v(3)]]);
    }

    /// An upright picture facing the ship. V runs down from the top.
    fn card(&mut self, slot: &'static str, [a, b]: [f32; 2], [low, high]: [f32; 2], z: f32,
        [u, v, w, h]: [f32; 4], color: [f32; 3]) {
        self.quad(slot, [[a, low, z], [b, low, z], [b, high, z], [a, high, z]],
            [[u, v + h], [u + w, v + h], [u + w, v], [u, v]], color);
    }

    fn sky(&mut self) {
        // One picture is 128 texels wide. Mirror every other one.
        const TEXELS: f32 = 3.2;
        const TOP: f32 = 3.6 + 98. / TEXELS;
        let wide = 128. / TEXELS;
        for i in -4..5 {
            let from = i as f32 * wide - 13.;
            let (a, b) = (from.max(WEST), (from + wide).min(SIDE));
            if a >= b {
                continue;
            }
            let u = |x: f32| {
                let u = (x - from) * TEXELS;
                if i % 2 == 0 { u } else { 128. - u }
            };
            self.card(SKY, [a, b], [3.6, TOP], HORIZON, [u(a), 2., u(b) - u(a), 98.], [1.; 3]);
        }
        // The panorama lightens in three bands down to the mountains.
        for (low, high, v) in [(1.8, 3.6, 13.), (0.4, 1.8, 17.), (SEA, 0.4, 20.)] {
            self.card(HILLS, [WEST, SIDE], [low, high], HORIZON, [28.5, v + 0.5, 0., 0.], [1.; 3]);
        }
        // Far mountains, then the low coast. The ridges step by one texel.
        let far = |x: f32| {
            -0.6 + 0.8 * (x * 0.11).sin() + 0.45 * (x * 0.29 + 1.).sin() + 0.2 * (x * 1.2).sin()
                + peak(x, -34., 24., 6.4).max(peak(x, -14., 17., 3.6)).max(peak(x, 40., 34., 4.8))
        };
        let near = |x: f32| -2.2 + 0.4 * (x * 0.09 + 2.).sin() + 0.25 * (x * 0.41).sin()
            + peak(x, 88., 70., 2.6).max(peak(x, -88., 50., 1.8));
        for (height, z, color) in [
            (&far as &dyn Fn(f32) -> f32, 0.3, [1., 1., 1.]),
            (&near, 0.6, [0.5, 0.74, 0.62]),
        ] {
            let step = 2. / TEXELS;
            let level = |i: i32| (height(i as f32 * step) * TEXELS).round() / TEXELS;
            let (start, end) = ((WEST / step) as i32, (SIDE / step) as i32);
            let mut from = start;
            for i in start..=end {
                if i == end || level(i) != level(from) {
                    self.card(HILLS, [from as f32 * step, i as f32 * step], [SEA, level(from)],
                        HORIZON + z, [10.5, 17.5, 0., 0.], color);
                    from = i;
                }
            }
        }
        // Towns on the coast. By day their windows keep the colour of the hill.
        for i in 0..60 {
            let n = i as f32;
            let x = -74. + n * 2.8 + 1.4 * (n * 7.3).sin();
            let y = SEA + 0.3 + (near(x) - SEA - 0.8).max(0.) * (0.5 + 0.5 * (n * 3.7).sin()) * 0.8;
            self.light([x, y, HORIZON + 0.9], 0.34, COAST);
        }
        // The battle camera looks to the left. Close that flank with the same
        // horizon and cut the corner, which would lie past the far clip. A
        // right flank would pass behind its eye for nothing.
        let corners = [[-SIDE, STERN], [-SIDE, -65.], [WEST, HORIZON]];
        for (i, pair) in corners.windows(2).enumerate() {
            let [[a, near], [b, far]] = [pair[0], pair[1]];
            let mut wall = |slot, [low, high]: [f32; 2], [u, v, w, h]: [f32; 4]| {
                self.quad(slot, [[a, low, near], [b, low, far], [b, high, far], [a, high, near]],
                    [[u, v + h], [u + w, v + h], [u + w, v], [u, v]], [1.; 3]);
            };
            wall(SKY, [3.6, TOP], [i as f32 * 256., 2., 256., 98.]);
            for (low, high, v) in [(1.8, 3.6, 13.), (0.4, 1.8, 17.), (SEA, 0.4, 20.)] {
                wall(HILLS, [low, high], [28.5, v + 0.5, 0., 0.]);
            }
        }
    }

    fn light(&mut self, [x, y, z]: [f32; 3], size: f32, glow: usize) {
        let u = glow as f32 * 8. + 4.;
        self.card(LIGHTS, [x, x + size], [y, y + size], z, [u, 2., 0., 0.], [1.; 3]);
    }

    /// A wooded headland: cliffs of the route, then rows of trees up the slope.
    fn land(&mut self, [a, b]: [f32; 2], z: f32, tiers: usize, rows: usize, inset: [f32; 2]) {
        const TREES: f32 = 1.9;
        let top = SEA + tiers as f32 * TIER;
        for i in 0..tiers {
            // Each tier stands a little behind the one below.
            let n = i as f32;
            let low = SEA + n * TIER;
            let [a, b] = [a + inset[0] * n * 0.4, b - inset[1] * n * 0.4];
            self.card(CLIFF, [a, b], [low, low + TIER], z - n * 0.5, [0., 0., (b - a) * 16., 16.], [1.; 3]);
        }
        for i in 0..rows {
            let n = i as f32;
            // The wood thins out towards the bridge.
            let run = 0.6 + n * (1. + n * 0.35);
            let [mut a, mut b] = [a + inset[0] * run, b - inset[1] * run];
            // The picture repeats a tree of 32 texels. Show whole trees at the
            // open end and let the other one, out of view, give way.
            const TREE: f32 = TREES * 32. / 41.;
            let trees = ((b - a) / TREE).floor();
            if inset[0] > 0. { b = a + trees * TREE } else { a = b - trees * TREE }
            let y = top - 0.25 + n * 0.7;
            let z = z - 1.2 - n;
            let shade = 0.82 + 0.18 * n / rows as f32;
            self.card(FOREST, [a, b], [y, y + TREES], z, [0., 16., trees * 32., 41.], [shade; 3]);
            for k in 0..((b - a) / 9.) as usize {
                let k = k as f32;
                self.light([a + 2. + k * 9. + 3. * (k * 2.3 + n).sin(), y + 0.7, z + 0.1], 0.3, WOOD);
            }
        }
    }

    fn shores(&mut self) {
        // Route 16 receives the north end, Route 18 the south end. Both decks
        // meet the land at the sixth tier.
        self.land([41., SIDE], -92., 6, 3, [1.2, 0.]);
        self.land([-SIDE, -42.], -80., 6, 3, [0., 1.2]);
        // The coast comes closer towards Celadon and Fuchsia.
        self.land([47., SIDE], -84., 2, 3, [1.6, 0.]);
        self.land([-SIDE, -47.], -74., 2, 3, [0., 1.6]);
    }

    /// The roofs of Celadon behind the wood of Route 16.
    fn town(&mut self) {
        for (i, (x, wide, high)) in [(57., 3., 6.6), (60.5, 2.2, 8.2), (63., 3.6, 7.2), (67.4, 2., 9.6), (70., 3., 7.8), (74., 2.4, 6.8)]
            .into_iter().enumerate() {
            let high = high + LIFT;
            let z = -106. - i as f32 * 0.1;
            self.card(HILLS, [x, x + wide], [SEA, SEA + high], z, [10.5, 17.5, 0., 0.], [[0.86, 0.9, 1.], [0.72, 0.8, 0.94]][i % 2]);
            for k in 0..4 {
                let k = k as f32;
                self.light([x + 0.4 + (k % 2.) * (wide - 1.1), SEA + high - 0.8 - (k / 2.).floor() * 0.8, z + 0.05], 0.36, TOWN);
            }
        }
    }

    /// Quads first, then the triangles left alone. The field loads the whole
    /// pack in its own heap, so vertices use the shortest command available.
    fn list(&self, slot: &str) -> Vec<u8> {
        let Some(triangles) = self.0.get(slot) else { return vec![0; 4] };
        let corner = |v: &Vertex| -> Corner {
            let [r, g, b] = v.color.map(|c| (c * 31.).round() as u32);
            let unit = 4096. * 16. / f32::from(UNIT);
            (v.pos.map(|c| (c * unit).round() as i16), v.uv.map(|t| (t * 16.).round() as i16), r | g << 5 | b << 10)
        };
        let mut left: Vec<[Corner; 3]> = triangles.iter().map(|t| [&t[0], &t[1], &t[2]].map(corner)).collect();
        let mut quads = Vec::new();
        let mut single = Vec::new();
        while let Some(t) = left.pop() {
            let found = left.iter().enumerate().rev().find_map(|(at, other)| {
                (0..3).find_map(|i| (0..3).find_map(|j| {
                    // The shared edge runs the other way in the neighbour.
                    let pair = t[i] == other[(j + 1) % 3] && t[(i + 1) % 3] == other[j];
                    let quad = [t[(i + 1) % 3], t[(i + 2) % 3], t[i], other[(j + 2) % 3]];
                    (pair && flat(&quad.map(|c| c.0))).then_some((at, quad))
                }))
            });
            match found {
                Some((at, quad)) => {
                    left.swap_remove(at);
                    quads.push(quad);
                }
                None => single.push(t),
            }
        }
        join(&mut quads, matches!(slot, "cl_bg09" | "cl_stlp2"));
        let mut stream: Vec<(u8, Vec<u8>)> = Vec::new();
        let (mut color, mut uv, mut last) = (None, None, None::<[i16; 3]>);
        let bytes = |v: &[i16]| v.iter().flat_map(|c| c.to_le_bytes()).collect::<Vec<_>>();
        for (kind, corners) in [(1u32, quads.concat()), (0, single.concat())] {
            if corners.is_empty() {
                continue;
            }
            stream.push((0x40, kind.to_le_bytes().to_vec()));
            for (p, st, tint) in corners {
                if color.replace(tint) != Some(tint) {
                    stream.push((0x20, tint.to_le_bytes().to_vec()));
                }
                if uv.replace(st) != Some(st) {
                    stream.push((0x22, bytes(&st)));
                }
                let same = |axis: usize| last.is_some_and(|l| l[axis] == p[axis]);
                stream.push(if same(2) {
                    (0x25, bytes(&p[..2]))
                } else if same(1) {
                    (0x26, bytes(&[p[0], p[2]]))
                } else if same(0) {
                    (0x27, bytes(&p[1..]))
                } else {
                    (0x23, bytes(&[p[0], p[1], p[2], 0]))
                });
                last = Some(p);
            }
            stream.push((0x41, vec![]));
        }
        let mut out = Vec::new();
        for group in stream.chunks(4) {
            let mut ops = [0; 4];
            for (op, (code, _)) in ops.iter_mut().zip(group) {
                *op = *code;
            }
            out.extend(ops);
            out.extend(group.iter().flat_map(|(_, args)| args));
        }
        out
    }
}

/// Merge quads that continue each other along a straight line. `plain` slots
/// show one flat colour from this far, so their texels need not line up.
fn join(quads: &mut Vec<[Corner; 4]>, plain: bool) {
    let sub = |a: [i16; 3], b: [i16; 3]| -> [f32; 3] { std::array::from_fn(|i| f32::from(a[i]) - f32::from(b[i])) };
    let len = |v: [f32; 3]| v.iter().map(|c| c * c).sum::<f32>().sqrt();
    // Where the edge a-b ends once it takes in the edge e-f.
    let extend = |a: Corner, b: Corner, e: Corner, f: Corner| -> Option<Corner> {
        let (u, v) = (sub(b.0, a.0), sub(f.0, e.0));
        let (m, n) = (len(u), len(v));
        let dot: f32 = u.iter().zip(v).map(|(x, y)| x * y).sum();
        if b.0 != e.0 || [a.2, b.2, e.2, f.2].iter().any(|c| *c != a.2) || dot < 0.9999 * m * n {
            return None;
        }
        let mut uv = b.1;
        for i in 0..2 {
            let run = f32::from(f.1[i]) - f32::from(e.1[i]);
            let want = (f32::from(b.1[i]) - f32::from(a.1[i])) * n / m;
            // Mirrored pictures repeat every 128 texels.
            let shift = (i32::from(b.1[i]) - i32::from(e.1[i])).rem_euclid(128 * 16);
            if !plain && ((run - want).abs() > 16. || shift > 16 && shift < 127 * 16) {
                return None;
            }
            let end = f32::from(b.1[i]) + if plain { 0. } else { run };
            if end.abs() > 32000. {
                return None;
            }
            uv[i] = end as i16;
        }
        Some((f.0, uv, f.2))
    };
    let mut at = 0;
    while at < quads.len() {
        let found = quads.iter().enumerate().skip(at + 1).find_map(|(k, r)| {
            (0..4).find_map(|i| (0..4).find_map(|j| {
                let q = |n: usize| quads[at][(i + n) % 4];
                let r = |n: usize| r[(j + n) % 4];
                let low = extend(q(0), q(1), r(0), r(1))?;
                let high = extend(q(3), q(2), r(3), r(2))?;
                Some((k, [q(0), low, high, q(3)]))
            }))
        });
        match found {
            Some((k, quad)) => {
                quads.swap_remove(k);
                quads[at] = quad;
            }
            None => at += 1,
        }
    }
}

/// Whether four corners make a convex quad on one plane.
fn flat(p: &[[i16; 3]; 4]) -> bool {
    let p = p.map(|v| v.map(f32::from));
    let cross = |a: [f32; 3], b: [f32; 3], c: [f32; 3]| {
        let u: [f32; 3] = std::array::from_fn(|i| b[i] - a[i]);
        let v: [f32; 3] = std::array::from_fn(|i| c[i] - b[i]);
        let n = [u[1] * v[2] - u[2] * v[1], u[2] * v[0] - u[0] * v[2], u[0] * v[1] - u[1] * v[0]];
        let size = n.iter().map(|x| x * x).sum::<f32>().sqrt().max(1e-6);
        n.map(|x| x / size)
    };
    let normals: [[f32; 3]; 4] = std::array::from_fn(|i| cross(p[i], p[(i + 1) % 4], p[(i + 2) % 4]));
    normals.iter().all(|n| n.iter().zip(normals[0]).map(|(a, b)| a * b).sum::<f32>() > 0.99)
}

fn build() -> Result<Vec<u8>> {
    let blocks = [
        (0., rom_asset!("scenario/models/hgss/cycling/176w.nsbmd"), rom_asset!("scenario/models/hgss/cycling/176e.nsbmd")),
        (1., rom_asset!("scenario/models/hgss/cycling/177w.nsbmd"), rom_asset!("scenario/models/hgss/cycling/177e.nsbmd")),
        (2., rom_asset!("scenario/models/hgss/cycling/178w.nsbmd"), rom_asset!("scenario/models/hgss/cycling/178e.nsbmd")),
        (3., rom_asset!("scenario/models/hgss/cycling/179w.nsbmd"), rom_asset!("scenario/models/hgss/cycling/179e.nsbmd")),
    ];
    let base = blocks[1].2;
    let slots = nsbmd::parse(base).ok_or("Missing route block")?;
    let slot_of = |name: &str| -> Option<&'static str> {
        ["cl_bg01", "cl_bg02", "cl_bg03", "cl_bg04", "cl_bg05",
            "cl_bg09", "cl_bg10", "cl_stlp1", "cl_stlp2"]
            .into_iter().find(|s| *s == name)
    };
    let mut scene = Scene::default();
    scene.sky();
    scene.shores();
    scene.town();
    let mut add = |slot: &'static str, triangles: &mut dyn Iterator<Item = Triangle>| {
        for mut t in triangles {
            for v in &mut t {
                v.pos = seen(v.pos);
                v.color = v.color.map(|c| c * 0.88);
            }
            if !away(slot, &t) {
                scene.0.entry(slot).or_default().push(t);
            }
        }
    };
    for (row, west, east) in blocks {
        for (data, center) in [(west, 16.), (east, 48.)] {
            let model = nsbmd::parse(data).ok_or("Missing route block")?;
            let unit = model.pos_scale / 16.;
            for draw in &model.draws {
                let name = model.materials[draw.material].texture.as_deref().unwrap_or_default();
                let Some(slot) = slot_of(name) else { continue };
                let node = model.nodes[draw.node];
                add(slot, &mut model.shapes[draw.shape].iter().filter_map(|t| {
                    let mut t = *t;
                    for v in &mut t {
                        let [x, y, z] = node.apply(v.pos).map(|c| c * unit);
                        v.pos = [x + center, y, z + row * 32. + 16.];
                    }
                    // Posts and studs are smaller than a texel from the deck.
                    let long = (0..3).any(|i| (t[i].pos[2] - t[(i + 1) % 3].pos[2]).abs() > 1.4);
                    if matches!(slot, "cl_bg02" | "cl_bg09") && !long {
                        return None;
                    }
                    ROWS.contains(&((t[0].pos[2] + t[1].pos[2] + t[2].pos[2]) / 3.)).then_some(t)
                }));
            }
        }
    }
    // The 26 arches stand every three rows from Z = 40.5 over the east lane.
    let field = rom_asset!("scenario/models/hgss/field/303.nsbmd");
    let arch = nsbmd::parse(field).ok_or("Missing arch")?;
    for z in (0..26).map(|i| 40.5 + 3. * i as f32).filter(|z| ROWS.contains(z)) {
        for draw in &arch.draws {
            let slot = match arch.materials[draw.material].texture.as_deref() {
                Some("cl_stbg2") => BEAM,
                Some("cl_stbg3") => PILLAR,
                _ => continue,
            };
            let node = arch.nodes[draw.node];
            add(slot, &mut arch.shapes[draw.shape].iter().map(|t| {
                let mut t = *t;
                for v in &mut t {
                    let [x, y, w] = node.apply(v.pos).map(|c| c * arch.pos_scale / 16.);
                    v.pos = [x + 41.5, y, w + z];
                }
                t
            }));
        }
    }
    // Tall piers down to the water, with a wide passage for ships in the
    // middle. The route only draws the few that stand beside its lanes.
    for z in [-48., -36., -24., -12., 12., 24., 36., 48.].map(|z| MIDDLE + z) {
        let [south, north] = [z + 1.1, z - 1.1].map(|z| (MIDDLE - z) * SCALE);
        let [low, high] = [SEA, SEA + 2.4 + LIFT];
        for across in [-0.4, -13. * SCALE] {
            scene.quad(PILLAR, [turned(south, low, across), turned(north, low, across), turned(north, high, across), turned(south, high, across)],
                [[2., 30.], [14., 30.], [14., 2.], [2., 2.]], [0.72, 0.76, 0.86]);
        }
    }

    // At eye level only the side of the road shows. One girder closes the
    // gaps between its slabs, from shore to shore.
    let ends = [ROWS.end + 0.5, ROWS.start - 0.5].map(|z| (MIDDLE - z) * SCALE);
    for (low, high, v, tint) in [(2.3, 2.95, [30., 18.], [0.7, 0.74, 0.84]), (2.95, 3.25, [6., 2.], [0.95, 0.97, 1.])] {
        let [low, high] = [low, high].map(|y| SEA + LIFT + y);
        let [a, b] = ends;
        scene.quad(BEAM, [turned(a, low, 0.15), turned(b, low, 0.15), turned(b, high, 0.15), turned(a, high, 0.15)],
            [[0., v[0]], [(b - a) * 16., v[0]], [(b - a) * 16., v[1]], [0., v[1]]], tint);
    }
    // The road lights, between the arches on the side of the bay.
    for z in (0..38).map(|i| ROWS.start + 2. + 3. * i as f32) {
        let [x, _, back] = turned((MIDDLE - z) * SCALE, 0., 0.2);
        scene.light([x - 0.17, SEA + 3.35 + LIFT, back], 0.34, DECK);
    }

    let mut lists = vec![vec![0; 4]; slots.shapes.len()];
    for draw in &slots.draws {
        let name = slots.materials[draw.material].texture.as_deref().unwrap_or_default();
        lists[draw.shape] = scene.list(name);
    }
    let mut file = nsbmd::replace_map_lists(base, &lists).ok_or("Cannot encode the bridge")?;
    let [_, palettes] = nsbmd::binding_ranges(&file).ok_or("Missing bridge palettes")?;
    btx::rebind(&mut file[palettes], |name| Ok(match name {
        "sea_f02_pl" => format!("{SKY}_pl"),
        "sea_un" | "pond_line" | "wall01_d" => format!("{name}_pl"),
        other => other.to_string(),
    }))?;
    let mut textures = btx::Pack::default();
    let mut import = |bytes: &[u8], wanted: &dyn Fn(&str) -> bool| -> Result<()> {
        let set = g3d::Tex0::parse(g3d::container_block(bytes, b"TEX0").ok_or("Missing textures")?)
            .ok_or("Invalid textures")?;
        for (i, t) in set.textures.iter().enumerate().filter(|(_, t)| wanted(&t.name)) {
            textures.texture(&set, i, &t.name)?;
            textures.palette(&set, set.palette_index(i).ok_or("Missing colours")?, &format!("{}_pl", t.name))?;
        }
        Ok(())
    };
    import(rom_asset!("scenario/models/hgss/cycling/route-17.nsbtx"),
        &|name| slot_of(name).is_some())?;
    import(rom_asset!("scenario/models/hgss/cycling/route-17.nsbtx"), &|name| matches!(name, "wall01_d" | "tree01_re"))?;
    import(field, &|name| matches!(name, "cl_stbg2" | "cl_stbg3"))?;
    import(nitro3d::prop(0xc000 + 19).ok_or("Missing HGSS sky")?, &|name| name == "sky_down")?;
    let sky = nitro3d::prop(0xc000 + 19).and_then(|data| g3d::container_block(data, b"TEX0")).and_then(g3d::Tex0::parse)
        .ok_or("Missing HGSS sky")?;
    let day = sky.textures.iter().position(|t| t.name == "sky_up1").ok_or("Missing HGSS sky")?;
    textures.starry(&sky, day, "km_sky")?;
    textures.generated("km_farlight")?;
    // Sea first: the sky takes over the name it leaves.
    for (old, name, size) in [(SKY, "km_sky", 128), (HILLS, "sky_down", 64), (BEAM, "cl_stbg2", 32), (PILLAR, "cl_stbg3", 32),
        (FOREST, "tree01_re", 64), (LIGHTS, "km_farlight", 64)] {
        let at = slots.materials.iter().position(|m| m.texture.as_deref() == Some(old)).ok_or("Missing slot")?;
        nsbmd::retarget_map_material(&mut file, at, old, name, size, size, true, true)
            .ok_or_else(|| format!("Cannot bind {name}"))?;
    }
    nsbmd::set_rigid_scale(&mut file, UNIT).ok_or("Cannot scale the panorama")?;
    // Join the model and its textures in one container.
    let mdl = g3d::container_block(&file, b"MDL0").ok_or("Missing model")?;
    let tex = textures.encode()?;
    let mut out = file[..16].to_vec();
    out[14..16].copy_from_slice(&2u16.to_le_bytes());
    out.extend(24u32.to_le_bytes());
    out.extend((24 + mdl.len() as u32).to_le_bytes());
    out.extend(mdl);
    out.extend(&tex[20..]);
    let size = out.len() as u32;
    out[8..12].copy_from_slice(&size.to_le_bytes());
    Ok(out)
}

#[test]
fn the_panorama_fits_the_field_heap() {
    let model = nsbmd::parse(model()).unwrap();
    assert_eq!(model.pos_scale, f32::from(UNIT));
    // The bow, its bridge and 112 smaller models share one field pack.
    assert!(self::model().len() < 72 * 1024, "{} bytes", self::model().len());
}
