use std::process::Command;

use crate::json::quote;

fn split(line: &str) -> Vec<String> {
    let mut out = vec![String::new()];
    let mut chars = line.chars();
    while let Some(c) = chars.next() {
        match c {
            '\\' => {
                if let Some(next) = chars.next() {
                    out.last_mut().unwrap().push(next);
                }
            }
            ':' => out.push(String::new()),
            _ => out.last_mut().unwrap().push(c),
        }
    }
    out
}

fn nmcli(args: &[&str]) -> Result<String, String> {
    let out = Command::new("nmcli")
        .args(args)
        .output()
        .map_err(|e| format!("nmcli: {e}"))?;
    if !out.status.success() {
        return Err(String::from_utf8_lossy(&out.stderr).trim().to_string());
    }
    Ok(String::from_utf8_lossy(&out.stdout).into_owned())
}

fn kind(raw: &str) -> &str {
    match raw {
        "802-11-wireless" | "wifi" => "wifi",
        "802-3-ethernet" | "ethernet" => "ethernet",
        "vpn" | "wireguard" => "vpn",
        "loopback" => "loopback",
        "bluetooth" => "bluetooth",
        "gsm" | "cdma" => "mobile",
        _ => "other",
    }
}

fn address(device: &str) -> String {
    nmcli(&["-t", "-f", "IP4.ADDRESS", "device", "show", device])
        .ok()
        .and_then(|text| {
            text.lines()
                .find_map(|l| split(l).get(1).cloned())
                .map(|a| a.split('/').next().unwrap_or("").to_string())
        })
        .unwrap_or_default()
}

fn report() -> Result<(), String> {
    let mut connections = Vec::new();
    for line in nmcli(&[
        "-t",
        "-f",
        "NAME,UUID,TYPE,DEVICE,ACTIVE",
        "connection",
        "show",
    ])?
    .lines()
    {
        let f = split(line);
        if f.len() < 5 || kind(&f[2]) == "loopback" {
            continue;
        }
        connections.push(format!(
            "{{\"name\":{},\"uuid\":{},\"type\":{},\"device\":{},\"active\":{}}}",
            quote(&f[0]),
            quote(&f[1]),
            quote(kind(&f[2])),
            quote(&f[3]),
            f[4] == "yes"
        ));
    }
    let mut devices = Vec::new();
    for line in nmcli(&["-t", "-f", "DEVICE,TYPE,STATE,CONNECTION", "device"])?.lines() {
        let f = split(line);
        if f.len() < 4 || !matches!(kind(&f[1]), "wifi" | "ethernet" | "mobile" | "bluetooth") {
            continue;
        }
        let up = f[2] == "connected";
        devices.push(format!(
            "{{\"name\":{},\"type\":{},\"state\":{},\"connection\":{},\"address\":{}}}",
            quote(&f[0]),
            quote(kind(&f[1])),
            quote(&f[2]),
            quote(&f[3]),
            quote(&if up { address(&f[0]) } else { String::new() })
        ));
    }
    println!(
        "{{\"connections\":[{}],\"devices\":[{}]}}",
        connections.join(","),
        devices.join(",")
    );
    Ok(())
}

fn uuid(text: &str) -> Result<&str, String> {
    let ok = text.len() == 36 && text.chars().all(|c| c.is_ascii_hexdigit() || c == '-');
    ok.then_some(text)
        .ok_or_else(|| format!("not a connection id: {text}"))
}

fn import(file: &str) -> Result<(), String> {
    let lower = file.to_lowercase();
    let kind = if lower.ends_with(".ovpn") {
        "openvpn"
    } else if lower.ends_with(".conf") {
        "wireguard"
    } else {
        return Err("choose an .ovpn (OpenVPN) or .conf (WireGuard) file".into());
    };
    nmcli(&["connection", "import", "type", kind, "file", file]).map(|out| print!("{out}"))
}

fn files() -> Result<(), String> {
    let home = std::path::PathBuf::from(std::env::var("HOME").map_err(|e| e.to_string())?);
    let mut found = Vec::new();
    for dir in ["Downloads", "Documents", "Desktop"] {
        let Ok(entries) = std::fs::read_dir(home.join(dir)) else {
            continue;
        };
        for entry in entries.flatten() {
            let path = entry.path();
            let name = path.to_string_lossy().to_lowercase();
            let vpn = name.ends_with(".ovpn")
                || (name.ends_with(".conf")
                    && std::fs::read_to_string(&path)
                        .is_ok_and(|t| t.contains("[Interface]") && t.contains("[Peer]")));
            if vpn && path.is_file() {
                found.push(quote(&path.to_string_lossy()));
            }
        }
    }
    println!("[{}]", found.join(","));
    Ok(())
}

pub fn proxy_ok(url: &str) -> bool {
    let rest = url
        .strip_prefix("http://")
        .or_else(|| url.strip_prefix("https://"))
        .or_else(|| url.strip_prefix("socks5://"));
    rest.is_some_and(|r| {
        !r.is_empty()
            && r.chars()
                .all(|c| c.is_ascii_alphanumeric() || "-._:@/[]".contains(c))
    })
}

pub fn hotspot_ok(ssid: &str, password: &str) -> bool {
    (1..=32).contains(&ssid.chars().count())
        && !ssid.starts_with('-')
        && !ssid.chars().any(char::is_control)
        && (8..=63).contains(&password.len())
        && password.chars().all(|c| c.is_ascii_graphic() || c == ' ')
}

fn hotspot(args: &[String]) -> Result<(), String> {
    let arg = |i: usize| args.get(i).map(String::as_str).unwrap_or("");
    match arg(0) {
        "" => {
            let active = nmcli(&["-t", "-f", "NAME,DEVICE", "connection", "show", "--active"])?
                .lines()
                .any(|l| split(l).first().is_some_and(|n| n == "Hotspot"));
            let ssid = nmcli(&[
                "-t",
                "-g",
                "802-11-wireless.ssid",
                "connection",
                "show",
                "Hotspot",
            ])
            .unwrap_or_default();
            let wifi = nmcli(&["-t", "-f", "DEVICE,TYPE", "device"])?
                .lines()
                .map(split)
                .find(|f| f.len() > 1 && f[1] == "wifi")
                .map(|f| f[0].clone())
                .unwrap_or_default();
            println!(
                "{{\"active\":{active},\"ssid\":{},\"device\":{}}}",
                crate::json::quote(ssid.trim()),
                crate::json::quote(&wifi)
            );
            Ok(())
        }
        "on" if hotspot_ok(arg(1), arg(2)) => nmcli(&[
            "device",
            "wifi",
            "hotspot",
            "con-name",
            "Hotspot",
            "ssid",
            arg(1),
            "password",
            arg(2),
        ])
        .map(drop),
        "on" => Err("the name needs 1 to 32 characters and the password 8 to 63".into()),
        "off" => nmcli(&["connection", "down", "id", "Hotspot"]).map(drop),
        _ => Err("usage: igris net hotspot [on <name> <password>|off]".into()),
    }
}

fn proxy(args: &[String]) -> Result<(), String> {
    let paths = crate::paths::Paths::detect()?;
    let file = paths.config.join("environment.d/90-igris-proxy.conf");
    let keys = [
        "http_proxy",
        "https_proxy",
        "HTTP_PROXY",
        "HTTPS_PROXY",
        "all_proxy",
        "ALL_PROXY",
    ];
    match args.first().map(String::as_str) {
        None => {
            let text = std::fs::read_to_string(&file).unwrap_or_default();
            let url = text
                .lines()
                .find_map(|l| l.strip_prefix("http_proxy="))
                .unwrap_or("");
            let skip = text
                .lines()
                .find_map(|l| l.strip_prefix("no_proxy="))
                .unwrap_or("");
            println!(
                "{{\"url\":{},\"skip\":{}}}",
                crate::json::quote(url),
                crate::json::quote(skip)
            );
            Ok(())
        }
        Some("off") => {
            let _ = std::fs::remove_file(&file);
            let mut unset = vec!["unset-environment", "no_proxy", "NO_PROXY"];
            unset.splice(1..1, keys);
            let _ = Command::new("systemctl")
                .arg("--user")
                .args(&unset)
                .status();
            Ok(())
        }
        Some("set") => {
            let url = args.get(1).map(String::as_str).unwrap_or("");
            if !proxy_ok(url) {
                return Err(format!("invalid proxy address '{url}'"));
            }
            let skip = args
                .get(2)
                .map(String::as_str)
                .unwrap_or("localhost,127.0.0.1");
            if !skip
                .chars()
                .all(|c| c.is_ascii_alphanumeric() || "-._,*:/".contains(c))
            {
                return Err("invalid bypass list".into());
            }
            let mut lines: Vec<String> = keys.iter().map(|k| format!("{k}={url}")).collect();
            lines.push(format!("no_proxy={skip}"));
            lines.push(format!("NO_PROXY={skip}"));
            if let Some(dir) = file.parent() {
                std::fs::create_dir_all(dir).map_err(|e| e.to_string())?;
            }
            std::fs::write(&file, lines.join("\n") + "\n").map_err(|e| e.to_string())?;
            let _ = Command::new("systemctl")
                .arg("--user")
                .arg("set-environment")
                .args(&lines)
                .status();
            Ok(())
        }
        _ => Err("usage: igris net proxy [set <url> [bypass]|off]".into()),
    }
}

pub fn run(args: &[String]) -> Result<(), String> {
    let arg = |i: usize| args.get(i).map(String::as_str).unwrap_or("");
    match arg(0) {
        "" => report(),
        "up" => nmcli(&["connection", "up", "uuid", uuid(arg(1))?]).map(drop),
        "down" => nmcli(&["connection", "down", "uuid", uuid(arg(1))?]).map(drop),
        "forget" => nmcli(&["connection", "delete", "uuid", uuid(arg(1))?]).map(drop),
        "files" => files(),
        "proxy" => proxy(&args[1..]),
        "hotspot" => hotspot(&args[1..]),
        "import" if !arg(1).is_empty() => import(arg(1)),
        "device"
            if matches!(arg(1), "connect" | "disconnect")
                && !arg(2).is_empty()
                && arg(2)
                    .chars()
                    .all(|c| c.is_ascii_alphanumeric() || "-_.".contains(c))
                && !arg(2).starts_with('-') =>
        {
            nmcli(&["device", arg(1), arg(2)]).map(drop)
        }
        other => Err(format!("unknown net action: {other}")),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn checks_hotspot_settings() {
        assert!(hotspot_ok("igris", "secret123"));
        assert!(!hotspot_ok("igris", "short"));
        assert!(!hotspot_ok("", "secret123"));
        assert!(!hotspot_ok("-x", "secret123"));
    }

    #[test]
    fn checks_proxy_addresses() {
        assert!(proxy_ok("http://10.0.0.1:3128"));
        assert!(proxy_ok("socks5://user@proxy.local:1080"));
        assert!(!proxy_ok("ftp://x"));
        assert!(!proxy_ok("http://a b"));
        assert!(!proxy_ok("http://$(x)"));
    }

    #[test]
    fn splits_escaped_fields() {
        assert_eq!(split(r"My\:Net:abc:wifi"), vec!["My:Net", "abc", "wifi"]);
        assert_eq!(split("a::b"), vec!["a", "", "b"]);
    }

    #[test]
    fn checks_uuid() {
        assert!(uuid("0f1e2d3c-4b5a-6978-8796-a5b4c3d2e1f0").is_ok());
        assert!(uuid("--help").is_err());
    }

    #[test]
    fn maps_types() {
        assert_eq!(kind("802-11-wireless"), "wifi");
        assert_eq!(kind("wireguard"), "vpn");
    }
}
