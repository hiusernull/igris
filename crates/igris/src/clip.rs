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
    match get(0)? {
        "decode" => std::fs::write(get(2)?, decode(get(1)?)?).map_err(|e| e.to_string()),
        "copy" => feed("wl-copy", &[], &decode(get(1)?)?),
        "delete" => feed("cliphist", &["delete"], get(1)?.as_bytes()),
        other => Err(format!("unknown clip action: {other}")),
    }
}
