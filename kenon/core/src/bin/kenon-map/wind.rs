//! A slow breeze over the native tall grass. The field already slides the sea
//! by fractions of a texel. Kanto adds its two leaf layers to that animation,
//! so the grass sways without any step and keeps the game's own pictures.
use super::*;

pub const ARCHIVE: u16 = 69;
/// The first free member after the native animations.
pub const MEMBER: usize = 29;
// Material, reach in texels and lag in turns. The body follows the tips and
// the shade on the ground stays still.
const LAYERS: [(&str, f32, f32); 2] = [("kusa_ec1", 1.1, 0.), ("kusa_ec2", 0.55, 0.06)];
// Whole repeats of the picture, across and down, that carry a full swing. The
// second is larger because a slant also lifts the picture by their ratio.
const REPEATS: [f32; 2] = [4., 12.];

pub fn sways(texture: &str) -> bool {
    LAYERS.iter().any(|l| l.0 == texture)
}

/// The moment of the breeze a tile lives in, in radians. Neighbours in a row
/// stay close enough to hide their seam. Rows are free to differ.
fn phase(x: usize, z: usize) -> f32 {
    let [x, z] = [x as f32, z as f32];
    0.35 * x + 1.3 * z + 0.8 * (0.7 * x - 1.7 * z).sin() + 0.6 * (0.3 * x + 2.3 * z).sin()
}

/// Splits a row of grass into runs: first tile, end, and the whole repeats of
/// the picture to add to its coordinates. A picture already counts one more
/// repeat per tile, so a run lasts while that keeps up with the phase.
pub fn runs(x: usize, end: usize, z: usize) -> Vec<(usize, usize, [i32; 2])> {
    // A tile's middle is half a repeat further.
    let wanted = |x| {
        let (sin, cos) = phase(x, z).sin_cos();
        [cos * REPEATS[0] - 0.5, sin * REPEATS[1] - 0.5]
    };
    let mut out: Vec<(usize, usize, [i32; 2])> = Vec::new();
    for x in x..end {
        let [a, b] = wanted(x);
        if let Some((from, to, [across, down])) = out.last_mut() {
            let off = [
                ((*across + (x - *from) as i32) as f32 - a) / REPEATS[0],
                (*down as f32 - b) / REPEATS[1],
            ];
            if off[0].hypot(off[1]) < SLACK {
                *to = x + 1;
                continue;
            }
        }
        out.push((x, x + 1, [a.round() as i32, b.round() as i32]));
    }
    out
}
// How far a tile may stray from its own motion, in swings, to share a run.
const SLACK: f32 = 0.4;

/// Two motions a quarter turn apart. Mixed by the cosine and sine of a phase,
/// they give the same breeze at another moment: a sway and a quicker gust that
/// meet at a different time for each phase.
fn sway(turn: f32) -> [f32; 2] {
    let t = turn * std::f32::consts::TAU;
    let [(s2, c2), (s3, c3)] = [(2. * t).sin_cos(), (3. * t).sin_cos()];
    [0.7 * c2 + 0.3 * c3, 0.7 * s2 - 0.3 * s3]
}

/// The native sea animation with the grass layers added.
pub fn animation(native: &[u8]) -> Result<Vec<u8>> {
    let word = |i: usize| -> Result<usize> {
        let raw = native.get(i..i + 4).ok_or("Truncated texture animation")?;
        Ok(u32::from_le_bytes(raw.try_into()?) as usize)
    };
    let half = |i: usize| -> Result<usize> { Ok(word(i)? & 0xffff) };
    let block = word(16)?;
    // One animation: its dictionary entry follows an 8-byte header.
    let entry = block + 8 + half(block + 8 + 6)? + 4;
    let start = block + word(entry)?;
    let dict = start + 8;
    let (count, size) = (native[dict + 1] as usize, half(dict + 2)?);
    let table = dict + half(dict + 6)?;
    if &native[..4] != b"BTA0" || native[block + 8 + 1] != 1 || half(table)? != 40 {
        return Err("Unexpected texture animation".into());
    }
    let frames = half(start + 4)?;
    let names = table + half(table + 2)?;
    let grown = LAYERS.len() * (4 + 40 + 16);
    let mut keys = native[dict + size..].to_vec();
    keys.resize(keys.len().next_multiple_of(4), 0);
    let mut records = Vec::new();
    for i in 0..count {
        let name = std::str::from_utf8(&native[names + i * 16..][..16])?.trim_end_matches('\0');
        let mut rec = native[table + 4 + i * 40..][..40].to_vec();
        for track in rec.chunks_exact_mut(8) {
            // Constant tracks hold their value in place of an offset.
            if track[3] & 0x20 == 0 {
                let at = u32::from_le_bytes(track[4..].try_into()?) + grown as u32;
                track[4..].copy_from_slice(&at.to_le_bytes());
            }
        }
        records.push((name, rec));
    }
    let constant = 0x3000_0000 | frames as u32;
    for (name, reach, lag) in LAYERS {
        let at = (dict - start + size + grown + keys.len()) as u32;
        // In fractions of a 16-texel tile, 1/4096 each.
        let motion = |f: usize| sway(f as f32 / frames as f32 - lag).map(|v| v * reach / 16. * 4096.);
        // A slant slides a picture in proportion to the repeats down, a
        // stretch in proportion to the repeats across.
        for f in 0..frames {
            keys.extend(((motion(f)[1] / REPEATS[1]).round() as i16).to_le_bytes());
            keys.extend(4096i16.to_le_bytes());
        }
        for f in 0..frames {
            keys.extend((4096 + (motion(f)[0] / REPEATS[0]).round() as i16).to_le_bytes());
        }
        let track = [
            0x1000_0000 | frames as u32, at + frames as u32 * 4, // stretch
            constant, 0x1000,
            frames as u32, at, // slant
            constant, 0, // sideways
            constant, 0, // up and down
        ];
        records.push((name, track.map(u32::to_le_bytes).concat()));
    }
    keys.resize(keys.len().next_multiple_of(4), 0);
    let mut out = native[..dict].to_vec();
    out.extend(btx::dictionary(records, 40)?);
    if out.len() != dict + size + grown {
        return Err("Unexpected animation dictionary".into());
    }
    out.extend(keys);
    let total = out.len();
    out[8..12].copy_from_slice(&(total as u32).to_le_bytes());
    out[block + 4..block + 8].copy_from_slice(&((total - block) as u32).to_le_bytes());
    Ok(out)
}

#[cfg(test)]
mod tests {
    use super::*;
    use kenon_core::nsbmd::SrtAnim;

    // A tile's motion as [across, down] shares of a full swing.
    fn meadow(z: usize) -> Vec<[f32; 2]> {
        let mut out = Vec::new();
        for (from, to, [across, down]) in runs(0, 64, z) {
            assert_eq!(from, out.len());
            for i in 0..to - from {
                let across = (across + i as i32) as f32 + 0.5;
                out.push([across / REPEATS[0], (down as f32 + 0.5) / REPEATS[1]]);
            }
        }
        assert_eq!(out.len(), 64);
        out
    }

    #[test]
    fn a_meadow_sways_out_of_step_without_sharp_seams() {
        let rows: Vec<_> = (0..64).map(meadow).collect();
        let mut quarters = [0; 4];
        for tile in rows.iter().flatten() {
            let size = tile[0].hypot(tile[1]);
            assert!((0.5..1.5).contains(&size), "swing of {size}");
            quarters[(tile[0] > 0.) as usize * 2 + (tile[1] > 0.) as usize] += 1;
        }
        // Every part of the breeze is always somewhere in the meadow.
        assert!(quarters.iter().all(|n| *n > 64 * 64 / 6), "{quarters:?}");
        for row in &rows {
            for pair in row.windows(2) {
                let seam = (pair[0][0] - pair[1][0]).hypot(pair[0][1] - pair[1][1]);
                assert!(seam < 1.5, "seam of {seam}");
            }
        }
    }

    #[test]
    #[ignore = "requires locally extracted Black/White game data"]
    fn grass_sways_slowly_and_the_sea_keeps_its_course() -> Result<()> {
        let path = std::env::var_os("DATA")
            .map(PathBuf::from)
            .or_else(data_root::eidos_default)
            .unwrap();
        let b = Bridge::new(source::open(&path).1.unwrap());
        let native = b.member(Member { arc: ARCHIVE, index: 0 })?;
        let before = SrtAnim::parse(&native, 0).unwrap();
        let bytes = animation(&native)?;
        let after = SrtAnim::parse(&bytes, 0).unwrap();
        assert_eq!(before.frames, after.frames);
        let slot = |a: &SrtAnim, name: &str| a.names().iter().position(|n| *n == name).unwrap();
        for name in before.names() {
            for f in 0..before.frames {
                let [a, b] = [(&before, slot(&before, name)), (&after, slot(&after, name))]
                    .map(|(s, i)| s.at(i, f).matrix(32., 32.));
                assert_eq!(a, b, "{name} at {f}");
            }
        }
        for (name, reach, _) in LAYERS {
            let i = slot(&after, name);
            // Where the middle of a tile reads its picture, less its rest.
            let at = |f: u32, turn: f32| {
                let m = after.at(i, f % after.frames).matrix(16., 16.);
                let (sin, cos) = (turn * std::f32::consts::TAU).sin_cos();
                let [u, v] = [cos * REPEATS[0] * 16., sin * REPEATS[1] * 16.];
                [m[0] * u + m[2] * v + m[4] - u, m[1] * u + m[3] * v + m[5] - v]
            };
            for turn in [0., 0.125, 0.25, 0.5, 0.75] {
                for f in 0..after.frames {
                    let [[x, y], [next, _]] = [at(f, turn), at(f + 1, turn)];
                    assert!(x.abs() <= reach * 1.2, "{name} leans {x} at {f}");
                    assert!(y.abs() <= reach * 0.5, "{name} lifts {y} at {f}");
                    // A small fraction of a texel per frame, the loop included.
                    let step = (next - x).abs();
                    assert!(step < 0.1, "{name} jumps {step} at {f}");
                }
            }
            // The grass is never at rest everywhere at once.
            for f in 0..after.frames {
                let far = [0., 0.25].map(|t| at(f, t)[0].abs()).into_iter().fold(0., f32::max);
                assert!(far > reach * 0.1, "{name} rests at {f}");
            }
        }
        Ok(())
    }
}
