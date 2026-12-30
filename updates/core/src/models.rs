use super::*;

pub(super) fn number(bytes: &[u8]) -> usize {
    u32::from_le_bytes(bytes[..4].try_into().unwrap()) as usize
}

// Both the signed maps archive and the offline recipe use raw BSDiff blocks.
pub(super) fn patch(source: &[u8], data: &[u8]) -> Result<Vec<u8>> {
    ensure!(data.len() >= 8, "truncated patch");
    let (a, b) = (number(data), number(&data[4..]));
    ensure!(a % 24 == 0 && a + b <= data.len() - 8, "invalid patch");
    let (control, payload) = data[8..].split_at(a);
    let (mut diff, mut extra) = payload.split_at(b);
    let mut pos = 0i64;
    let mut result = Vec::with_capacity(payload.len());
    for row in control.chunks_exact(24) {
        let n = number(row);
        let m = number(&row[8..]);
        let seek = u64::from_le_bytes(row[16..].try_into()?);
        ensure!(n <= diff.len() && m <= extra.len(), "invalid block");
        for &d in &diff[..n] {
            result.push(
                source
                    .get(pos as usize)
                    .copied()
                    .unwrap_or(0)
                    .wrapping_add(d),
            );
            pos = pos.checked_add(1).context("invalid patch position")?;
        }
        result.extend_from_slice(&extra[..m]);
        diff = &diff[n..];
        extra = &extra[m..];
        let offset = (seek & i64::MAX as u64) as i64;
        pos = pos
            .checked_add(if seek >> 63 == 0 { offset } else { -offset })
            .context("invalid patch seek")?;
    }
    ensure!(diff.is_empty() && extra.is_empty(), "incomplete patch");
    Ok(result)
}

const PREFIX: &str = "mods/kanto/hgss-patches/";
const LAYER: &str = "tools/hgss-models";

pub(super) fn patches(pkg: &Package) -> impl Iterator<Item = &String> {
    pkg.files.iter().filter(|name| name.starts_with(PREFIX))
}

// The signed filename selects both the verified source and the mounted destination.
fn library_asset(member: &str) -> bool {
    let numeric = |s: &str| s.parse::<u32>().is_ok_and(|id| id.to_string() == s);
    let parts: Vec<_> = member.split('/').collect();
    match parts.as_slice() {
        ["hgss", "overworld", file] => file.strip_suffix(".png").is_some_and(numeric),
        ["hgss", "battle", source, "0" | "1" | "7"] | ["hgss", "vs", source, "0" | "22"] => {
            numeric(source)
        }
        ["hgss", "3d", .., file] => matches!(
            file.rsplit_once('.'),
            Some((
                _,
                "nsbmd" | "nsbtx" | "nsbta" | "nsbtp" | "nsbca" | "nsbma" | "nsbva"
            ))
        ),
        _ => false,
    }
}

fn build(root: &Path, from: &Path, name: &str) -> Result<(String, Vec<u8>)> {
    let (member, expected) = name[PREFIX.len()..]
        .rsplit_once('.')
        .context("invalid model patch name")?;
    check_path(from, name)?;
    let delta = fs::read(disk(from, name))?;
    ensure!(
        hex::encode(digest::digest(&digest::SHA256, &delta)) == expected,
        "corrupt model patch {member}"
    );
    if member == "wb_sound_data.sdat/hgss.txt" {
        std::str::from_utf8(&delta)?;
        ensure!(!delta.contains(&0), "invalid audio configuration");
        return Ok((member.to_owned(), delta));
    }
    ensure!(delta.len() >= 72, "truncated asset patch");
    let base = if library_asset(member) {
        format!("{}/{member}", library::LAYER)
    } else {
        let (archive, id) = member.rsplit_once('/').context("missing model member")?;
        ensure!(
            matches!(
                archive,
                "a/0/0/8"
                    | "a/0/1/4"
                    | "a/0/4/9"
                    | "a/0/6/9"
                    | "a/1/7/6"
                    | "a/2/2/9"
                    | "a/0/7/2"
                    | "a/1/8/0"
            ) && id.parse::<u32>()?.to_string() == id,
            "unexpected asset member"
        );
        format!("mods/kanto/{member}")
    };
    check_path(root, &base)?;
    let original =
        fs::read(disk(root, &base)).with_context(|| format!("missing model {member}"))?;
    ensure!(
        digest::digest(&digest::SHA256, &original).as_ref() == &delta[..32],
        "incompatible HeartGold import for {member}"
    );
    let output = patch(&original, &delta[64..])?;
    ensure!(
        digest::digest(&digest::SHA256, &output).as_ref() == &delta[32..64],
        "invalid patched model {member}"
    );
    Ok((member.to_owned(), output))
}

// Check all the deltas before committing a release. On launch, rebuild a
// disposable VFS layer using only entries in the active signed manifest.
// Nothing under the original mod, including pinned ROM hashes, changes.
pub(super) fn prepare(
    root: &Path,
    from: &Path,
    pkg: &Package,
    mount: bool,
) -> Result<Option<std::path::PathBuf>> {
    let mut files = BTreeMap::new();
    for name in patches(pkg) {
        let (member, bytes) = build(root, from, name)?;
        ensure!(
            files.insert(member, bytes).is_none(),
            "duplicate model patch"
        );
    }
    if !mount {
        return Ok(None);
    }
    check_path(root, LAYER)?;
    let layer = root.join(LAYER);
    if layer.exists() {
        fs::remove_dir_all(&layer)?;
    }
    if files.is_empty() {
        return Ok(None);
    }
    for (name, bytes) in files {
        let dest = layer.join(name);
        fs::create_dir_all(dest.parent().unwrap())?;
        fs::write(dest, bytes)?;
    }
    Ok(Some(layer))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn library_overrides_leave_sources_intact() -> Result<()> {
        let temp = tempfile::tempdir()?;
        let root = temp.path();
        let mut pkg = Package {
            engine_version: None,
            files: Vec::new(),
            size: 1,
            sha256: String::new(),
        };
        let mut add = |name: &str, data: &[u8]| -> Result<()> {
            let hash = hex::encode(digest::digest(&digest::SHA256, data));
            let path = format!("{PREFIX}{name}.{hash}");
            fs::create_dir_all(disk(root, &path).parent().unwrap())?;
            fs::write(disk(root, &path), data)?;
            pkg.files.push(path);
            Ok(())
        };
        let config = "wb_sound_data.sdat/hgss.txt";
        add(config, b"# local settings")?;
        let names = [
            "hgss/overworld/12.png",
            "hgss/battle/10/1",
            "hgss/vs/2/22",
            "hgss/3d/a/0/4/0/1.nsbmd",
            "hgss/3d/a/0/4/4/2.nsbtx",
            "hgss/3d/a/1/0/6/3.nsbta",
        ];
        let mut data = Vec::new();
        for bytes in [b"abc", b"abd"] {
            data.extend_from_slice(digest::digest(&digest::SHA256, bytes).as_ref());
        }
        data.extend_from_slice(&24u32.to_le_bytes());
        data.extend_from_slice(&3u32.to_le_bytes());
        data.extend_from_slice(&3u64.to_le_bytes());
        data.extend_from_slice(&[0; 16]);
        data.extend_from_slice(&[0, 0, 1]);
        for name in names {
            let path = root.join(library::LAYER).join(name);
            fs::create_dir_all(path.parent().unwrap())?;
            fs::write(path, b"abc")?;
            add(name, &data)?;
        }
        let layer = prepare(root, root, &pkg, true)?.unwrap();
        assert_eq!(fs::read(layer.join(config))?, b"# local settings");
        for name in names {
            assert_eq!(fs::read(layer.join(name))?, b"abd");
            assert_eq!(fs::read(root.join(library::LAYER).join(name))?, b"abc");
        }
        pkg.files.clear();
        assert!(prepare(root, root, &pkg, true)?.is_none());
        assert!(!layer.exists());
        Ok(())
    }
}
