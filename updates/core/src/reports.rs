//! The native collector writes a small, versioned record, never stderr or a dump.
//! Only the launcher owns the DSN and network. Keep the event ID across retries.
use anyhow::{ensure, Context, Result};
use ring::digest::{digest, SHA256};
use serde_json::json;
use std::{
    fs,
    path::Path,
    sync::Mutex,
    time::{Duration, SystemTime, UNIX_EPOCH},
};
use url::Url;

// Only a deliberately configured build may post to a self-hosted origin.
// Never accept an override from a mod, player profile or runtime environment.
const GLITCHTIP: Option<&str> = option_env!("KANTO_GLITCHTIP_DSN");
const DSN: &str = match GLITCHTIP {
    Some(dsn) if !dsn.is_empty() => dsn,
    _ => match option_env!("KANTO_SENTRY_DSN") {
        Some(s) => s,
        None => "",
    },
};
#[derive(Clone, Copy, serde::Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Policy {
    enabled: bool,
    lua: bool,
    freeze: bool,
    location: bool,
    context: bool,
    pub history: usize,
}

// Older signed manifests predate remote controls.
impl Default for Policy {
    fn default() -> Self {
        Self {
            enabled: true,
            lua: true,
            freeze: true,
            location: true,
            context: true,
            history: 50,
        }
    }
}

static WORKER: Mutex<Option<std::thread::JoinHandle<Policy>>> = Mutex::new(None);

fn endpoint(dsn: &str) -> Result<Url> {
    checked_endpoint(dsn, GLITCHTIP)
}

fn checked_endpoint(dsn: &str, configured: Option<&str>) -> Result<Url> {
    let mut url = Url::parse(dsn)?;
    let host = url.host_str().unwrap_or("");
    ensure!(url.query().is_none() && url.fragment().is_none());
    ensure!(
        (url.scheme() == "https"
            && (host.ends_with(".ingest.de.sentry.io")
                || (configured == Some(dsn) && !host.is_empty())))
            || (cfg!(test) && host == "127.0.0.1" && url.scheme() == "http")
    );
    // A self-hosted DSN can include the dashboard mount before the project ID.
    let (prefix, project) = url
        .path()
        .trim_end_matches('/')
        .rsplit_once('/')
        .context("missing project")?;
    ensure!(
        prefix.is_empty()
            || (configured == Some(dsn)
                && prefix[1..].split('/').all(|part| !part.is_empty()
                    && part
                        .bytes()
                        .all(|c| c.is_ascii_alphanumeric() || b"-_.".contains(&c))))
    );
    let path = format!("{prefix}/api/{project}/envelope/");
    let key = url.username().to_owned();
    ensure!(
        !project.is_empty()
            && project.bytes().all(|c| c.is_ascii_digit())
            && !key.is_empty()
            && key.bytes().all(|c| c.is_ascii_hexdigit())
            && url.password().is_none()
    );
    url.set_username("")
        .map_err(|_| anyhow::anyhow!("invalid key"))?;
    url.set_path(&path);
    url.set_query(Some(&format!("sentry_key={key}&sentry_version=7")));
    Ok(url)
}

pub fn start(profile: &Path, version: &str, revision: u64, mods_git: &str, settings: Policy) {
    let config = profile.join("report-build");
    if !settings.enabled || endpoint(DSN).is_err() {
        let _ = fs::remove_file(config);
        return;
    }
    let mods = if valid_revision(mods_git) {
        mods_git
    } else {
        "unknown"
    };
    let _ = fs::write(config, format!("{version}+{revision}|{mods}"));
    let dir = profile.join("reports");
    if let Ok(mut worker) = WORKER.lock() {
        if worker.as_ref().is_some_and(|w| !w.is_finished()) {
            return;
        }
        *worker = std::thread::Builder::new()
            .name("reports".into())
            .spawn(move || {
                let _ = drain(&dir, DSN, settings);
                settings
            })
            .ok();
    }
}

// Windows owns the game process and can drain again after the child exits.
#[no_mangle]
pub extern "C" fn kanto_reports_finish() {
    let _ = std::panic::catch_unwind(|| {
        if let Ok(mut worker) = WORKER.lock() {
            if let Some(w) = worker.take() {
                if let Ok(settings) = w.join() {
                    let _ = drain(Path::new("profile/reports"), DSN, settings);
                }
            }
        }
    });
}

fn now() -> u64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap_or_default()
        .as_secs()
}
fn delay(r: &ureq::Response) -> u64 {
    let seconds = |v: &str| {
        v.trim()
            .parse::<f64>()
            .ok()
            .filter(|n| n.is_finite() && *n >= 0.)
            .map(|n| n.ceil() as u64)
    };
    let limits = r
        .header("X-Sentry-Rate-Limits")
        .unwrap_or("")
        .split(',')
        .filter_map(|s| seconds(s.split(':').next()?))
        .max();
    limits
        .into_iter()
        .chain(r.header("Retry-After").and_then(seconds))
        .max()
        .unwrap_or(if r.status() == 429 { 60 } else { 0 })
}

fn valid_revision(value: &str) -> bool {
    let sha = value.strip_suffix("-dirty").unwrap_or(value);
    value == "unknown" || (sha.len() == 40 && sha.bytes().all(|c| c.is_ascii_hexdigit()))
}

fn event_name(code: u32, value: u32) -> Result<&'static str> {
    Ok(match code {
        1 => "game.new",
        3 => "save.done",
        4 => "save.load",
        10 => "route.change",
        11 => "map.warp",
        13 => "trainer.spotted",
        14 => "npc.talk",
        15 => "menu.open",
        30 => "encounter.wild",
        31 => "encounter.static",
        32 => "encounter.trainer",
        70 => "battle.start",
        73 => "battle.switch",
        74 => "battle.escape",
        75 => "battle.move",
        77 => "battle.faint",
        80 => "battle.end",
        81 => "whiteout",
        110 => "badge.get",
        113 => "battle.turn",
        114 => "script.done",
        200 => "map.enter",
        201 => {
            if value == 1 {
                "field.ready"
            } else {
                "field.leave"
            }
        }
        202 => {
            if value == 1 {
                "scene.start"
            } else {
                "scene.end"
            }
        }
        203 => match value {
            1 => "dialogue.message",
            2 => "dialogue.ask",
            3 => "dialogue.choose",
            4 => "dialogue.input",
            5 => "party.choose",
            _ => anyhow::bail!("unknown action"),
        },
        204 => "session.start",
        205 => "flag.set",
        206 => "flag.clear",
        _ => anyhow::bail!("unknown event"),
    })
}

// Older clients wrote only the position. Never forward a raw context string.
fn add_context(event: &mut serde_json::Value, context: &str, limit: usize) -> Result<()> {
    let fields = context.split('|').collect::<Vec<_>>();
    let [git, mods, scene, script, flags, state, history] = fields.as_slice() else {
        anyhow::bail!("invalid context")
    };
    ensure!(valid_revision(git) && valid_revision(mods));
    ensure!(
        scene.len() <= 80
            && scene
                .bytes()
                .all(|c| c.is_ascii_alphanumeric() || b"_-".contains(&c))
    );
    if *script != "-" {
        let (file, line) = script.split_once(':').context("script")?;
        ensure!(
            file.len() <= 110
                && file.ends_with(".lua")
                && file
                    .bytes()
                    .all(|c| c.is_ascii_alphanumeric() || b"_.-".contains(&c))
        );
        ensure!(line.parse::<u32>()? > 0);
    }
    ensure!(*flags == "-" || (flags.len() <= 128 && flags.bytes().all(|c| b"012".contains(&c))));
    let numbers = state
        .split(',')
        .map(str::parse::<u32>)
        .collect::<Result<Vec<_>, _>>()?;
    let [ready, battle, turn, opcode, pc, frame] = numbers.as_slice() else {
        anyhow::bail!("invalid state")
    };
    ensure!(*ready <= 1 && *battle <= 1);
    let mut trail = Vec::new();
    for item in history.split_terminator(',') {
        let parts = item
            .split(':')
            .map(str::parse::<u32>)
            .collect::<Result<Vec<_>, _>>()?;
        let [tick, code, value] = parts.as_slice() else {
            anyhow::bail!("invalid history")
        };
        ensure!(trail.len() < 50 && tick <= frame);
        let name = event_name(*code, *value)?;
        trail.push(json!({"category":"game","message":name,"data":{"frame":tick,"value":value}}));
    }
    event["tags"]["engine_git"] = json!(git);
    event["tags"]["mods_git"] = json!(mods);
    event["extra"]["game"] = json!({"scene":scene, "script":script, "quest_phases":flags,
        "field_ready":*ready==1,"battle":*battle==1,"turn":turn,"last_opcode":opcode,
        "last_script_pc":pc,"frame":frame});
    if limit == 0 {
        return Ok(());
    }
    trail.drain(..trail.len().saturating_sub(limit));
    // Retain a copy for servers that discard the breadcrumbs interface.
    event["extra"]["history"] = json!(trail);
    event["breadcrumbs"] = json!({"values":trail});
    Ok(())
}

fn envelope(raw: &[u8], id: &str, consent: &str, settings: Policy) -> Result<Vec<u8>> {
    let mut fields = raw.splitn(10, |b| *b == b'\n');
    let mut next = || -> Result<&str> {
        Ok(std::str::from_utf8(
            fields.next().context("missing field")?,
        )?)
    };
    let version = next()?;
    ensure!(next()? == consent);
    let release = next()?;
    let build = next()?;
    let platform = next()?;
    let kind = next()?;
    let location = next()?;
    let trace = next()?;
    let hashes = next()?;
    let payload = fields.next().context("missing payload")?;
    match version {
        // Old automatic records end in two newlines. Never accept legacy feedback.
        "K1" => ensure!(hashes.is_empty() && payload.is_empty()),
        "K2" => ensure!(kind == "lua" && consent.starts_with("v2:") && !trace.is_empty()),
        _ => anyhow::bail!("unknown report version"),
    }
    let safe = |s: &str| {
        s.len() <= 128
            && s.bytes()
                .all(|c| c.is_ascii_alphanumeric() || b"._+-".contains(&c))
    };
    ensure!(safe(release) && safe(build) && safe(platform) && safe(kind));
    ensure!(
        matches!(kind, "lua" | "freeze") || kind.starts_with("trap-") || kind.starts_with("fault-")
    );
    ensure!(
        settings.enabled
            && (kind != "lua" || settings.lua)
            && (kind != "freeze" || settings.freeze)
    );
    let (location, context) = location
        .split_once('|')
        .map_or((location, None), |(p, c)| (p, Some(c)));
    let mut pos = location.split_whitespace();
    let mut coord = || {
        pos.next()
            .context("position")?
            .parse::<i32>()
            .context("number")
    };
    let (zone, x, y, z) = (coord()?, coord()?, coord()?, coord()?);
    let quest = pos.next().unwrap_or("-");
    ensure!(safe(quest) && pos.next().is_none() && trace.len() < 2048);
    let frames = trace
        .split_whitespace()
        .map(|f| {
            if kind == "lua" {
                let (file, line) = f.split_once(':').context("lua frame")?;
                ensure!(safe(file) && file.ends_with(".lua"));
                Ok(json!({"filename":file,"lineno":line.parse::<u32>()?,"in_app":true}))
            } else {
                ensure!(f.starts_with("0x") && u64::from_str_radix(&f[2..], 16).is_ok());
                Ok(json!({"instruction_addr":f,"addr_mode":"rel:0"}))
            }
        })
        .collect::<Result<Vec<_>>>()?;
    let group = match kind {
        "lua" => trace
            .split_whitespace()
            .take(3)
            .collect::<Vec<_>>()
            .join(" "),
        "freeze" => zone.to_string(),
        _ if kind.starts_with("fault-") => {
            trace.split_whitespace().next().unwrap_or("-").to_owned()
        }
        _ => trace
            .split_whitespace()
            .skip(2)
            .take(4)
            .collect::<Vec<_>>()
            .join(" "),
    };
    let mut event = json!({"event_id":id,"platform":"native","environment":"playtest",
        "release":format!("kanto@{release}"),"tags":{"kind":kind,"build":build,"platform":platform},
        "level":"error","message":kind,
        "fingerprint":["kanto",kind,group],"extra":{"trace":trace}});
    if settings.location {
        event["tags"]["zone"] = json!(zone.to_string());
        event["extra"] = json!({"map":zone,"x":x,"y":y,"z":z,"quest":quest,"trace":trace});
    } else if kind == "freeze" {
        event["fingerprint"] = json!(["kanto", kind]);
    }
    if let Some(context) = context.filter(|_| settings.context) {
        add_context(&mut event, context, settings.history)?;
    }
    if version == "K2" {
        let hashes = hashes.split(' ').collect::<Vec<_>>();
        ensure!(hashes.len() == frames.len() && hashes.len() <= 48);
        let mut scripts = Vec::new();
        for (frame, hash) in trace.split_whitespace().zip(hashes) {
            if hash != "-" {
                ensure!(hash.len() == 64 && hash.bytes().all(|c| c.is_ascii_hexdigit()));
                scripts.push(json!({"frame":frame,"sha256":hash}));
            }
        }
        event["extra"]["lua_scripts"] = json!(scripts);
        let (&flag, bytes) = payload.split_first().context("missing Lua status")?;
        match flag {
            b'-' => ensure!(bytes.is_empty()),
            b'M' | b'T' => {
                ensure!(bytes.len() <= 8192 && (flag != b'T' || bytes.len() == 8192));
                event["extra"]["lua_truncated"] = json!(flag == b'T');
                if let Ok(message) = std::str::from_utf8(bytes) {
                    event["message"] = json!(message);
                } else {
                    // Lua strings are arbitrary bytes. Preserve them without lossy conversion.
                    event["extra"]["lua_message_hex"] = json!(hex::encode(bytes));
                    event["message"] = json!(String::from_utf8_lossy(bytes));
                }
            }
            _ => anyhow::bail!("unknown Lua status"),
        }
    }
    if !frames.is_empty() {
        event["exception"] = json!({"values":[{"type":kind,"value":event["message"],"stacktrace":{"frames":frames.iter().rev().collect::<Vec<_>>()}}]});
    }
    let body = format!(
        "{}\n{}\n{event}\n",
        json!({"event_id":id}),
        json!({"type":"event"})
    )
    .into_bytes();
    Ok(body)
}

fn drain(dir: &Path, dsn: &str, settings: Policy) -> Result<()> {
    let url = endpoint(dsn)?;
    let policy = dir.join("consent");
    let consent = fs::read_to_string(&policy)?;
    let token = consent.strip_prefix("v2:").unwrap_or(&consent);
    ensure!(token.len() == 16 && token.bytes().all(|c| c.is_ascii_hexdigit()));
    // Launchers sharing a profile must never send the same pending batch.
    // The OS releases this lock even when the game is terminated.
    let lease = fs::OpenOptions::new()
        .create(true)
        .truncate(false)
        .write(true)
        .open(dir.join("sending.lock"))?;
    lease.try_lock()?;
    let retry = dir.join("retry");
    if fs::read_to_string(&retry)
        .ok()
        .and_then(|s| s.parse::<u64>().ok())
        .unwrap_or(0)
        > now()
    {
        return Ok(());
    }
    let agent = ureq::AgentBuilder::new()
        .redirects(0)
        .timeout(Duration::from_secs(4))
        .build();
    let mut paths = fs::read_dir(dir)?
        .flatten()
        .map(|e| e.path())
        .filter(|p| p.extension().is_some_and(|x| x == "evt"))
        .collect::<Vec<_>>();
    paths.sort();
    for path in paths {
        let meta = path.symlink_metadata()?;
        if !meta.is_file() {
            continue;
        }
        if meta.len() > 16384 {
            fs::remove_file(path)?;
            continue;
        }
        let raw = fs::read(&path)?;
        let id = hex::encode(
            &digest(&SHA256, path.file_name().unwrap().as_encoded_bytes()).as_ref()[..16],
        );
        let Ok(body) = envelope(&raw, &id, &consent, settings) else {
            fs::remove_file(path)?;
            continue;
        };
        if fs::read_to_string(&policy)? != consent {
            break;
        }
        let response = match agent
            .post(url.as_str())
            .set("Content-Type", "application/x-sentry-envelope")
            .send_bytes(&body)
        {
            Ok(r) | Err(ureq::Error::Status(_, r)) => r,
            Err(e) => return Err(e.into()),
        };
        let pause = delay(&response);
        if pause > 0 {
            fs::write(&retry, now().saturating_add(pause).to_string())?;
        }
        if (200..300).contains(&response.status()) || matches!(response.status(), 400 | 413 | 422) {
            fs::remove_file(path)?;
        } else {
            break;
        }
        if pause > 0 {
            break;
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::{
        io::{BufRead, BufReader, Read, Write},
        net::TcpListener,
        thread,
    };
    const YES: &str = "0123456789abcdef";
    const SAMPLE:&str="K1\n0123456789abcdef\n20261001+7\nab01\nmacOS\nlua\n42 1 2 3 parcel\nparcel.lua:23 main.lua:4\n\n";

    fn server(reply: &'static str) -> (String, thread::JoinHandle<Vec<u8>>) {
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let dsn = format!("http://abc@{}/42", listener.local_addr().unwrap());
        (
            dsn,
            thread::spawn(move || {
                let (mut socket, _) = listener.accept().unwrap();
                let mut reader = BufReader::new(&socket);
                let mut headers = String::new();
                while !headers.ends_with("\r\n\r\n") {
                    assert!(reader.read_line(&mut headers).unwrap() > 0);
                }
                let h = headers.to_lowercase();
                assert!(h.starts_with("post /api/42/envelope/?sentry_key=abc&sentry_version=7 "));
                assert!(h.contains("application/x-sentry-envelope"));
                let n = h
                    .lines()
                    .find_map(|s| s.strip_prefix("content-length: "))
                    .unwrap()
                    .parse()
                    .unwrap();
                let mut body = vec![0; n];
                reader.read_exact(&mut body).unwrap();
                write!(
                    socket,
                    "HTTP/1.1 {reply}\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
                )
                .unwrap();
                body
            }),
        )
    }

    #[test]
    fn discard_legacy_feedback_without_network() -> Result<()> {
        let tmp = tempfile::tempdir()?;
        let dir = tmp.path();
        fs::write(dir.join("consent"), YES)?;
        let manual = SAMPLE
            .replace("\nlua\n", "\nfeedback\n")
            .replace("parcel.lua:23 main.lua:4", "");
        fs::write(dir.join("1.evt"), &manual)?;
        fs::write(dir.join("2.evt"), format!("{manual}{}", "x".repeat(4096)))?;
        fs::write(
            dir.join("3.evt"),
            manual.replace("\n\n\n", "\n\nPrivate note\n"),
        )?;
        drain(dir, "http://abc@127.0.0.1:0/42", Policy::default())?;
        assert!(!fs::read_dir(dir)?
            .flatten()
            .any(|entry| entry.path().extension().is_some_and(|ext| ext == "evt")));
        Ok(())
    }

    #[test]
    fn offline_errors_retry_and_consent() -> Result<()> {
        let tmp = tempfile::tempdir()?;
        let dir = tmp.path();
        let file = dir.join("1.evt");
        fs::write(&file, SAMPLE)?;
        let (dsn, received) = server("503 Unavailable");
        assert!(drain(dir, &dsn, Policy::default()).is_err());
        fs::write(dir.join("consent"), "no")?;
        assert!(drain(dir, &dsn, Policy::default()).is_err());
        fs::write(dir.join("consent"), YES)?;
        assert!(drain(dir, "http://abc@127.0.0.1:0/42", Policy::default()).is_err());
        drain(dir, &dsn, Policy::default())?;
        let original = received.join().unwrap();
        assert!(file.exists());
        let (dsn, received) = server("429 Too Many Requests\r\nRetry-After: 65");
        drain(dir, &dsn, Policy::default())?;
        assert_eq!(received.join().unwrap(), original);
        drain(dir, &dsn, Policy::default())?; // No listener. The persisted cooldown must prevent a request.
        assert!(file.exists());
        fs::remove_file(dir.join("retry"))?;
        let (dsn, received) = server("200 OK\r\nX-Sentry-Rate-Limits: 90:error:organization, 10::");
        drain(dir, &dsn, Policy::default())?;
        assert_eq!(received.join().unwrap(), original);
        assert!(!file.exists());
        assert!(fs::read_to_string(dir.join("retry"))?.parse::<u64>()? >= now() + 88);
        fs::remove_file(dir.join("retry"))?;
        drain(dir, &dsn, Policy::default())?;
        Ok(())
    }

    #[test]
    fn self_hosted_origin_is_pinned() -> Result<()> {
        let dsn = "https://abc@crashes.example.org:8443/1";
        let url = checked_endpoint(dsn, Some(dsn))?;
        assert_eq!(
            url.as_str(),
            "https://crashes.example.org:8443/api/1/envelope/?sentry_key=abc&sentry_version=7"
        );
        assert!(checked_endpoint(dsn, None).is_err());
        assert!(checked_endpoint("https://abc@untrusted.example.org/1", Some(dsn)).is_err());
        let insecure = "http://abc@crashes.example.org/1";
        assert!(checked_endpoint(insecure, Some(insecure)).is_err());
        Ok(())
    }

    #[test]
    fn self_hosted_subpath() -> Result<()> {
        let dsn = "https://abc@reports.example.org/glitch-tip/1";
        let url = checked_endpoint(dsn, Some(dsn))?;
        assert_eq!(
            url.as_str(),
            "https://reports.example.org/glitch-tip/api/1/envelope/?sentry_key=abc&sentry_version=7"
        );
        assert!(checked_endpoint(dsn, None).is_err());
        for invalid in [
            "https://abc@reports.example.org/glitch-tip/",
            "https://abc@reports.example.org/glitch-tip//1",
            "https://abc@reports.example.org/glitch%2ftip/1",
        ] {
            assert!(checked_endpoint(invalid, Some(invalid)).is_err());
        }
        Ok(())
    }

    #[test]
    fn diagnostic_context_is_bounded_and_typed() -> Result<()> {
        let context = "unknown|unknown|lab|test.lua:7|012|1,1,2,3,4,50|0:204:0,49:113:2";
        let record = SAMPLE.replace("parcel\n", &format!("parcel|{context}\n"));
        let bytes = envelope(record.as_bytes(), "a", YES, Policy::default())?;
        let event: serde_json::Value =
            serde_json::from_slice(bytes.split(|c| *c == 10).nth(2).unwrap())?;
        assert_eq!(event["extra"]["game"]["script"], "test.lua:7");
        assert_eq!(event["extra"]["game"]["battle"], true);
        assert_eq!(event["breadcrumbs"]["values"][1]["message"], "battle.turn");
        for bad in [
            record.replace("test.lua", "/Users/Alice/test.lua"),
            record.replace("|012|", "|Alice|"),
            record.replace("49:113", "49:999"),
            record.replace("49:113", "51:113"),
            record.replace("0:204:0,", &"0:204:0,".repeat(50)),
            record.replace("unknown", "bad-revision"),
        ] {
            assert!(envelope(bad.as_bytes(), "a", YES, Policy::default()).is_err());
        }
        Ok(())
    }

    #[test]
    fn report_controls_apply_to_queued_events() -> Result<()> {
        let record = SAMPLE.replace(
            "parcel\n",
            "parcel|unknown|unknown|lab|test.lua:7|012|1,1,2,3,4,50|0:204:0,49:113:2\n",
        );
        let mut policy: Policy = serde_json::from_str(include_str!("../../reports.json"))?;
        let render = |policy| -> Result<serde_json::Value> {
            let bytes = envelope(record.as_bytes(), "a", YES, policy)?;
            Ok(serde_json::from_slice(
                bytes.split(|c| *c == 10).nth(2).unwrap(),
            )?)
        };
        policy.history = 1;
        let event = render(policy)?;
        assert_eq!(event["extra"]["history"].as_array().unwrap().len(), 1);
        assert_eq!(event["breadcrumbs"]["values"][0]["message"], "battle.turn");
        policy.history = 0;
        policy.location = false;
        let event = render(policy)?;
        assert!(event.get("breadcrumbs").is_none());
        assert!(event["extra"].get("history").is_none());
        assert!(event["tags"].get("zone").is_none());
        assert!(event["extra"].get("quest").is_none());
        policy.context = false;
        assert!(render(policy)?["extra"].get("game").is_none());
        policy.lua = false;
        assert!(render(policy).is_err());
        policy.lua = true;
        policy.enabled = false;
        assert!(render(policy).is_err());
        Ok(())
    }

    #[test]
    fn lua_diagnostics_require_new_consent_and_match_frames() -> Result<()> {
        let consent = format!("v2:{YES}");
        let hash = "ab".repeat(32);
        let header = SAMPLE.trim_end().replace("K1", "K2").replace(YES, &consent);
        let message = "parcel.lua:23: échec\nsecond line\0tail";
        let record = format!("{header}\n{hash} -\nM{message}");
        let parse = |raw: &[u8]| -> Result<serde_json::Value> {
            let b = envelope(raw, "a", &consent, Policy::default())?;
            Ok(serde_json::from_slice(
                b.split(|c| *c == 10).nth(2).unwrap(),
            )?)
        };
        let event = parse(record.as_bytes())?;
        assert_eq!(event["message"], message);
        assert_eq!(event["exception"]["values"][0]["value"], message);
        assert_eq!(
            event["extra"]["lua_scripts"],
            json!([{"frame":"parcel.lua:23","sha256":hash}])
        );
        assert_eq!(
            event["fingerprint"],
            json!(["kanto", "lua", "parcel.lua:23 main.lua:4"])
        );
        assert!(envelope(
            record.replace(&consent, YES).as_bytes(),
            "a",
            YES,
            Policy::default()
        )
        .is_err());
        for malformed in [
            record.replace("lua\n", "freeze\n"),
            record.replace(&hash, "bad"),
            record.replace(" -\n", "\n"),
            record.replace(message, &"x".repeat(8193)),
            record.replace("\nM", "\nT"),
        ] {
            assert!(parse(malformed.as_bytes()).is_err());
        }
        let prefix = format!("{header}\n{hash} -\n");
        assert_eq!(parse(format!("{prefix}-").as_bytes())?["message"], "lua");
        assert_eq!(
            parse(format!("{prefix}T{}", "a".repeat(8192)).as_bytes())?["extra"]["lua_truncated"],
            true
        );
        let mut binary = format!("{prefix}M").into_bytes();
        binary.push(255);
        assert_eq!(parse(&binary)?["extra"]["lua_message_hex"], "ff");
        Ok(())
    }

    #[test]
    fn allowlist_and_grouping() -> Result<()> {
        for dsn in [
            "",
            "http://abc@o1.ingest.de.sentry.io/1",
            "https://abc@example.org/1",
            "https://abc@o1.ingest.us.sentry.io/1",
        ] {
            assert!(endpoint(dsn).is_err());
        }
        assert!(endpoint("https://abc@o1.ingest.de.sentry.io/1").is_ok());
        for v in [
            SAMPLE.replace("parcel.lua", "/Users/Alice/parcel.lua"),
            SAMPLE.replace("main.lua:4", "save.sav"),
            format!("{SAMPLE}ROM"),
            SAMPLE.replace("\n\n", "\nAlice\n"),
        ] {
            assert!(envelope(v.as_bytes(), "a", YES, Policy::default()).is_err());
        }
        assert!(envelope(SAMPLE.as_bytes(), "a", "other", Policy::default()).is_err());
        let parse = |s: &str| -> Result<serde_json::Value> {
            let b = envelope(s.as_bytes(), "a", YES, Policy::default())?;
            Ok(serde_json::from_slice(
                b.split(|c| *c == 10).nth(2).unwrap(),
            )?)
        };
        for kind in ["fault-07", "fault-07-adrerr", "fault-07-sent"] {
            let raw = format!("K1\n{YES}\n1\nab01\nLinux\n{kind}\n42 1 2 3 parcel\n\n\n");
            let event = parse(&raw)?;
            assert_eq!(event["fingerprint"], json!(["kanto", kind, "-"]));
            assert_eq!(event["extra"]["trace"], "");
        }
        let a = parse(SAMPLE)?;
        assert_eq!(
            a["fingerprint"],
            parse(&SAMPLE.replace("42 1", "83 2"))?["fingerprint"]
        );
        assert_eq!(a["release"], "kanto@20261001+7");
        assert_eq!(
            a["exception"]["values"][0]["stacktrace"]["frames"][1]["lineno"],
            23
        );
        assert!(a.get("user").is_none());
        Ok(())
    }

    #[test]
    #[ignore = "explicit disposable game profile only"]
    fn local_game_queue() -> Result<()> {
        let dir = std::env::var("EIDOS_REPORT_FIXTURE")?;
        let dir = Path::new(&dir);
        let n = fs::read_dir(dir)?
            .flatten()
            .filter(|e| e.path().extension().is_some_and(|x| x == "evt"))
            .count();
        ensure!(n > 0);
        for _ in 0..n {
            let (dsn, received) = server("200 OK\r\nX-Sentry-Rate-Limits: 1::");
            drain(dir, &dsn, Policy::default())?;
            ensure!(dir.join("retry").exists());
            fs::remove_file(dir.join("retry"))?;
            let body = received.join().unwrap();
            let event: serde_json::Value =
                serde_json::from_slice(body.split(|c| *c == 10).nth(2).unwrap())?;
            if event["tags"]["kind"] == "lua" {
                assert_eq!(event["message"], event["exception"]["values"][0]["value"]);
                assert_ne!(event["message"], "lua");
                let trace = event["extra"]["trace"].as_str().unwrap();
                let scripts = event["extra"]["lua_scripts"].as_array().unwrap();
                assert_eq!(scripts.len(), trace.split_whitespace().count());
                for (script, frame) in scripts.iter().zip(trace.split_whitespace()) {
                    assert_eq!(script["frame"], frame);
                    assert_eq!(script["sha256"].as_str().unwrap().len(), 64);
                }
            } else {
                assert!(event["extra"].get("lua_scripts").is_none());
            }
        }
        Ok(())
    }
}
