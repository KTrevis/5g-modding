//! Write a Nitro texture set (BTX0) and its name dictionaries.
use crate::g3d::{RawPalette, RawTexture};
use std::collections::BTreeMap;

type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;

fn put16(b: &mut [u8], i: usize, n: usize) -> Result<()> {
    b[i..i + 2].copy_from_slice(&u16::try_from(n)?.to_le_bytes());
    Ok(())
}
fn put32(b: &mut [u8], i: usize, n: usize) {
    b[i..i + 4].copy_from_slice(&(n as u32).to_le_bytes());
}

// Nitro switches from linear search to a Patricia tree at 16 entries.
// Each node branches on the highest differing bit of a padded 128-bit name.
pub fn dictionary(records: Vec<(&str, Vec<u8>)>, stride: usize) -> Result<Vec<u8>> {
    let n = records.len();
    if n > 255 {
        return Err("Texture dictionary exceeds 255 entries".into());
    }
    let sub = 12 + 4 * n;
    let size = sub + 4 + n * (stride + 16);
    let mut out = vec![0; size];
    out[1] = n as u8;
    put16(&mut out, 2, size)?;
    put16(&mut out, 4, 8)?;
    put16(&mut out, 6, sub)?;
    put16(&mut out, sub, stride)?;
    put16(&mut out, sub + 2, 4 + n * stride)?;
    let mut keys = vec![0u128];
    let mut tree = vec![[127, 0, 0, 0]];
    for (i, (name, record)) in records.into_iter().enumerate() {
        if !name.is_ascii() || name.len() > 16 || name.is_empty() {
            return Err(format!("Invalid Nitro name {name}").into());
        }
        let mut bytes = [0; 16];
        bytes[..name.len()].copy_from_slice(name.as_bytes());
        let at = sub + 4 + i * stride;
        out[at..at + stride].copy_from_slice(&record);
        let at = sub + 4 + n * stride + i * 16;
        out[at..at + 16].copy_from_slice(&bytes);
        let key = u128::from_le_bytes(bytes);
        let branch = |bit: u8| 1 + ((key >> bit) & 1) as usize;
        let mut parent = 0;
        let mut child = tree[0][1] as usize;
        while tree[parent][0] > tree[child][0] {
            parent = child;
            child = tree[parent][branch(tree[parent][0])] as usize;
        }
        let bit = (key ^ keys[child])
            .checked_ilog2()
            .ok_or("Duplicate Nitro name")? as u8;
        parent = 0;
        child = tree[0][1] as usize;
        while tree[parent][0] > tree[child][0] && tree[child][0] > bit {
            parent = child;
            child = tree[parent][branch(tree[parent][0])] as usize;
        }
        let mut node = [bit, child as u8, child as u8, i as u8];
        node[branch(bit)] = (i + 1) as u8;
        let dir = branch(tree[parent][0]);
        tree[parent][dir] = (i + 1) as u8;
        tree.push(node);
        keys.push(key);
    }
    for (i, node) in tree.into_iter().enumerate() {
        out[8 + i * 4..12 + i * 4].copy_from_slice(&node);
    }
    Ok(out)
}

fn section<'a, const N: usize>(
    aligned: bool,
    items: impl Iterator<Item = (&'a String, &'a [u8; N], &'a Vec<u8>)>,
) -> Result<(Vec<u8>, Vec<u8>)> {
    let mut records = vec![];
    let mut data = vec![];
    let mut offsets = BTreeMap::new();
    for (name, params, bytes) in items {
        let offset = *offsets.entry(bytes).or_insert_with(|| {
            if aligned && bytes.len() > 8 {
                data.resize(data.len().next_multiple_of(16), 0);
            }
            let offset = data.len() / 8;
            data.extend_from_slice(bytes);
            data.resize(data.len().next_multiple_of(8), 0);
            offset
        });
        let mut rec = u16::try_from(offset)?.to_le_bytes().to_vec();
        rec.extend_from_slice(params);
        records.push((name.as_str(), rec));
    }
    Ok((dictionary(records, N + 2)?, data))
}
/// Change only pairing names. Keep the lists of target material indices intact.
pub fn rebind(data: &mut [u8], mut bind: impl FnMut(&str) -> Result<String>) -> Result<()> {
    let count = data[1] as usize;
    let sub = 12 + count * 4;
    let stride = u16::from_le_bytes(
        data.get(sub..sub + 2)
            .ok_or("Invalid binding table")?
            .try_into()?,
    ) as usize;
    if data.len() != sub + 4 + count * (stride + 16) {
        return Err("Invalid binding size".into());
    }
    let mut names = vec![];
    for raw in data[sub + 4 + count * stride..].chunks_exact(16) {
        names.push(bind(std::str::from_utf8(raw)?.trim_end_matches('\0'))?);
    }
    let entries = names
        .iter()
        .enumerate()
        .map(|(i, name)| {
            let at = sub + 4 + i * stride;
            (name.as_str(), data[at..at + stride].to_vec())
        })
        .collect();
    data.copy_from_slice(&dictionary(entries, stride)?);
    Ok(())
}

/// The DS reads a palette of more than four colours from a multiple of 16
/// bytes. `aligned` pads for it. The distributed banks predate that rule.
pub fn encode(
    images: &BTreeMap<String, RawTexture>,
    colors: &BTreeMap<String, RawPalette>,
    aligned: bool,
) -> Result<Vec<u8>> {
    let (td, tex) = section(false, images.iter().map(|(n, t)| (n, &t.params, &t.data)))?;
    let (pd, pal) = section(aligned, colors.iter().map(|(n, p)| (n, &p.params, &p.data)))?;
    let start = 60 + td.len() + pd.len();
    let end = start + tex.len();
    let size = end + pal.len();
    let mut block = vec![0; 60];
    block[..4].copy_from_slice(b"TEX0");
    put32(&mut block, 4, size);
    put16(&mut block, 12, tex.len() / 8)?;
    put16(&mut block, 14, 60)?;
    put32(&mut block, 20, start);
    put16(&mut block, 30, 60)?;
    put32(&mut block, 36, end);
    put32(&mut block, 40, end);
    put16(&mut block, 48, pal.len() / 8)?;
    put16(&mut block, 50, 0x8000)?;
    put32(&mut block, 52, 60 + td.len());
    put32(&mut block, 56, end);
    let mut out = b"BTX0\xff\xfe\x01\0\0\0\0\0\x10\0\x01\0\x14\0\0\0".to_vec();
    put32(&mut out, 8, size + 20);
    for part in [block, td, pd, tex, pal] {
        out.extend(part);
    }
    Ok(out)
}
