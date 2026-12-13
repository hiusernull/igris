use std::process::Command;

fn valid(unit: &str) -> bool {
    unit.ends_with(".service")
        && !unit.starts_with('-')
        && unit
            .chars()
            .all(|c| c.is_ascii_alphanumeric() || "-_.@:\\".contains(c))
}

pub fn run(args: &[String]) -> Result<(), String> {
    match (args.first().map(String::as_str), args.get(1)) {
        (None, _) => {
            let out = Command::new("systemctl")
                .args([
                    "--user",
                    "list-units",
                    "--type=service",
                    "--all",
                    "-o",
                    "json",
                ])
                .output()
                .map_err(|e| format!("systemctl: {e}"))?;
            print!("{}", String::from_utf8_lossy(&out.stdout));
            Ok(())
        }
        (Some(action @ ("start" | "stop" | "restart")), Some(unit)) if valid(unit) => {
            let out = Command::new("systemctl")
                .args(["--user", action, unit])
                .output()
                .map_err(|e| format!("systemctl: {e}"))?;
            if out.status.success() {
                Ok(())
            } else {
                Err(String::from_utf8_lossy(&out.stderr).trim().to_string())
            }
        }
        _ => Err("usage: igris services [start|stop|restart <unit>.service]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn accepts_only_service_units() {
        assert!(valid("igris.service"));
        assert!(valid("dbus-:1.11-org.a11y.atspi.Registry@0.service"));
        assert!(!valid("--now"));
        assert!(!valid("default.target"));
        assert!(!valid("a b.service"));
    }
}
