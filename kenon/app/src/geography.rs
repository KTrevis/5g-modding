//! The live editor writes only the declarative source. maps/live.py publishes
//! all generated files together after a successful compilation.
use super::{mod_root, AppState};
use kenon_core::{
    project::map_mod_dir,
    region::{self, Region, Zone},
};
use std::{fs, path::PathBuf};
use tauri::State;

fn workspace(state: &AppState) -> Result<PathBuf, String> {
    let path = std::env::var_os("KENON_LIVE")
        .filter(|_| tauri::is_dev())
        .map(PathBuf::from)
        .ok_or("Open a live map project")?;
    let root = map_mod_dir(&path)
        .and_then(|p| p.canonicalize())
        .map_err(|e| e.to_string())?;
    if root != mod_root(state)?.canonicalize().map_err(|e| e.to_string())?
        || !path.join("region.json").is_file()
        || path.join("region.json").is_symlink()
    {
        return Err("No regional source for the open project".into());
    }
    Ok(path)
}

#[tauri::command]
pub fn geography_available(state: State<AppState>) -> bool {
    workspace(&state).is_ok()
}

#[tauri::command]
pub async fn geography_open(state: State<'_, AppState>) -> Result<(String, Vec<Zone>), String> {
    let path = workspace(&state)?;
    let source = fs::read_to_string(path.join("region.json")).map_err(|e| e.to_string())?;
    let zones = region::published_zones(&path).map_err(|e| e.to_string())?;
    Ok((source, zones))
}

#[tauri::command]
pub async fn geography_render(
    state: State<'_, AppState>,
    source: String,
    previous: Option<String>,
) -> Result<tauri::ipc::Response, String> {
    let path = workspace(&state)?;
    let map: Region = serde_json::from_str(&source).map_err(|e| e.to_string())?;
    let zones = region::published_zones(&path).map_err(|e| e.to_string())?;
    let output = map.compile(&path, &zones).map_err(|e| e.to_string())?;
    if let Some(previous) = previous {
        save(&path, &source, &previous).map_err(|e| e.to_string())?;
    }
    Ok(tauri::ipc::Response::new(output.pixels))
}

fn save(path: &std::path::Path, source: &str, previous: &str) -> std::io::Result<()> {
    use std::io::Write;
    let file = path.join("region.json");
    let temp = path.join(".region.json.kenon");
    let mut writer = fs::File::create_new(&temp)?;
    let result = (|| {
        if fs::read_to_string(&file)? != previous {
            return Err(std::io::Error::other(
                "Region changed on disk. Reopen it before saving.",
            ));
        }
        writer.write_all(source.as_bytes())?;
        drop(writer);
        fs::rename(&temp, file)
    })();
    if result.is_err() {
        let _ = fs::remove_file(temp);
    }
    result
}

#[cfg(test)]
mod tests {
    #[test]
    fn live_save_detects_external_edit() {
        let temp = tempfile::tempdir().unwrap();
        let file = temp.path().join("region.json");
        std::fs::write(&file, "first").unwrap();
        super::save(temp.path(), "second", "first").unwrap();
        assert!(super::save(temp.path(), "third", "first").is_err());
        assert_eq!(std::fs::read_to_string(file).unwrap(), "second");
    }
}
