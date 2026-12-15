use std::env;
use std::io::{Read, Write};
use std::os::unix::net::UnixStream;

const MAGIC: &[u8] = b"i3-ipc";

pub fn run(command: &str) -> Result<String, String> {
    request(0, command)
}

pub fn tree() -> Result<String, String> {
    request(4, "")
}

pub fn workspaces() -> Result<String, String> {
    request(1, "")
}

pub fn outputs() -> Result<String, String> {
    request(3, "")
}

pub fn inputs() -> Result<String, String> {
    request(100, "")
}

fn fx_version(reply: &str) -> bool {
    let Some(version) = crate::json::parse(reply) else {
        return false;
    };
    let variant = version.str("variant");
    let current = version.str("human_readable");
    let base = version.str("sway_original_version");
    variant.eq_ignore_ascii_case("swayfx")
        || current.to_ascii_lowercase().starts_with("swayfx ")
        || (variant == "sway" && !base.is_empty() && !current.is_empty() && current != base)
}

pub fn fx() -> bool {
    if env::var_os("SWAYSOCK").is_some() {
        return request(7, "").is_ok_and(|reply| fx_version(&reply));
    }
    std::process::Command::new("sway")
        .arg("--version")
        .output()
        .is_ok_and(|out| out.status.success() && out.stdout.starts_with(b"swayfx "))
}

fn request(kind: u32, command: &str) -> Result<String, String> {
    let socket = env::var("SWAYSOCK").map_err(|_| "SWAYSOCK is not set")?;
    let mut stream = UnixStream::connect(&socket).map_err(|e| format!("sway: {e}"))?;
    let mut message = Vec::with_capacity(14 + command.len());
    message.extend_from_slice(MAGIC);
    message.extend_from_slice(&(command.len() as u32).to_le_bytes());
    message.extend_from_slice(&kind.to_le_bytes());
    message.extend_from_slice(command.as_bytes());
    stream
        .write_all(&message)
        .map_err(|e| format!("sway: {e}"))?;
    let mut header = [0u8; 14];
    stream
        .read_exact(&mut header)
        .map_err(|e| format!("sway: {e}"))?;
    if &header[..6] != MAGIC {
        return Err("sway: bad reply".into());
    }
    let size = u32::from_le_bytes([header[6], header[7], header[8], header[9]]) as usize;
    let mut reply = vec![0u8; size];
    stream
        .read_exact(&mut reply)
        .map_err(|e| format!("sway: {e}"))?;
    Ok(String::from_utf8_lossy(&reply).into_owned())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn detects_swayfx_with_an_upstream_version() {
        assert!(fx_version(
            r#"{"variant":"sway","human_readable":"0.6.1","sway_original_version":"1.12.0"}"#
        ));
        assert!(fx_version(
            r#"{"variant":"swayfx","human_readable":"0.5.3"}"#
        ));
        assert!(fx_version(r#"{"human_readable":"SwayFX 0.5.3"}"#));
    }

    #[test]
    fn ignores_paths_and_incomplete_version_data() {
        assert!(!fx_version(
            r#"{"variant":"sway","human_readable":"1.12","loaded_config_file_name":"/tmp/swayfx/config"}"#
        ));
        assert!(!fx_version(
            r#"{"variant":"sway","sway_original_version":"1.12"}"#
        ));
        assert!(!fx_version("invalid"));
    }
}
