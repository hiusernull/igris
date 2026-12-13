use crate::json::quote;
use std::process::Command;

fn timedatectl(args: &[&str]) -> Result<String, String> {
    let out = Command::new("timedatectl")
        .args(args)
        .output()
        .map_err(|e| format!("timedatectl: {e}"))?;
    if out.status.success() {
        Ok(String::from_utf8_lossy(&out.stdout).to_string())
    } else {
        Err(String::from_utf8_lossy(&out.stderr).trim().to_string())
    }
}

pub fn field<'a>(text: &'a str, key: &str) -> &'a str {
    text.lines()
        .find_map(|l| l.strip_prefix(key)?.strip_prefix('='))
        .unwrap_or("")
}

pub fn run(args: &[String]) -> Result<(), String> {
    match (args.first().map(String::as_str), args.get(1)) {
        (None, _) => {
            let text = timedatectl(&["show", "-p", "Timezone", "-p", "NTP"])?;
            println!(
                "{{\"zone\":{},\"sync\":{}}}",
                quote(field(&text, "Timezone")),
                field(&text, "NTP") == "yes"
            );
            Ok(())
        }
        (Some("zones"), _) => {
            print!("{}", timedatectl(&["list-timezones"])?);
            Ok(())
        }
        (Some("zone"), Some(zone)) => timedatectl(&["set-timezone", zone]).map(|_| ()),
        (Some("sync"), Some(state)) => {
            timedatectl(&["set-ntp", if state == "on" { "true" } else { "false" }]).map(|_| ())
        }
        _ => Err("usage: igris clock [zones | zone <name> | sync on|off]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_timedatectl_fields() {
        let text = "Timezone=Europe/Istanbul\nNTP=yes\n";
        assert_eq!(field(text, "Timezone"), "Europe/Istanbul");
        assert_eq!(field(text, "NTP"), "yes");
        assert_eq!(field(text, "Missing"), "");
    }
}
