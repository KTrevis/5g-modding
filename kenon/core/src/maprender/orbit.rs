//! Send the same world-space triangles as the game-camera preview to WebGL.
//! The camera stays in the webview, so rotating never requires another IPC call.
use super::*;
use base64::{Engine, engine::general_purpose::STANDARD};

#[derive(Serialize)]
pub struct View {
    focus: Option<[f32; 2]>,
    meshes: Vec<Mesh>,
    textures: Vec<(usize, usize, String)>,
}

#[derive(Serialize)]
struct Mesh {
    ground: bool,
    texture: Option<usize>,
    repeat: [bool; 2],
    flip: [bool; 2],
    alpha: u8,
    points: Vec<[f32; 8]>,
}

pub fn view(bridge: &Bridge, zone: usize, season: u8, hour: f32) -> Result<View, Error> {
    let source = scene(
        bridge,
        zone,
        &SceneKey {
            buildings: true,
            season: season % 4,
            minutes: minutes(hour),
            light: true,
        },
    )?;
    let mut textures = Vec::new();
    let mut ids = HashMap::new();
    let mut batches = HashMap::new();
    let mut meshes: Vec<Mesh> = Vec::new();
    for p in &source.polys {
        let texture = p.tex.as_ref().map(|t| {
            *ids.entry(Arc::as_ptr(t)).or_insert_with(|| {
                textures.push((t.img.width, t.img.height, STANDARD.encode(&t.img.pixels)));
                textures.len() - 1
            })
        });
        let key = (p.ground, texture, p.repeat, p.flip, p.alpha);
        let id = *batches.entry(key).or_insert_with(|| {
            meshes.push(Mesh {
                ground: p.ground,
                texture,
                repeat: p.repeat,
                flip: p.flip,
                alpha: p.alpha,
                points: Vec::new(),
            });
            meshes.len() - 1
        });
        for v in p.v {
            let [x, y, z] = v.p.map(|a| a / TILE);
            let [r, g, b] = if p.vertex_color { v.c } else { [1.; 3] };
            meshes[id].points.push([x, y, z, v.uv[0], v.uv[1], r, g, b]);
        }
    }
    Ok(View {
        meshes,
        textures,
        focus: orbit_focus(bridge, zone),
    })
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    #[ignore = "requires local game data"]
    fn zone_view() {
        let data = std::env::var_os("DATA")
            .map(std::path::PathBuf::from)
            .or_else(crate::data_root::eidos_default)
            .unwrap();
        let source = crate::source::open(&data).1.unwrap();
        let project = std::env::var_os("MOD")
            .map(|p| Arc::new(crate::project::Project::open(std::path::Path::new(&p)).unwrap()));
        let bridge = Bridge::new(source).with_project(project);
        let zone = std::env::var("ZONE")
            .unwrap_or_else(|_| "389".into())
            .parse()
            .unwrap();
        let scene = view(&bridge, zone, 0, 12.).unwrap();
        assert!(scene.meshes.iter().any(|m| m.ground && m.texture.is_some()));
        assert!(scene.meshes.iter().all(|m| m.points.len() % 3 == 0));
        if zone == 389 {
            assert!(scene.meshes.iter().any(|m| !m.ground));
        }
    }
}
