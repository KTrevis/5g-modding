//! Regional map source shared by the live editor and kenon-map.
//! Integer references are zone IDs. Coordinates are native Town Map pixels.
use serde::{Deserialize, Serialize};
use std::collections::{BTreeMap, BTreeSet};
use std::fs;
use std::path::Path;

type Result<T> = std::result::Result<T, Box<dyn std::error::Error>>;
const W: i32 = 256;
const H: i32 = 168;
type Point = [i32; 2];

#[derive(Deserialize)]
struct Limits {
    zones: usize,
    markers: usize,
    points: usize,
    towns: usize,
}

#[derive(Deserialize, Clone, Copy)]
#[serde(untagged)]
enum Position {
    Pixel(Point),
    Zone(usize),
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Marker {
    zone: usize,
    at: Position,
    #[serde(default)]
    outdoor: bool,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Arrival {
    zone: usize,
    building: usize,
    bit: u32,
    name: String,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Island {
    zone: usize,
    shore: Vec<[i32; 3]>,
    event: bool,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Ring {
    at: Position,
    radius: i32,
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Region {
    pub id: String,
    start_zone: Option<usize>,
    markers: Vec<Marker>,
    roads: Vec<Vec<Position>>,
    #[serde(default)]
    landmarks: Vec<Position>,
    #[serde(default)]
    rings: Vec<Ring>,
    #[serde(default)]
    islands: Vec<Island>,
    arrivals: Vec<Arrival>,
}

#[derive(Serialize, Deserialize)]
pub struct Zone {
    pub zone: usize,
    pub name: String,
    pub origin_x: usize,
    pub origin_z: usize,
    #[serde(skip_deserializing)]
    pub doors: Vec<(usize, usize, usize)>,
}

/// The editor and offline checks use the last published matrix origins.
/// During compilation the CLI supplies fresh origins directly.
pub fn published_zones(project: &Path) -> Result<Vec<Zone>> {
    #[derive(Deserialize)]
    struct Door {
        kind: String,
        at: [usize; 2],
        to: [usize; 2],
    }
    #[derive(Deserialize)]
    struct Plan {
        zone: usize,
        name: String,
        #[serde(default)]
        warps: Vec<Door>,
    }
    let mut zones: Vec<Zone> = serde_json::from_slice(&fs::read(project.join("zones.json"))?)?;
    let mut index: BTreeMap<_, _> = zones.iter_mut().map(|z| (z.zone, z)).collect();
    for file in fs::read_dir(project.join("plans"))? {
        let path = file?.path();
        if path.extension().is_none_or(|s| s != "json") {
            continue;
        }
        let plan: Plan = serde_json::from_slice(&fs::read(path)?)?;
        let zone = index
            .remove(&plan.zone)
            .ok_or_else(|| format!("Unknown or duplicate zone {}", plan.zone))?;
        zone.name = plan.name;
        zone.doors = plan
            .warps
            .into_iter()
            .filter(|w| w.kind == "door")
            .map(|w| (w.to[0], w.at[0], w.at[1]))
            .collect();
    }
    if !index.is_empty() {
        return Err("Kenon zone index is stale".into());
    }
    Ok(zones)
}

struct Canvas(Vec<u8>);
impl Canvas {
    fn pixel(&mut self, x: i32, y: i32, color: u32) -> Result<()> {
        if !(0..W).contains(&x) || !(0..H).contains(&y) {
            return Err(format!("Drawing outside map at {x},{y}").into());
        }
        let start = ((y * W + x) * 4) as usize;
        self.0[start..start + 4].copy_from_slice(&((color << 8) | 255).to_be_bytes());
        Ok(())
    }

    fn circle(&mut self, [x, y]: Point, r: i32, color: u32, offset: i32) -> Result<()> {
        if !(1..=32).contains(&r) {
            return Err("Invalid marker radius".into());
        }
        for i in -r..r {
            for j in -r..r {
                // Half-pixel centres keep the rings symmetrical on the even-sized grid.
                if (2 * i + 1).pow(2) + (2 * j + 1).pow(2) <= (2 * r).pow(2) {
                    self.pixel(x + i, y + j + offset, color)?;
                }
            }
        }
        Ok(())
    }

    fn track(&mut self, [x, y]: Point, [u, v]: Point, offset: i32, color: u32) -> Result<()> {
        let n = (x - u).abs().max((y - v).abs());
        if n == 0 {
            return Err("Two adjacent road vertices coincide".into());
        }
        for i in 0..=n {
            let a = (x as f64 + ((u - x) * i) as f64 / n as f64).round() as i32;
            let b = (y as f64 + ((v - y) * i) as f64 / n as f64).round() as i32 + offset;
            for dx in 0..2 {
                for dy in 0..2 {
                    self.pixel(a - dx, b - dy, color)?;
                }
            }
        }
        Ok(())
    }
}

pub struct Generated {
    pub pixels: Vec<u8>,
    markers: String,
    geography: String,
    id: String,
}

impl Generated {
    pub fn publish(&self, dest: &Path, check: bool) -> Result<()> {
        for (file, bytes) in [
            (format!("{}.rgba", self.id), self.pixels.as_slice()),
            (format!("{}.txt", self.id), self.markers.as_bytes()),
            ("geography.lua".to_owned(), self.geography.as_bytes()),
        ] {
            let path = dest.join(&file);
            if check {
                if fs::read(path)? != bytes {
                    return Err(format!("Outdated {file}").into());
                }
            } else {
                fs::write(path, bytes)?;
            }
        }
        Ok(())
    }
}

impl Region {
    pub fn compile(&self, project: &Path, zones: &[Zone]) -> Result<Generated> {
        if self.id.is_empty()
            || self.id.len() >= 24
            || !self
                .id
                .bytes()
                .all(|c| c.is_ascii_lowercase() || c.is_ascii_digit() || matches!(c, b'-' | b'_'))
        {
            return Err("Invalid region ID".into());
        }
        let limits: Limits =
            serde_json::from_str(include_str!("../../../maps/region-limits.json"))?;
        let index: BTreeMap<_, _> = zones.iter().map(|z| (z.zone, z)).collect();
        if zones.len() > limits.zones
            || index.len() != zones.len()
            || index.keys().any(|&id| id >= 65535)
        {
            return Err(format!("Expected up to {} unique zone IDs", limits.zones).into());
        }
        if self.markers.len() > limits.markers || self.arrivals.len() > limits.towns {
            return Err(format!(
                "Maximum {} markers and {} Fly destinations",
                limits.markers, limits.towns
            )
            .into());
        }
        let mut points = BTreeMap::new();
        let mut outdoor = BTreeSet::new();
        for m in &self.markers {
            if !index.contains_key(&m.zone) || points.insert(m.zone, m.at).is_some() {
                return Err(format!("Unknown or duplicate marker {}", m.zone).into());
            }
            if m.outdoor {
                outdoor.insert(m.zone);
            }
        }
        let at = |mut p: Position| -> Result<Point> {
            for _ in 0..=points.len() {
                match p {
                    Position::Pixel([x, y]) if (0..W).contains(&x) && (0..H).contains(&y) => {
                        return Ok([x, y]);
                    }
                    Position::Pixel([x, y]) => {
                        return Err(format!("Invalid map position {x},{y}").into());
                    }
                    Position::Zone(id) => {
                        p = *points
                            .get(&id)
                            .ok_or_else(|| format!("Missing marker {id}"))?
                    }
                }
            }
            Err("Circular marker references".into())
        };
        let mut unique = BTreeSet::new();
        let mut markers = String::new();
        for m in &self.markers {
            let [x, y] = at(m.at)?;
            unique.insert([x, y]);
            let name = &index[&m.zone].name;
            if name.trim().is_empty() || name.len() > 63 || name.contains(['\n', '\r', '\0']) {
                return Err(format!("Invalid marker label for {}", m.zone).into());
            }
            markers.push_str(&format!("{} {x} {y} {name}\n", m.zone));
        }
        if unique.len() > limits.points {
            return Err(format!("Maximum {} distinct map positions", limits.points).into());
        }
        let mut bits = 0;
        let mut cells = BTreeSet::new();
        let mut towns = String::new();
        for arrival in &self.arrivals {
            let Arrival {
                zone,
                building,
                bit,
                name,
            } = arrival;
            if !bit.is_power_of_two()
                || bits & bit != 0
                || name.trim().is_empty()
                || name.chars().any(char::is_control)
            {
                return Err(format!("Invalid Fly name or duplicate visit bit for {zone}").into());
            }
            bits |= bit;
            if !cells.insert(at(Position::Zone(*zone))?) {
                return Err(format!("Overlapping Fly marker {zone}").into());
            }
            let z = index[zone];
            let mut doors = z.doors.iter().filter(|d| d.0 == *building);
            let (_, x, y) = doors
                .next()
                .ok_or_else(|| format!("No door from {zone} to {building}"))?;
            if !index.contains_key(building) || doors.next().is_some() {
                return Err(format!(
                    "Expected one door from {zone} to a known building {building}"
                )
                .into());
            }
            let x = u16::try_from(z.origin_x + x)?;
            let y = u16::try_from(z.origin_z + y + 1)?;
            outdoor.insert(*zone);
            towns.push_str(&format!(
                "    {{zone={zone}, bit={bit}, name={}, x={x}, z={y}}},\n",
                serde_json::to_string(name)?
            ));
        }
        let mut geography =
            String::from("-- Generated by Kenon from region.json and zone plans.\nreturn {\n");
        if let Some(start) = self.start_zone {
            if !self.arrivals.iter().any(|a| a.zone == start) {
                return Err(format!("Starting zone {start} must be a Fly destination").into());
            }
            geography.push_str(&format!("  startZone = {start},\n"));
        }
        geography.push_str("  zones = {\n");
        let ids = index.keys().map(|id| id.to_string()).collect::<Vec<_>>();
        for row in ids.chunks(16) {
            geography.push_str(&format!("    {},\n", row.join(",")));
        }
        let outside = outdoor
            .iter()
            .map(|id| id.to_string())
            .collect::<Vec<_>>()
            .join(",");
        geography.push_str(&format!(
            "  }},\n  outdoor = {{{outside}}},\n  towns = {{\n{towns}  }},\n}}\n"
        ));

        let mut canvas = Canvas(fs::read(project.join(format!("{}-terrain.rgba", self.id)))?);
        if canvas.0.len() != (W * H * 4) as usize {
            return Err("Invalid terrain size".into());
        }
        const GOLD: u32 = 0xffc64a;
        const SHADOW: u32 = 0x28251c;
        for (offset, color) in [(2, SHADOW), (0, GOLD)] {
            for road in &self.roads {
                if road.len() < 2 {
                    return Err("Roads need at least two vertices".into());
                }
                for segment in road.windows(2) {
                    canvas.track(at(segment[0])?, at(segment[1])?, offset, color)?;
                }
            }
        }
        for (p, r) in self
            .arrivals
            .iter()
            .map(|a| (Position::Zone(a.zone), 6))
            .chain(self.rings.iter().map(|r| (r.at, r.radius)))
        {
            let pos = at(p)?;
            canvas.circle(pos, r, SHADOW, 2)?;
            canvas.circle(pos, r, GOLD, 0)?;
            canvas.circle(pos, r - 2, 0x695a4a, 0)?;
        }
        for &p in &self.landmarks {
            let pos = at(p)?;
            canvas.circle(pos, 3, 0x153421, 2)?;
            canvas.circle(pos, 3, 0x94bd39, 0)?;
            canvas.circle(pos, 2, 0x187342, 0)?;
        }
        for island in &self.islands {
            let [x, y] = at(Position::Zone(island.zone))?;
            for (margin, color) in [(2, 0x126880), (1, 0x8db993), (0, 0x187342)] {
                for &[dx, dy, r] in &island.shore {
                    if dx.unsigned_abs() > 256 || dy.unsigned_abs() > 168 || !(1..=30).contains(&r)
                    {
                        return Err("Invalid island shape".into());
                    }
                    canvas.circle([x + dx, y + dy], r + margin, color, 0)?;
                }
            }
            canvas.circle([x, y], 2, SHADOW, 1)?;
            canvas.circle([x, y], 2, if island.event { 0x94bd39 } else { GOLD }, 0)?;
        }
        Ok(Generated {
            pixels: canvas.0,
            markers,
            geography,
            id: self.id.clone(),
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::{Value, json};

    fn project() -> std::path::PathBuf {
        Path::new(env!("CARGO_MANIFEST_DIR")).join("../../maps")
    }

    fn source() -> Value {
        serde_json::from_slice(&fs::read(project().join("region.json")).unwrap()).unwrap()
    }

    fn compile(data: Value, zones: &[Zone]) -> Result<Generated> {
        serde_json::from_value::<Region>(data)?.compile(&project(), zones)
    }

    #[test]
    fn regional_layers_match_game_and_follow_their_anchors() {
        let zones = published_zones(&project()).unwrap();
        let data = source();
        let game = compile(data.clone(), &zones).unwrap();
        game.publish(&project().join("../mods/kanto"), true)
            .unwrap();

        let mut edited = data.clone();
        let league = edited["markers"]
            .as_array_mut()
            .unwrap()
            .iter_mut()
            .find(|m| m["zone"] == 754)
            .unwrap();
        league["at"] = json!([61, 84]);
        let moved = compile(edited, &zones).unwrap();
        assert!(moved.markers.contains("755 61 84 "));
        assert_ne!(moved.pixels, game.pixels);
        assert_eq!(moved.geography, game.geography);

        let mut edited = data.clone();
        edited["roads"][0][1] = json!([85, 94]);
        let rerouted = compile(edited, &zones).unwrap();
        assert_ne!(rerouted.pixels, game.pixels);
        assert_eq!(rerouted.markers, game.markers);

        let mut edited = data;
        edited["markers"][1]["outdoor"] = json!(false);
        edited["arrivals"][0]["building"] = json!(433);
        let moved = compile(edited, &zones).unwrap();
        assert!(moved.geography.contains("outdoor = {428,434,"));
        assert!(moved.geography.contains("x=54, z=269"));
    }

    #[test]
    fn starting_town_must_have_a_landing_even_when_its_bit_is_reused() {
        let zones = published_zones(&project()).unwrap();
        let mut data = source();
        let start = data["start_zone"].clone();
        let arrivals = data["arrivals"].as_array_mut().unwrap();
        let i = arrivals.iter().position(|a| a["zone"] == start).unwrap();
        let removed = arrivals.remove(i);
        arrivals[0]["bit"] = removed["bit"].clone();
        assert!(
            compile(data, &zones)
                .err()
                .unwrap()
                .to_string()
                .contains("Starting zone")
        );
    }

    #[test]
    fn invalid_anchors_destinations_and_limits_are_rejected() {
        let zones = published_zones(&project()).unwrap();
        let data = source();
        for (path, bad) in [
            ("/markers/0/at", json!(428)),
            ("/markers/0/at", json!([256, 1])),
            ("/roads/0/1", json!(1)),
            ("/arrivals/0/bit", json!(2)),
            ("/arrivals/0/building", json!(439)),
            ("/arrivals/1/zone", json!(428)),
        ] {
            let mut edited = data.clone();
            *edited.pointer_mut(path).unwrap() = bad;
            assert!(compile(edited, &zones).is_err(), "{path}");
        }
        let limits: Limits =
            serde_json::from_str(include_str!("../../../maps/region-limits.json")).unwrap();
        for (key, n) in [("markers", limits.markers), ("arrivals", limits.towns)] {
            let mut edited = data.clone();
            edited[key] = Value::Array(vec![data[key][0].clone(); n + 1]);
            assert!(compile(edited, &zones).is_err());
        }
        let mut edited = data;
        edited["markers"] = Value::Array(
            zones
                .iter()
                .take(limits.points + 1)
                .enumerate()
                .map(|(i, z)| json!({"zone":z.zone,"at":[i%256,i/256]}))
                .collect(),
        );
        let err = compile(edited, &zones).err().unwrap().to_string();
        assert!(err.contains("distinct map positions"), "{err}");
    }
}
