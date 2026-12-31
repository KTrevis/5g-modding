use super::*;

// Pack four GX commands before their arguments. The template's position
// scale is 64 world units, so one tile is 1024 in VTX_16 fixed point.
pub(super) fn display_list(faces: &[Face]) -> Vec<u8> {
    encode_faces(faces, false, "")
}

pub(super) fn encode_faces(faces: &[Face], compact: bool, material: &str) -> Vec<u8> {
    encode_terrain(faces, compact, material, None)
}

pub(super) fn encode_terrain(faces: &[Face], compact: bool, material: &str, palette: Option<CavePalette>) -> Vec<u8> {
    // GX COLOR bakes the shade into these surfaces. Other materials keep
    // the native lighting, including the walkable gravel and sand.
    let color = match palette {
        _ if material == PIT_WALL => Some(14 * 0x421),
        _ if material == DOOR_FRAME => Some(19 * 0x421),
        _ if matches!(material, btx::ICE | btx::FROST | btx::ICE_SAND) => Some(0x7f9b),
        Some(p @ CavePalette::DarkSlate) if material == p.materials()[1] => Some(19 * 0x421),
        Some(p @ CavePalette::DarkSlate) if material == p.materials()[2] => Some(24 * 0x421),
        _ => None,
    };
    if compact {
        return pack_terrain(faces, color);
    }
    let color = color.map_or([0x2140, 511 << 10], |c| [0x2040, c]);
    champion::quads(color, faces)
}

// Shortest lossless list for the same quads. Neighbours sharing an edge and
// its UVs are chained into quad strips. VTX_10 covers the 1/16-tile grid. Off
// the grid, a vertex sharing an axis with the previous one keeps it with
// VTX_XY, VTX_XZ or VTX_YZ, and a close one uses VTX_DIFF. An unchanged TEXCOORD stays in effect.
pub(super) fn pack_terrain(faces: &[Face], color: Option<u32>) -> Vec<u8> {
    type Corner = ([u32; 3], u32);
    let quads: Vec<[Corner; 4]> = faces
        .iter()
        .map(|(points, uv)| {
            std::array::from_fn(|k| {
                (vtx16(points[k]), half_words(uv[k][0] * 16., uv[k][1] * 16.))
            })
        })
        .collect();
    // A strip may split a quad along its other diagonal. Keep the turned
    // corners of a path, whose texture folds along the first one, on their own.
    let folded = |(points, uv): &Face| {
        let gap = |v: [f32; 4]| (v[0] - v[1] + v[2] - v[3]).abs() > 0.01;
        (0..2).any(|n| gap(std::array::from_fn(|k| uv[k][n])))
            && !(0..3).any(|n| gap(std::array::from_fn(|k| points[k][n])))
    };
    let folded: Vec<bool> = faces.iter().map(folded).collect();
    let mut edges: BTreeMap<[Corner; 2], Vec<(usize, usize)>> = BTreeMap::new();
    for (i, quad) in quads.iter().enumerate().filter(|(i, _)| !folded[*i]) {
        for k in 0..4 {
            edges.entry([quad[k], quad[(k + 1) % 4]]).or_default().push((i, k));
        }
    }
    // Leave a quad by the side opposite its entry. The winding is preserved.
    let follow = |used: &[bool], first: usize, side: usize| {
        let mut chain = vec![(first, side)];
        loop {
            let (i, k) = chain[chain.len() - 1];
            let (a, b) = (quads[i][(k + 2) % 4], quads[i][(k + 3) % 4]);
            let next = edges.get(&[b, a]).into_iter().flatten().find(|(j, _)| {
                !used[*j] && !chain.iter().any(|(seen, _)| seen == j)
            });
            match next {
                Some(&next) => chain.push(next),
                None => return chain,
            }
        }
    };
    let mut used = vec![false; quads.len()];
    let (mut strips, mut single) = (Vec::new(), Vec::new());
    for i in 0..quads.len() {
        if used[i] || folded[i] {
            continue;
        }
        // Walk back to the start of the row, then forward from there.
        let chain = [0, 1]
            .map(|side| {
                let &(start, entry) = follow(&used, i, side + 2).last().unwrap();
                follow(&used, start, (entry + 2) % 4)
            })
            .into_iter()
            .max_by_key(Vec::len)
            .unwrap();
        if chain.len() == 1 {
            continue;
        }
        for (j, _) in &chain {
            used[*j] = true;
        }
        strips.push(chain);
    }
    single.extend((0..quads.len()).filter(|i| !used[*i]));

    let mut commands: Vec<(u8, Vec<u32>)> =
        vec![color.map_or((0x21, vec![511 << 10]), |c| (0x20, vec![c]))];
    let (mut last, mut last_uv) = (None::<[u32; 3]>, None);
    // VTX_DIFF reaches half a tile from the previous vertex.
    let step = |from: [u32; 3], to: [u32; 3]| {
        let delta: [i16; 3] =
            std::array::from_fn(|i| (to[i] as u16).wrapping_sub(from[i] as u16) as i16);
        delta
            .iter()
            .all(|d| (-512..512).contains(d))
            .then(|| delta.map(|d| d as u16 as u32 & 1023))
    };
    let mut emit = |commands: &mut Vec<(u8, Vec<u32>)>, (v, uv): Corner| {
        if last_uv.replace(uv) != Some(uv) {
            commands.push((0x22, vec![uv]));
        }
        let [x, y, z] = v;
        let same = |axis: usize| last.is_some_and(|l| l[axis] == v[axis]);
        commands.push(if v.iter().all(|c| c % 64 == 0) {
            let [a, b, c] = v.map(|c| c >> 6);
            (0x24, vec![a | b << 10 | c << 20])
        } else if same(1) {
            (0x26, vec![x | z << 16])
        } else if same(2) {
            (0x25, vec![x | y << 16])
        } else if same(0) {
            (0x27, vec![y | z << 16])
        } else if let Some([a, b, c]) = last.and_then(|l| step(l, v)) {
            (0x28, vec![a | b << 10 | c << 20])
        } else {
            (0x23, vec![x | y << 16, z])
        });
        last = Some(v);
    };
    for chain in strips {
        commands.push((0x40, vec![3])); // BEGIN quad strip
        let (first, side) = chain[0];
        emit(&mut commands, quads[first][side]);
        emit(&mut commands, quads[first][(side + 1) % 4]);
        for (i, k) in chain {
            emit(&mut commands, quads[i][(k + 3) % 4]);
            emit(&mut commands, quads[i][(k + 2) % 4]);
        }
    }
    // Plain quads come last: the sliding doors extend them.
    commands.push((0x40, vec![1]));
    for i in single {
        for corner in quads[i] {
            emit(&mut commands, corner);
        }
    }
    let mut bytes = Vec::new();
    for group in commands.chunks(4) {
        let mut ops = [0; 4];
        for (op, (command, _)) in ops.iter_mut().zip(group) {
            *op = *command;
        }
        bytes.extend(ops);
        for word in group.iter().flat_map(|(_, params)| params) {
            bytes.extend(word.to_le_bytes());
        }
    }
    bytes.extend(0x41u32.to_le_bytes());
    bytes
}
