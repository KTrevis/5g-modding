//! Shared installer. Windows uses a separate bootstrap. Desktop bundles update in place.
mod android;
mod art;
mod bootstrap;
#[cfg(all(feature = "onboarding", any(target_os = "macos", target_os = "linux")))]
mod desktop;
mod generators;
mod groups;
mod launcher;
mod library;
mod mod_folders;
mod models;
use mod_folders::disk;
#[cfg(feature = "onboarding")]
mod onboarding;
mod relay;
mod reports;
mod roms;
#[cfg(feature = "onboarding")]
use models::{number, patch};

use anyhow::{ensure, Context, Result};
use ring::{digest, signature};
use serde::Deserialize;
use serde_json::value::RawValue;
use std::{
    collections::{BTreeMap, BTreeSet},
    ffi::{c_char, CStr},
    fs,
    io::{Cursor, Read},
    path::Path,
    time::Duration,
};
use zip::ZipArchive;

const STATE: &str = "tools/installed.json";
const LIMIT: u64 = 128 << 20;
const WINDOWS: [&str; 2] = ["tools/game.exe", "tools/SDL3.dll"];

#[derive(Deserialize)]
struct Engine {
    current: u32,
}

fn compatible(data: &Release, windows: bool) -> Result<()> {
    let built: Engine = serde_json::from_str(include_str!("../../engine.json"))?;
    let available = if windows {
        data.packages
            .get("engine")
            .and_then(|pkg| pkg.engine_version)
            .unwrap_or(built.current)
    } else {
        built.current
    };
    ensure!(
        data.min_engine <= available,
        "Update the application to engine {} or later (installed: {}).",
        data.min_engine,
        available
    );
    Ok(())
}

#[derive(Deserialize)]
struct Channel {
    key: String,
    url: String,
}
#[derive(Deserialize)]
struct Envelope {
    release: Box<RawValue>,
    signature: String,
}
#[derive(Deserialize)]
struct Release {
    format: u8,
    api: u32,
    min_engine: u32,
    platform: String,
    #[serde(default)]
    version: String,
    #[serde(default)]
    mods_git: String,
    #[serde(default)]
    changelog: Vec<Note>,
    revision: u64,
    #[serde(default)]
    reports: reports::Policy,
    relay_port: Option<u16>,
    #[serde(default)]
    roms: Vec<roms::Rom>,
    mods: Vec<String>,
    packages: BTreeMap<String, Package>,
    maps: Option<Package>,
    windows_ui: Option<Package>,
    windows_bootstrap: Option<Package>,
    windows_assets: Option<Package>,
    android: Option<android::Android>,
    #[cfg(all(feature = "onboarding", any(target_os = "macos", target_os = "linux")))]
    #[serde(default)]
    desktop: BTreeMap<String, desktop::App>,
}
#[derive(Deserialize)]
struct Note {
    date: String,
    changes: Vec<String>,
}

// Recreate the display cache from the selected signed release, even offline.
// Never fail a game launch because an optional display cache is unwritable.
fn launcher_notes(root: &Path, notes: &[Note]) {
    let path = root.join("tools/changelog.txt");
    let mut text = String::new();
    for note in notes.iter().take(5) {
        let date = note.date.as_bytes();
        if date.len() != 10
            || !date.iter().enumerate().all(|(i, b)| match i {
                4 | 7 => *b == b'-',
                _ => b.is_ascii_digit(),
            })
            || !(1..=3).contains(&note.changes.len())
            || note
                .changes
                .iter()
                .any(|s| !(1..=56).contains(&s.chars().count()) || s.chars().any(char::is_control))
        {
            continue;
        }
        let d = &note.date;
        text.push_str(&format!("{}/{}/{}\n", &d[8..], &d[5..7], &d[..4]));
        for change in &note.changes {
            text.push_str(change);
            text.push('\n');
        }
        text.push('\n');
    }
    if text.is_empty() {
        let _ = fs::remove_file(path);
    } else if fs::read(&path).ok().as_deref() != Some(text.as_bytes()) {
        let _ = fs::write(path, text);
    }
}

#[derive(Deserialize)]
struct Package {
    engine_version: Option<u32>,
    files: Vec<String>,
    size: u64,
    sha256: String,
}

fn safe(path: &str) -> bool {
    path.split('/').all(|part| {
        !part.is_empty()
            && !part.starts_with('.')
            && !part.ends_with('.')
            && part
                .bytes()
                .all(|c| c.is_ascii_alphanumeric() || b"-_.".contains(&c))
    })
}

fn follower_asset(path: &str) -> bool {
    let Some(relative) = path.strip_prefix("mods/followers/") else {
        return false;
    };
    if matches!(
        relative,
        "credits.tsv"
            | "license_history/LICENSE.CC_BY-NC_4.md"
            | "license_history/LICENSE.PMDCollab_1.md"
            | "license_history/LICENSE.PMDCollab_2.md"
    ) {
        return true;
    }
    relative
        .strip_prefix("sprites/")
        .and_then(|file| file.split_once('-'))
        .is_some_and(|(id, variant)| {
            id.len() == 4
                && id.bytes().all(|c| c.is_ascii_digit())
                && matches!(variant, "normal.png" | "shiny.png")
        })
}

fn verify(raw: &[u8], key: &[u8], native: bool) -> Result<Release> {
    let envelope: Envelope = serde_json::from_slice(raw)?;
    // The publisher embeds its exact canonical JSON bytes. Do not re-serialize Unicode.
    signature::UnparsedPublicKey::new(&signature::ED25519, key)
        .verify(
            envelope.release.get().as_bytes(),
            &hex::decode(&envelope.signature)?,
        )
        .map_err(|_| anyhow::anyhow!("invalid release signature"))?;
    let mut data: Release = serde_json::from_str(envelope.release.get())?;
    ensure!(
        data.format == 3 && data.platform == "all" && data.api == 7 && data.min_engine > 0,
        "unsupported release"
    );
    roms::validate(&data.roms)?;
    ensure!(
        data.roms.is_empty() || data.min_engine >= 4,
        "additional ROMs require engine 4"
    );
    ensure!(data.reports.history <= 50, "invalid report history");
    let windows = data.packages.contains_key("engine");
    ensure!(
        !data.mods.is_empty() && data.relay_port != Some(0),
        "invalid release"
    );
    let mut ids = BTreeSet::new();
    for id in &data.mods {
        ensure!(
            safe(id) && !id.contains(['/', '.']) && id != "engine" && ids.insert(id.as_str()),
            "invalid mod id"
        );
    }
    if windows {
        ids.insert("engine");
    }
    ensure!(
        ids.into_iter().eq(data.packages.keys().map(String::as_str)),
        "incomplete release"
    );
    if let Some(app) = &data.android {
        app.validate()?;
    }
    if let Some(pkg) = &data.windows_bootstrap {
        ensure!(
            windows
                && pkg.files == ["eidos.exe"]
                && (1..=LIMIT).contains(&pkg.size)
                && hex::decode(&pkg.sha256)?.len() == 32,
            "invalid Windows bootstrap"
        );
    }
    if let Some(pkg) = &data.windows_assets {
        let mut seen = BTreeSet::new();
        ensure!(
            windows
                && (1..=LIMIT).contains(&pkg.size)
                && hex::decode(&pkg.sha256)?.len() == 32
                && pkg.files.iter().all(|p| {
                    safe(p)
                        && seen.insert(p.to_ascii_lowercase())
                        && (p
                            .strip_prefix("mods/kanto/wb_sound_data.sdat/")
                            .is_some_and(|s| {
                                !s.contains('/')
                                    && (s == "sdat.txt"
                                        || [".swar", ".sseq", ".sbnk"]
                                            .iter()
                                            .any(|e| s.ends_with(e)))
                            })
                            || p.strip_prefix("mods/")
                                .and_then(|s| s.strip_suffix("/profile-defaults.ini"))
                                .is_some_and(|id| !id.contains('/')))
                }),
            "invalid Windows resources"
        );
    }
    if let Some(pkg) = &data.windows_ui {
        ensure!(
            windows
                && pkg.files == launcher::FILES
                && (1..=LIMIT).contains(&pkg.size)
                && hex::decode(&pkg.sha256)?.len() == 32,
            "invalid native Windows launcher"
        );
    }
    let mut paths = BTreeSet::new();
    let maps = data.maps.iter().map(|pkg| ("maps", pkg, true));
    let packages = data
        .packages
        .iter()
        .map(|(n, pkg)| (n.as_str(), pkg, false));
    for (name, pkg, maps) in packages.chain(maps) {
        ensure!(
            (1..=LIMIT).contains(&pkg.size) && hex::decode(&pkg.sha256)?.len() == 32,
            "invalid package"
        );
        let files = &pkg.files;
        match name {
            _ if maps => ensure!(
                data.mods.iter().any(|id| id == "kanto")
                    && files.iter().all(|path| path.starts_with("mods/kanto/")),
                "unexpected map files"
            ),
            "engine" => ensure!(
                files == &["SDL3.dll", "game.exe"]
                    && pkg.engine_version.is_some_and(|v| v >= data.min_engine),
                "unexpected engine files"
            ),
            _ => {
                let prefix = format!("mods/{name}/");
                ensure!(
                    files.contains(&format!("{prefix}eidos_mod.json"))
                        && files.iter().all(|path| path.starts_with(&prefix)
                            && (path == &format!("{prefix}mod.wasm")
                                || follower_asset(path)
                                || [".lua", ".json", ".txt"].iter().any(|e| path.ends_with(e)))),
                    "unexpected mod files"
                );
            }
        }
        for path in files {
            ensure!(
                safe(path) && paths.insert(path.to_ascii_lowercase()),
                "invalid path"
            );
        }
    }
    if !native {
        data.packages.remove("engine");
        data.windows_ui = None;
        data.windows_bootstrap = None;
        data.windows_assets = None;
    }
    Ok(data)
}

fn get(agent: &ureq::Agent, url: &str, max: u64, seconds: u64) -> Result<Vec<u8>> {
    let response = agent
        .get(url)
        .timeout(Duration::from_secs(seconds))
        .call()?;
    let mut bytes = Vec::new();
    response
        .into_reader()
        .take(max + 1)
        .read_to_end(&mut bytes)?;
    ensure!(bytes.len() as u64 <= max, "oversize response");
    Ok(bytes)
}

fn installed_path(path: &str) -> &str {
    match path {
        "game.exe" => "tools/game.exe",
        "SDL3.dll" => "tools/SDL3.dll",
        _ => path,
    }
}

fn validate_package(pkg: &Package, bytes: &[u8]) -> Result<()> {
    ensure!(
        bytes.len() as u64 == pkg.size
            && hex::encode(digest::digest(&digest::SHA256, bytes)) == pkg.sha256,
        "package hash mismatch"
    );
    Ok(())
}

fn stage_package(stage: &Path, pkg: &Package, bytes: Vec<u8>) -> Result<()> {
    validate_package(pkg, &bytes)?;
    let mut zip = ZipArchive::new(Cursor::new(bytes))?;
    ensure!(zip.len() == pkg.files.len(), "wrong package length");
    let mut remaining = LIMIT;
    for (i, path) in pkg.files.iter().enumerate() {
        let file = zip.by_index(i)?;
        ensure!(
            file.name() == path && file.size() <= remaining,
            "unexpected ZIP entry"
        );
        let dest = disk(stage, installed_path(path));
        fs::create_dir_all(dest.parent().unwrap())?;
        let n = std::io::copy(&mut file.take(remaining + 1), &mut fs::File::create(dest)?)?;
        remaining = remaining.checked_sub(n).context("oversize archive")?;
    }
    Ok(())
}

// Files this client converts from the player's ROM. The import check pins their
// hashes, so a newer release must not replace them.
#[cfg(not(feature = "onboarding"))]
fn imported(root: &Path) -> Result<BTreeSet<String>> {
    let mut names = BTreeSet::new();
    for list in [
        "tools/heartgold.sha256",
        "tools/scenario/heartgold/packs.sha256",
    ] {
        let path = root.join(list);
        if path.exists() {
            let text = fs::read_to_string(path)?;
            let rows = text.lines().filter_map(|line| line.split_once("  "));
            names.extend(rows.map(|(_, name)| format!("mods/kanto/{name}")));
        }
    }
    Ok(names)
}
#[cfg(feature = "onboarding")]
use onboarding::imported;

fn checked(root: &Path, path: &str) -> Result<()> {
    ensure!(
        path == STATE
            || path == "tools/generation.json"
            || path.starts_with("tools/generated/")
            || path.starts_with("mods/")
            || WINDOWS.contains(&path)
            || path == bootstrap::PENDING
            || path == launcher::PENDING
            || launcher::FILES.contains(&path),
        "unexpected update path"
    );
    check_path(root, path)
}

fn check_path(root: &Path, path: &str) -> Result<()> {
    ensure!(safe(path), "unsafe path");
    if let Some(rel) = path.strip_prefix("mods/") {
        ensure!(
            !root.join(".mods").is_symlink(),
            "linked official mod folder"
        );
        return check_components(&root.join(".mods"), rel);
    }
    check_components(root, path)
}

fn check_components(root: &Path, path: &str) -> Result<()> {
    let mut p = root.to_path_buf();
    for part in path.split('/') {
        p.push(part);
        ensure!(!p.is_symlink(), "linked update path");
    }
    Ok(())
}

fn recover(root: &Path) -> Result<()> {
    recover_at(root, &root.join("tools/.pending"))
}

fn recover_at(root: &Path, work: &Path) -> Result<()> {
    ensure!(
        !root.join("tools").is_symlink() && !work.is_symlink(),
        "linked work folder"
    );
    let journal = work.join("journal");
    if journal.exists() {
        let entries: BTreeMap<String, bool> = serde_json::from_slice(&fs::read(&journal)?)?;
        for (path, existed) in entries {
            checked(root, &path)?;
            let dest = if !work.join("private").exists() && !root.join(mod_folders::MARKER).exists()
            {
                // Finish a transaction interrupted in the old layout before migrating.
                check_components(root, &path)?;
                root.join(&path)
            } else {
                disk(root, &path)
            };
            if existed {
                fs::copy(work.join("old").join(path), dest)?;
            } else if dest.exists() {
                fs::remove_file(dest)?;
            }
        }
        fs::remove_file(journal)?;
    }
    if work.exists() {
        fs::remove_dir_all(work)?;
    }
    Ok(())
}

fn install(
    root: &Path,
    current: Option<&Release>,
    next: &Release,
    raw: &[u8],
    updating: impl FnOnce(),
    mut fetch: impl FnMut(&Package) -> Result<Vec<u8>>,
) -> Result<()> {
    roms::require(root, &next.roms)?;
    let work = root.join("tools/.pending");
    let stage = work.join("new");
    fs::create_dir_all(stage.join("tools"))?;
    let mut changes = BTreeSet::from([STATE]);
    if let Some(old) = current {
        for (name, p) in &old.packages {
            if name == "engine" && !next.packages.contains_key(name) {
                continue;
            }
            if next.packages.get(name).is_none_or(|n| n.sha256 != p.sha256) {
                changes.extend(p.files.iter().map(|path| installed_path(path)));
            }
        }
    }
    let downloads: Vec<_> = next
        .packages
        .iter()
        .filter(|(name, p)| {
            current
                .and_then(|r| r.packages.get(*name))
                .is_none_or(|old| old.sha256 != p.sha256)
        })
        .map(|(_, p)| p)
        .collect();
    let maps = next.maps.as_ref().filter(|p| {
        current
            .and_then(|r| r.maps.as_ref())
            .is_none_or(|old| old.sha256 != p.sha256)
    });
    let bootstrap = next.windows_bootstrap.as_ref().filter(|p| {
        current
            .and_then(|r| r.windows_bootstrap.as_ref())
            .is_none_or(|old| old.sha256 != p.sha256)
            || launcher::pending_corrupt(root, bootstrap::PENDING, p)
    });
    let assets = next.windows_assets.as_ref().filter(|p| {
        current
            .and_then(|r| r.windows_assets.as_ref())
            .is_none_or(|old| old.sha256 != p.sha256)
    });
    let ui = next.windows_ui.as_ref().filter(|p| {
        current
            .and_then(|r| r.windows_ui.as_ref())
            .is_none_or(|old| old.sha256 != p.sha256)
            || launcher::pending_corrupt(root, launcher::PENDING, p)
    });
    // A revision alone does not change installed content.
    if maps.is_some()
        || ui.is_some()
        || bootstrap.is_some()
        || assets.is_some()
        || !downloads.is_empty()
        || changes.len() > 1
        || current.is_some_and(|old| old.mods != next.mods)
    {
        updating();
    }
    for (pkg, path) in [(ui, launcher::PENDING), (bootstrap, bootstrap::PENDING)] {
        if let Some(pkg) = pkg {
            let bytes = fetch(pkg)?;
            validate_package(pkg, &bytes)?;
            fs::write(stage.join(path), bytes)?;
            changes.insert(path);
        }
    }
    if let Some(pkg) = assets {
        stage_package(&stage, pkg, fetch(pkg)?)?;
        let imported = imported(root)?;
        for name in &pkg.files {
            if !imported.contains(name) {
                changes.insert(name);
            }
        }
    }
    for p in downloads {
        stage_package(&stage, p, fetch(p)?)?;
        changes.extend(p.files.iter().map(|path| installed_path(path)));
    }
    if let Some(old) = current.and_then(|r| r.maps.as_ref()) {
        for name in models::patches(old).chain(generators::pack(old)?) {
            if next.maps.as_ref().is_none_or(|p| !p.files.contains(name)) {
                changes.insert(name);
            }
        }
    }
    if let Some(p) = maps {
        stage_package(&stage, p, fetch(p)?)?;
        models::prepare(root, &stage, p, false)?;
        let imported = imported(root)?;
        // Files dropped from the list stay on disk. One may have moved to the ROM
        // recipes of a newer client, and this client still needs its copy.
        for path in &p.files {
            if !imported.contains(path)
                && fs::read(disk(root, path)).ok() != Some(fs::read(disk(&stage, path))?)
            {
                changes.insert(path);
            }
        }
    }
    let mut generated = Vec::new();
    if let Some(pkg) = &next.maps {
        if generators::pack(pkg)?.is_some() {
            generated = generators::prepare(
                root,
                &stage,
                if maps.is_some() { &stage } else { root },
                pkg,
                &next.roms,
            )?;
            // During a Windows upgrade the old bootstrap launches the game
            // once before replacing itself. Keep Lua fallbacks in the mod ZIP
            // for that launch, but never overwrite valid generated modules.
            changes.retain(|path| {
                *path != "mods/kanto/diploma_art.lua"
                    && !path
                        .strip_prefix("mods/kanto/generated/")
                        .is_some_and(groups::casino)
            });
        }
    }
    changes.extend(generated.iter().map(String::as_str));
    fs::write(stage.join(STATE), raw)?;
    replace_files(root, &work, changes)?;
    fs::remove_file(work.join("journal"))?;
    Ok(())
}

// The caller commits by deleting the journal, or rolls back via recover().
fn replace_files<'a>(
    root: &Path,
    work: &Path,
    changes: impl IntoIterator<Item = &'a str>,
) -> Result<()> {
    let stage = work.join("new");
    let mut entries = BTreeMap::new();
    for path in changes {
        checked(root, path)?;
        let dest = disk(root, path);
        if dest.exists() {
            let backup = work.join("old").join(path);
            fs::create_dir_all(backup.parent().unwrap())?;
            fs::copy(&dest, backup)?;
        }
        entries.insert(path, dest.exists());
    }
    fs::write(work.join("private"), b"1")?;
    fs::write(work.join("draft"), serde_json::to_vec(&entries)?)?;
    fs::rename(work.join("draft"), work.join("journal"))?;
    for (path, existed) in entries {
        let dest = disk(root, path);
        let source = disk(&stage, path);
        if source.exists() {
            fs::create_dir_all(dest.parent().unwrap())?;
            fs::rename(source, dest)?;
        } else if existed {
            fs::remove_file(dest)?;
        }
    }
    Ok(())
}

// An older Windows updater commits the outer release before replacing itself.
// Only unwrap network responses. Installed state still describes the files
// actually on disk, even when it contains a second signed release.
fn remote_manifest(raw: &[u8]) -> Result<&[u8]> {
    #[derive(Deserialize)]
    struct Response<'a> {
        #[serde(borrow)]
        engine6: Option<&'a RawValue>,
    }
    let response: Response = serde_json::from_slice(raw)?;
    Ok(response.engine6.map_or(raw, |v| v.get().as_bytes()))
}

fn sync(
    root: &Path,
    channel: &Channel,
    native: bool,
    updating: &dyn Fn(),
    _baseline: u64,
) -> Result<Release> {
    recover(root)?;
    let key = hex::decode(&channel.key)?;
    let state = root.join(STATE);
    let current = if state.exists() {
        Some(verify(&fs::read(state)?, &key, native)?)
    } else {
        None
    };
    let waiting = roms::waiting(root, &key, native)?;
    let url = channel.url.trim_end_matches('/');
    let agent = ureq::AgentBuilder::new().redirects(0).build();
    let mut saving_requirements = false;
    let mut attempt = || -> Result<Option<Release>> {
        let raw = get(&agent, &format!("{url}/manifest.json"), 2 << 20, 4)?;
        let raw = remote_manifest(&raw)?;
        let next = verify(raw, &key, native)?;
        if current
            .iter()
            .chain(waiting.iter())
            .any(|r| r.revision > next.revision)
        {
            return Ok(None);
        }
        // A new engine can be required to interpret the accompanying maps.
        // Leave this process on its own content until the new app starts.
        #[cfg(all(feature = "onboarding", any(target_os = "macos", target_os = "linux")))]
        if desktop::refresh(root, channel, &next, _baseline, updating)? {
            return Ok(None);
        }
        #[cfg(target_os = "android")]
        {
            // A declined or unavailable installer must not block compatible mods.
            let log = root.join("tools/android-update.log");
            match android::refresh(channel, &next, updating) {
                Ok(()) => {
                    let _ = fs::remove_file(log);
                }
                Err(err) => {
                    let _ = fs::write(log, format!("{err:#}"));
                }
            }
        }
        compatible(&next, native)?;
        if current
            .as_ref()
            .is_some_and(|r| r.revision == next.revision)
        {
            return Ok(None);
        }
        if !next.roms.is_empty() {
            saving_requirements = true;
            roms::remember(root, raw).context("cannot save required ROM list")?;
            saving_requirements = false;
        }
        install(root, current.as_ref(), &next, raw, updating, |p| {
            get(
                &agent,
                &format!("{url}/{}.zip", p.sha256),
                p.size,
                30 + p.size / 50_000,
            )
        })?;
        roms::clear(root);
        Ok(Some(next))
    };
    let log = root.join("tools/update.log");
    let selected = match attempt() {
        Ok(next) => {
            let _ = fs::remove_file(log);
            next.or(current).context("no installed version")
        }
        Err(e) => {
            recover(root)?;
            fs::write(log, format!("{e:#}"))?;
            if saving_requirements || e.is::<roms::Missing>() {
                return Err(e);
            }
            current.ok_or(e)
        }
    }?;
    if let Some(pending) = roms::waiting(root, &key, native)? {
        if pending.revision > selected.revision {
            roms::require(root, &pending.roms)?;
        } else {
            roms::clear(root);
        }
    }
    roms::require(root, &selected.roms)?;
    Ok(selected)
}

fn relay(root: &Path, config: &Channel, data: &Release) -> Result<()> {
    let url = url::Url::parse(&config.url)?;
    let host = url
        .host_str()
        .context("missing host")?
        .trim_matches(['[', ']']);
    ensure!(
        matches!(url.scheme(), "http" | "https") && host.len() < 64,
        "invalid host"
    );
    let path = root.join("profile/settings.ini");
    let original = if path.exists() {
        fs::read_to_string(&path)?
    } else {
        String::new()
    };
    let mut lines = Vec::new();
    let mut network = false;
    let mut at = None;
    for line in original.lines() {
        let text = line.trim_start_matches('\u{feff}').trim();
        if let Some(section) = text.strip_prefix('[') {
            network = section
                .split(']')
                .next()
                .unwrap()
                .trim()
                .eq_ignore_ascii_case("network");
            if network {
                at = Some(lines.len() + 1);
            }
        }
        if network
            && line.split_once('=').is_some_and(|(k, _)| {
                matches!(
                    k.trim().to_ascii_lowercase().as_str(),
                    "relay" | "relay_port"
                )
            })
        {
            continue;
        }
        lines.push(line);
    }
    let host = if data.relay_port == Some(443) {
        relay::URL
    } else {
        host
    };
    let settings = format!(
        "relay = {host}\nrelay_port = {}",
        data.relay_port.unwrap_or(4141)
    );
    if let Some(pos) = at {
        lines.insert(pos, &settings);
    } else {
        lines.extend(["[network]", &settings]);
    }
    let mut text = lines.join("\n") + "\n";
    if original.contains("\r\n") {
        text = text.replace('\n', "\r\n");
    }
    if text != original {
        let tmp = path.with_extension("relay.tmp");
        fs::write(&tmp, text)?;
        fs::rename(tmp, path)?;
    }
    Ok(())
}

fn run(root: &Path, config: &[u8], native: bool, updating: &dyn Fn()) -> Result<String> {
    let channel: Channel = serde_json::from_slice(config)?;
    fs::create_dir_all(root.join("tools"))?;
    fs::create_dir_all(root.join("profile"))?;
    recover_at(root, &root.join("tools/.generation"))?;
    recover(root)?;
    mod_folders::prepare(root, &channel, native)?;
    library::prepare(root)?;
    #[cfg(feature = "onboarding")]
    let _baseline = onboarding::seed(root, &channel)?;
    #[cfg(not(feature = "onboarding"))]
    let _baseline = 0;
    let data = sync(root, &channel, native, updating, _baseline)?;
    compatible(&data, native)?;
    // The in-game version must also be available when reporting is disabled.
    let stamp = root.join("profile/game-version");
    if fs::write(&stamp, &data.version).is_err() {
        // A missing label is preferable to showing an older release.
        let _ = fs::remove_file(stamp);
    }
    reports::start(
        &root.join("profile"),
        &data.version,
        data.revision,
        &data.mods_git,
        data.reports,
    );
    relay(root, &channel, &data)?;
    launcher_notes(root, &data.changelog);
    mod_paths(root, &data)
}

fn mod_paths(root: &Path, data: &Release) -> Result<String> {
    let mut paths = Vec::new();
    for name in &data.mods {
        let path = root.join(".mods").join(name);
        let path = path.to_str().context("invalid mod folder")?;
        ensure!(!path.contains(';'), "invalid folder separator");
        paths.push(path.to_owned());
        if name == "kanto" {
            let library = root.join(library::LAYER);
            if library.join(".complete").is_file()
                && root.join("heartgold/ipkj-v1/files.json").is_file()
            {
                paths.push(library.to_str().context("invalid HGSS folder")?.to_owned());
            }
            if let Some(pkg) = &data.maps {
                generators::mount(root, pkg, &data.roms, &mut paths)?;
                if let Some(layer) = models::prepare(root, root, pkg, true)? {
                    paths.push(layer.to_str().context("invalid model folder")?.to_owned());
                }
            }
        }
    }
    mod_folders::append(root, data, &mut paths);
    Ok(paths.join(";"))
}

/// Returns zero and the mod list, one for an error, or three for a required import.
/// # Safety
/// root and channel are UTF-8 C strings; out must have capacity writable bytes.
/// If supplied, updating and context must remain valid until this synchronous call returns.
/// A null channel selects the portable Windows bootstrap and its local channel.
#[no_mangle]
pub unsafe extern "C" fn kanto_sync(
    root: *const c_char,
    channel: *const c_char,
    out: *mut c_char,
    capacity: usize,
    updating: Option<extern "C" fn(*mut std::ffi::c_void)>,
    context: *mut std::ffi::c_void,
) -> i32 {
    if capacity == 0 || root.is_null() || out.is_null() {
        return 1;
    }
    let result = std::panic::catch_unwind(|| -> Result<String> {
        let notify = || {
            if let Some(callback) = updating {
                callback(context);
            }
        };
        let folder = Path::new(CStr::from_ptr(root).to_str()?);
        if channel.is_null() {
            ensure!(cfg!(windows), "external bootstrap is Windows-only");
            run(
                folder,
                &fs::read(folder.join("tools/channel.json"))?,
                true,
                &notify,
            )
        } else {
            run(folder, CStr::from_ptr(channel).to_bytes(), false, &notify)
        }
    });
    let (rc, text) = match result {
        Ok(Ok(value)) if value.len() < capacity => (0, value),
        Ok(Err(err)) => match err.downcast::<roms::Missing>() {
            Ok(request) if request.0.len() < capacity => (3, request.0),
            Ok(_) => (1, "ROM request too long".to_owned()),
            Err(err) => (1, format!("{err:#}")),
        },
        _ => (1, "Could not initialize Kanto".to_owned()),
    };
    let len = text.len().min(capacity - 1);
    std::ptr::copy_nonoverlapping(text.as_ptr(), out.cast(), len);
    *out.add(len) = 0;
    rc
}

#[cfg(test)]
mod tests {
    use super::*;
    use ring::signature::{Ed25519KeyPair, KeyPair};
    use serde_json::json;
    use std::io::Write;
    use tempfile::tempdir;
    use zip::write::SimpleFileOptions;

    #[cfg(not(feature = "onboarding"))]
    fn hash(data: &[u8]) -> String {
        hex::encode(digest::digest(&digest::SHA256, data))
    }

    fn signed(key: &Ed25519KeyPair, data: serde_json::Value) -> serde_json::Value {
        let bytes = serde_json::to_vec(&data).unwrap();
        json!({"release":data,"signature":hex::encode(key.sign(&bytes).as_ref())})
    }

    #[test]
    fn only_follower_sheets_and_attribution_are_allowed() {
        assert!(follower_asset("mods/followers/sprites/0025-normal.png"));
        assert!(follower_asset("mods/followers/sprites/0649-shiny.png"));
        assert!(follower_asset("mods/followers/credits.tsv"));
        for bad in [
            "mods/demo/sprites/0025-normal.png",
            "mods/followers/sprites/../0025-normal.png",
            "mods/followers/sprites/0025-other.png",
            "mods/followers/sprites/0025-shiny.png.exe",
            "mods/followers/other.png",
        ] {
            assert!(!follower_asset(bad));
        }
    }

    #[test]
    fn migrate_official_mods_once_and_load_personal_dependencies() -> Result<()> {
        let temp = tempdir()?;
        let root = temp.path();
        let key = Ed25519KeyPair::from_seed_unchecked(&[7; 32]).unwrap();
        let channel = Channel {
            key: hex::encode(key.public_key().as_ref()),
            url: "http://localhost".into(),
        };
        let raw = serde_json::to_vec(&signed(
            &key,
            json!({
                "format":3,"api":7,"min_engine":1,"platform":"all","revision":1,
                "mods":["demo"],"packages":{"demo":{"size":1,"sha256":"ad".repeat(32),
                "files":["mods/demo/eidos_mod.json","mods/demo/main.lua"]}}
            }),
        ))?;
        let release = verify(&raw, key.public_key().as_ref(), false)?;
        let write = |name: &str, data: &str| -> Result<()> {
            let path = root.join(name);
            fs::create_dir_all(path.parent().unwrap())?;
            fs::write(path, data)?;
            Ok(())
        };
        write("mods/demo/eidos_mod.json", r#"{"id":"demo"}"#)?;
        write("mods/demo/custom.lua", "personal")?;
        write(".mods/demo/main.lua", "already migrated")?;
        write("mods/demo/main.lua", "local edit")?;
        write("mods/other/eidos_mod.json", r#"{"id":"DEMO"}"#)?;
        write(
            "mods/a/eidos_mod.json",
            r#"{"id":"a","dependencies":["b","demo"]}"#,
        )?;
        write("mods/b/eidos_mod.json", r#"{"id":"b","api":7}"#)?;
        write(
            "mods/c/eidos_mod.json",
            r#"{"id":"c","dependencies":["missing"]}"#,
        )?;
        write("mods/broken/eidos_mod.json", "{")?;
        write("mods/.disabled/eidos_mod.json", r#"{"id":"hidden"}"#)?;
        write(STATE, "invalid")?;
        assert!(mod_folders::prepare(root, &channel, false).is_err());
        assert!(root.join("mods/demo/eidos_mod.json").exists());
        fs::write(root.join(STATE), raw)?;
        mod_folders::prepare(root, &channel, false)?;
        assert!(!root.join("mods/demo/eidos_mod.json").exists());
        assert!(root.join(".mods/demo/eidos_mod.json").exists());
        assert_eq!(
            fs::read(root.join(".mods/demo/main.lua"))?,
            b"already migrated"
        );
        assert_eq!(fs::read(root.join("mods/demo/custom.lua"))?, b"personal");
        write("mods/demo/eidos_mod.json", r#"{"id":"mine"}"#)?;
        mod_folders::prepare(root, &channel, false)?;
        assert!(root.join("mods/demo/eidos_mod.json").exists());
        let paths = mod_paths(root, &release)?;
        assert_eq!(
            paths.split(';').map(Path::new).collect::<Vec<_>>(),
            [
                root.join(".mods/demo"),
                root.join("mods/b"),
                root.join("mods/a")
            ]
        );
        let log = fs::read_to_string(root.join("tools/personal-mods.log"))?;
        for name in ["other:", "c:", "broken:", "demo:"] {
            assert!(log.contains(name), "{log}");
        }
        let work = root.join("tools/.pending");
        fs::create_dir_all(work.join("new/.mods/demo"))?;
        fs::write(work.join("new/.mods/demo/main.lua"), "updated")?;
        replace_files(root, &work, ["mods/demo/main.lua"])?;
        assert_eq!(fs::read(root.join(".mods/demo/main.lua"))?, b"updated");
        recover(root)?;
        assert_eq!(
            fs::read(root.join(".mods/demo/main.lua"))?,
            b"already migrated"
        );
        assert_eq!(fs::read(root.join("mods/demo/main.lua"))?, b"local edit");
        assert_eq!(mod_paths(root, &release)?, paths);
        Ok(())
    }

    #[test]
    fn signed_content_only_and_corruption() -> Result<()> {
        let temp = tempdir()?;
        let root = temp.path();
        let key = Ed25519KeyPair::from_seed_unchecked(&[7; 32]).unwrap();
        let path = "mods/demo/eidos_mod.json";
        let mut zip = zip::ZipWriter::new(Cursor::new(Vec::new()));
        zip.start_file(path, SimpleFileOptions::default())?;
        zip.write_all(b"{}")?;
        let module = "mods/demo/mod.wasm";
        zip.start_file(module, SimpleFileOptions::default())?;
        zip.write_all(b"\0asm\x01\0\0\0")?;
        let bytes = zip.finish()?.into_inner();
        let content = json!({"platform":"all","format":3,"api":7,"min_engine":1,"revision":42,
            "mods":["demo"],"packages":{"demo":{"files":[path,module],"size":bytes.len(),
            "sha256":hex::encode(digest::digest(&digest::SHA256,&bytes))}}});
        let mut configured = content.clone();
        configured["reports"] = serde_json::from_str(include_str!("../../reports.json"))?;
        configured["reports"]["history"] = json!(3);
        let mut update = signed(&key, configured.clone());
        let read = |value: &serde_json::Value| {
            verify(
                &serde_json::to_vec(value).unwrap(),
                key.public_key().as_ref(),
                false,
            )
        };
        assert_eq!(read(&update)?.reports.history, 3);
        update["release"]["reports"]["history"] = json!(4);
        assert!(read(&update).is_err());
        configured["reports"]["history"] = json!(51);
        assert!(read(&signed(&key, configured)).is_err());

        let outer = signed(&key, content);
        let raw = serde_json::to_vec(&outer)?;
        let data = verify(&raw, key.public_key().as_ref(), false)?;
        assert!(verify(&raw, &[0; 32], false).is_err());
        assert!(install(root, None, &data, &raw, || {}, |_| Ok(vec![0; bytes.len()])).is_err());
        assert!(!disk(root, path).exists());
        recover(root)?;
        let mut notified = false;
        install(
            root,
            None,
            &data,
            &raw,
            || notified = true,
            |_| Ok(bytes.clone()),
        )?;
        assert!(notified);
        assert_eq!(fs::read(disk(root, path))?, b"{}");
        assert_eq!(fs::read(disk(root, module))?, b"\0asm\x01\0\0\0");
        assert!(!root.join("game.exe").exists());
        recover(root)?;
        install(
            root,
            Some(&data),
            &data,
            &raw,
            || panic!("spurious update"),
            |_| panic!("unnecessary download"),
        )?;
        recover(root)?;
        // An unpublished mod disappears from the launch list. Only paths
        // owned by its previous package are removed, including local edits.
        let mut old = verify(&raw, key.public_key().as_ref(), false)?;
        let retired = ".mods/retired/eidos_mod.json";
        let extra = ".mods/retired/local.lua";
        let personal = "mods/personal/eidos_mod.json";
        for name in [retired, extra, personal] {
            let file = root.join(name);
            fs::create_dir_all(file.parent().unwrap())?;
            fs::write(file, b"local")?;
        }
        old.mods.push("retired".into());
        old.packages.insert(
            "retired".into(),
            Package {
                engine_version: None,
                size: 1,
                sha256: "00".repeat(32),
                files: vec![retired[1..].into()],
            },
        );
        install(
            root,
            Some(&old),
            &data,
            &raw,
            || {},
            |_| panic!("unexpected fetch"),
        )?;
        assert!(!root.join(retired).exists());
        assert_eq!(fs::read(root.join(extra))?, b"local");
        assert_eq!(fs::read(root.join(personal))?, b"local");
        assert_eq!(
            mod_paths(root, &data)?,
            root.join(".mods/demo").to_string_lossy()
        );
        Ok(())
    }

    #[cfg(not(feature = "onboarding"))]
    #[test]
    fn maps_update_keeps_rom_conversions() -> Result<()> {
        let temp = tempdir()?;
        let root = temp.path();
        let key = Ed25519KeyPair::from_seed_unchecked(&[7; 32]).unwrap();
        let pack = |files: &[(&str, &str)]| -> Result<(serde_json::Value, Vec<u8>)> {
            let mut zip = zip::ZipWriter::new(Cursor::new(Vec::new()));
            for (name, data) in files {
                zip.start_file(*name, SimpleFileOptions::default())?;
                zip.write_all(data.as_bytes())?;
            }
            let bytes = zip.finish()?.into_inner();
            let names: Vec<_> = files.iter().map(|f| f.0).collect();
            let sha256 = hash(&bytes);
            Ok((
                json!({"files":names,"size":bytes.len(),"sha256":sha256}),
                bytes,
            ))
        };
        let (lua, lua_zip) = pack(&[("mods/kanto/eidos_mod.json", "{}")])?;
        let release = |revision: u32, mods: &str, maps: &serde_json::Value| {
            let packages = json!({ mods: lua });
            let data = json!({"platform":"all","format":3,"api":7,"min_engine":1,"revision":revision,
                "mods":[mods],"packages":packages,"maps":maps});
            let raw = serde_json::to_vec(&signed(&key, data)).unwrap();
            verify(&raw, key.public_key().as_ref(), false)
        };
        let (map, rom, gone) = (
            "mods/kanto/a/0/0/8/1",
            "mods/kanto/a/0/0/8/2",
            "mods/kanto/a/0/0/8/3",
        );
        let (v1, v1_zip) = pack(&[(map, "one"), (gone, "kept")])?;
        let (v2, v2_zip) = pack(&[(map, "two"), (rom, "newer")])?;
        let (bad, _) = pack(&[("mods/other/a/1", "x")])?;
        assert!(release(1, "kanto", &bad).is_err());
        assert!(release(1, "kanto", &json!(null))?.maps.is_none());

        let first = release(1, "kanto", &v1)?;
        let next = release(2, "kanto", &v2)?;
        let fetch = |p: &Package| {
            let all = [&lua_zip, &v1_zip, &v2_zip];
            Ok(all
                .into_iter()
                .find(|z| hash(z) == p.sha256)
                .unwrap()
                .clone())
        };
        fs::create_dir_all(root.join("tools/scenario/heartgold"))?;
        fs::create_dir_all(root.join(".mods/kanto/a/0/0/8"))?;
        fs::write(
            root.join("tools/scenario/heartgold/packs.sha256"),
            "00  a/0/0/8/2\n",
        )?;
        fs::write(disk(root, rom), "converted")?;
        install(root, None, &first, b"1", || {}, fetch)?;
        recover(root)?;
        assert_eq!(fs::read(disk(root, map))?, b"one");

        // A corrupt map package leaves the previous release in place.
        let corrupt = |_: &Package| Ok(vec![0]);
        assert!(install(root, Some(&first), &next, b"2", || {}, corrupt).is_err());
        recover(root)?;
        assert_eq!(fs::read(disk(root, map))?, b"one");

        let mut count = 0;
        install(
            root,
            Some(&first),
            &next,
            b"2",
            || {},
            |p| {
                count += 1;
                fetch(p)
            },
        )?;
        recover(root)?;
        assert_eq!(count, 1);
        assert_eq!(fs::read(disk(root, map))?, b"two");
        assert_eq!(fs::read(disk(root, rom))?, b"converted");
        assert_eq!(fs::read(disk(root, gone))?, b"kept");
        Ok(())
    }

    #[test]
    fn model_patch_lifecycle() -> Result<()> {
        let temp = tempdir()?;
        let root = temp.path();
        let key = Ed25519KeyPair::from_seed_unchecked(&[7; 32]).unwrap();
        let hash = |bytes: &[u8]| hex::encode(digest::digest(&digest::SHA256, bytes));
        let member = "a/2/2/9/34";
        let base = root.join(".mods/kanto").join(member);
        let output = root.join("tools/hgss-models").join(member);
        fs::create_dir_all(base.parent().unwrap())?;
        fs::create_dir_all(root.join("tools"))?;
        fs::write(&base, b"roof")?;

        let release = |revision, target: Option<&[u8]>| -> Result<_> {
            let mut files = vec!["mods/kanto/kanto.dex".to_owned()];
            let mut zip = zip::ZipWriter::new(Cursor::new(Vec::new()));
            zip.start_file(&files[0], SimpleFileOptions::default())?;
            zip.write_all(b"map")?;
            if let Some(target) = target {
                // One BSDiff row: add four bytes to the original.
                let mut blob = hex::decode(hash(b"roof") + &hash(target))?;
                blob.extend_from_slice(&24u32.to_le_bytes());
                blob.extend_from_slice(&4u32.to_le_bytes());
                blob.extend_from_slice(&4u64.to_le_bytes());
                blob.extend_from_slice(&[0; 16]);
                blob.extend(target.iter().zip(b"roof").map(|(a, b)| a.wrapping_sub(*b)));
                let name = format!("mods/kanto/hgss-patches/{member}.{}", hash(&blob));
                zip.start_file(&name, SimpleFileOptions::default())?;
                zip.write_all(&blob)?;
                files.push(name);
            }
            let bytes = zip.finish()?.into_inner();
            let data = json!({"platform":"all","format":3,"api":7,"min_engine":1,"revision":revision,
                "mods":["kanto"],"packages":{"kanto":{"files":["mods/kanto/eidos_mod.json"],
                    "size":2,"sha256":hash(b"{}")}},
                "maps":{"files":files,"size":bytes.len(),"sha256":hash(&bytes)}});
            let raw = serde_json::to_vec(&signed(&key, data))?;
            Ok((verify(&raw, key.public_key().as_ref(), false)?, raw, bytes))
        };
        let (original, _, _) = release(1, None)?;
        let (first, raw, bytes) = release(2, Some(b"tile"))?;
        let (second, raw2, bytes2) = release(3, Some(b"wood"))?;
        let (removed, raw3, bytes3) = release(4, None)?;
        install(
            root,
            Some(&original),
            &first,
            &raw,
            || {},
            |_| Ok(bytes.clone()),
        )?;
        recover(root)?;
        let paths = mod_paths(root, &first)?;
        assert_eq!(paths.split(';').count(), 2);
        assert!(paths.ends_with("tools/hgss-models"));
        assert_eq!(fs::read(&output)?, b"tile");
        assert_eq!(fs::read(&base)?, b"roof");

        // A missing or incompatible conversion aborts the whole update before commit.
        fs::remove_file(&base)?;
        for incompatible in [None, Some(b"old")] {
            if let Some(data) = incompatible {
                fs::write(&base, data)?;
            }
            assert!(install(
                root,
                Some(&first),
                &second,
                &raw2,
                || {},
                |_| Ok(bytes2.clone())
            )
            .is_err());
            recover(root)?;
            assert_eq!(fs::read(root.join(STATE))?, raw);
            assert_eq!(fs::read(&output)?, b"tile");
        }
        fs::write(&base, b"roof")?;
        install(
            root,
            Some(&first),
            &second,
            &raw2,
            || {},
            |_| Ok(bytes2.clone()),
        )?;
        recover(root)?;
        assert!(!disk(root, &first.maps.as_ref().unwrap().files[1]).exists());
        mod_paths(root, &second)?;
        assert_eq!(fs::read(&output)?, b"wood");

        let path = disk(root, &second.maps.as_ref().unwrap().files[1]);
        let valid = fs::read(&path)?;
        fs::write(&path, b"tampered")?;
        assert!(mod_paths(root, &second).is_err());
        assert_eq!(fs::read(&output)?, b"wood");
        fs::write(&path, valid)?;
        install(
            root,
            Some(&second),
            &removed,
            &raw3,
            || {},
            |_| Ok(bytes3.clone()),
        )?;
        recover(root)?;
        assert_eq!(mod_paths(root, &removed)?.split(';').count(), 1);
        assert!(!path.exists() && !output.exists());
        assert_eq!(fs::read(&base)?, b"roof");
        Ok(())
    }

    #[test]
    fn incompatible_signed_release_keeps_installed_content() -> Result<()> {
        let temp = tempdir()?;
        let root = temp.path();
        fs::create_dir(root.join("tools"))?;
        let key = Ed25519KeyPair::from_seed_unchecked(&[7; 32]).unwrap();
        let version = serde_json::from_str::<Engine>(include_str!("../../engine.json"))?.current;
        let release = |revision, min_engine| {
            serde_json::to_vec(&signed(
                &key,
                json!({
                    "format":3, "api":7, "min_engine":min_engine, "platform":"all",
                    "changelog":[{"date":"2026-12-28","changes":[format!("Release {revision}")]}],
                    "revision":revision, "mods":["demo"], "packages":{"demo":{
                        "files":["mods/demo/eidos_mod.json"], "size":1, "sha256":"00".repeat(32)
                    }}
                }),
            ))
        };
        let old = release(1, version)?;
        fs::write(root.join(STATE), &old)?;
        let next = release(2, version + 1)?;
        let server = std::net::TcpListener::bind("127.0.0.1:0")?;
        let channel = Channel {
            url: format!("http://{}", server.local_addr()?),
            key: hex::encode(key.public_key().as_ref()),
        };
        let worker = std::thread::spawn(move || {
            let (mut client, _) = server.accept().unwrap();
            let mut buf = [0; 4096];
            let _ = client.read(&mut buf).unwrap();
            write!(
                client,
                "HTTP/1.1 200 OK\r\nConnection: close\r\nContent-Length: {}\r\n\r\n",
                next.len()
            )
            .unwrap();
            client.write_all(&next).unwrap();
        });
        let active = sync(root, &channel, false, &|| panic!("unexpected install"), 1)?;
        worker.join().unwrap();
        assert_eq!(active.revision, 1);
        let cache = root.join("tools/changelog.txt");
        launcher_notes(root, &active.changelog);
        assert_eq!(fs::read_to_string(&cache)?, "28/12/2026\nRelease 1\n\n");
        launcher_notes(root, &[]);
        assert!(!cache.exists());
        assert_eq!(fs::read(root.join(STATE))?, old);
        assert!(
            fs::read_to_string(root.join("tools/update.log"))?.contains("Update the application")
        );
        Ok(())
    }

    #[test]
    fn minimum_engine_blocks_content_until_native_upgrade() -> Result<()> {
        let version = serde_json::from_str::<Engine>(include_str!("../../engine.json"))?.current;
        let mut data: Release = serde_json::from_value(json!({
            "format":3,"api":7,"min_engine":version+1,"platform":"all","revision":1,"mods":[],
            "packages":{"engine":{"engine_version":version+1,"files":[],"sha256":"","size":1}}
        }))?;
        assert!(compatible(&data, false).is_err());
        compatible(&data, true)?;
        data.min_engine = version;
        compatible(&data, false)?;
        Ok(())
    }

    #[test]
    fn windows_engine_stays_under_tools() -> Result<()> {
        let temp = tempdir()?;
        let root = temp.path();
        fs::create_dir(root.join("tools"))?;
        let files = ["SDL3.dll", "game.exe"];
        let mut zip = zip::ZipWriter::new(Cursor::new(Vec::new()));
        for file in files {
            fs::write(root.join("tools").join(file), b"previous")?;
            zip.start_file(file, SimpleFileOptions::default())?;
            zip.write_all(file.as_bytes())?;
        }
        let bytes = zip.finish()?.into_inner();
        let data: Release = serde_json::from_value(json!({
            "format":3,"api":7,"min_engine":1,"platform":"all", "revision":7, "mods":[],
            "packages":{"engine":{"files":files,"size":bytes.len(),
                "sha256":hex::encode(digest::digest(&digest::SHA256,&bytes))}}
        }))?;
        install(root, None, &data, b"state", || {}, |_| Ok(bytes.clone()))?;
        for file in files {
            assert_eq!(fs::read(root.join("tools").join(file))?, file.as_bytes());
            assert_eq!(
                fs::read(root.join("tools/.pending/old/tools").join(file))?,
                b"previous"
            );
            assert!(!root.join(file).exists());
        }
        Ok(())
    }

    #[test]
    fn rollback_and_profile() -> Result<()> {
        let temp = tempdir()?;
        let root = temp.path();
        let work = root.join("tools/.pending");
        fs::create_dir_all(work.join("old/mods/demo"))?;
        fs::create_dir_all(root.join("mods/demo"))?;
        fs::write(work.join("old/mods/demo/main.lua"), "before")?;
        fs::write(root.join("mods/demo/main.lua"), "after")?;
        fs::write(work.join("journal"), br#"{"mods/demo/main.lua":true}"#)?;
        recover(root)?;
        assert_eq!(
            fs::read_to_string(root.join("mods/demo/main.lua"))?,
            "before"
        );
        fs::create_dir(root.join("profile"))?;
        let path = root.join("profile/settings.ini");
        fs::write(
            &path,
            "[network]\nname = Alice\nrelay = old\n[video]\nx = 1\n",
        )?;
        let channel = Channel {
            key: String::new(),
            url: "https://updates.example.org:8080".into(),
        };
        let data = serde_json::from_value(
            json!({"format":3,"api":7,"min_engine":1,"platform":"all","mods":[],"packages":{},"revision":1,"relay_port":5141}),
        )?;
        for _ in 0..2 {
            relay(root, &channel, &data)?;
        }
        assert_eq!(fs::read_to_string(path)?,"[network]\nrelay = updates.example.org\nrelay_port = 5141\nname = Alice\n[video]\nx = 1\n");
        assert!(checked(root, "mods/../profile/settings.ini").is_err());
        Ok(())
    }
}
