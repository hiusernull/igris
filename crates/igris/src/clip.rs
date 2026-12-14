use std::io::Write;
use std::process::{Command, Stdio};

fn decode(id: &str) -> Result<Vec<u8>, String> {
    let out = Command::new("cliphist")
        .arg("decode")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .spawn()
        .and_then(|mut child| {
            if let Some(mut input) = child.stdin.take() {
                input.write_all(id.as_bytes())?;
            }
            child.wait_with_output()
        })
        .map_err(|e| e.to_string())?;
    out.status
        .success()
        .then_some(out.stdout)
        .ok_or_else(|| "cliphist could not decode the entry".into())
}

fn feed(program: &str, args: &[&str], data: &[u8]) -> Result<(), String> {
    let mut child = Command::new(program)
        .args(args)
        .stdin(Stdio::piped())
        .spawn()
        .map_err(|e| format!("{program}: {e}"))?;
    child
        .stdin
        .take()
        .ok_or("no stdin")?
        .write_all(data)
        .map_err(|e| e.to_string())?;
    child.wait().map_err(|e| e.to_string())?;
    Ok(())
}

pub fn run(args: &[String]) -> Result<(), String> {
    let get = |i: usize| {
        args.get(i)
            .map(String::as_str)
            .ok_or("missing clip argument")
    };
    let send = args.iter().any(|a| a == "--send");
    let done = match get(0)? {
        "decode" => std::fs::write(get(2)?, decode(get(1)?)?).map_err(|e| e.to_string()),
        "copy" => feed("wl-copy", &[], &decode(get(1)?)?),
        "delete" => feed("cliphist", &["delete"], get(1)?.as_bytes()),
        "store" => store(),
        "history" => history(args.get(1).map(String::as_str)),
        "pin" => pin(get(1)?),
        "unpin" => unpin(get(1)?),
        "paste" => paste(get(1)?),
        "type" => {
            let text = get(1)?.to_string();
            std::thread::sleep(std::time::Duration::from_millis(250));
            Command::new("wtype")
                .args(["--", &text])
                .status()
                .map(|_| ())
                .map_err(|e| format!("wtype: {e}"))
        }
        other => Err(format!("unknown clip action: {other}")),
    };
    if send && done.is_ok() {
        std::thread::sleep(std::time::Duration::from_millis(250));
        let _ = Command::new("wtype")
            .args(["-M", "ctrl", "v", "-m", "ctrl"])
            .status();
    }
    done
}

fn state() -> Result<std::path::PathBuf, String> {
    let dir = crate::paths::Paths::detect()?.state;
    std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
    Ok(dir)
}

fn store() -> Result<(), String> {
    let mut data = Vec::new();
    std::io::Read::read_to_end(&mut std::io::stdin(), &mut data).map_err(|e| e.to_string())?;
    if state()?.join("clipoff").exists() || data.is_empty() {
        return Ok(());
    }
    feed("cliphist", &["store"], &data)
}

fn history(value: Option<&str>) -> Result<(), String> {
    let flag = state()?.join("clipoff");
    match value {
        None => {
            println!("{}", if flag.exists() { "off" } else { "on" });
            Ok(())
        }
        Some("on") => match std::fs::remove_file(&flag) {
            Err(e) if e.kind() != std::io::ErrorKind::NotFound => Err(e.to_string()),
            _ => Ok(()),
        },
        Some("off") => std::fs::write(&flag, "").map_err(|e| e.to_string()),
        Some(other) => Err(format!("unknown history value: {other}")),
    }
}

fn pins() -> Result<(std::path::PathBuf, Vec<String>), String> {
    let file = state()?.join("pins.json");
    let list = std::fs::read_to_string(&file)
        .ok()
        .and_then(|text| crate::json::parse(&text))
        .map(|value| match value {
            crate::json::Value::Arr(items) => items
                .into_iter()
                .filter_map(|item| match item {
                    crate::json::Value::Str(s) => Some(s),
                    _ => None,
                })
                .collect(),
            _ => Vec::new(),
        })
        .unwrap_or_default();
    Ok((file, list))
}

fn save(file: &std::path::Path, list: &[String]) -> Result<(), String> {
    let body: Vec<String> = list.iter().map(|s| crate::json::quote(s)).collect();
    let temp = file.with_extension("tmp");
    std::fs::write(&temp, format!("[{}]\n", body.join(","))).map_err(|e| e.to_string())?;
    std::fs::rename(&temp, file).map_err(|e| e.to_string())
}

fn pin(id: &str) -> Result<(), String> {
    let text = String::from_utf8(decode(id)?).map_err(|_| "only text can be pinned")?;
    let (file, mut list) = pins()?;
    list.retain(|s| s != &text);
    list.insert(0, text);
    list.truncate(25);
    save(&file, &list)
}

fn index(at: &str, list: &[String]) -> Result<usize, String> {
    at.parse::<usize>()
        .ok()
        .filter(|i| *i < list.len())
        .ok_or_else(|| format!("no pinned item {at}"))
}

fn unpin(at: &str) -> Result<(), String> {
    let (file, mut list) = pins()?;
    list.remove(index(at, &list)?);
    save(&file, &list)
}

fn paste(at: &str) -> Result<(), String> {
    let (_, list) = pins()?;
    feed("wl-copy", &[], list[index(at, &list)?].as_bytes())
}
