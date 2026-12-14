use crate::json::quote;
use std::io::{BufRead, BufReader, Write};
use std::process::{Command, Stdio};

#[derive(Debug, Default, PartialEq)]
pub struct Update {
    pub app: String,
    pub progress: Option<f64>,
    pub visible: Option<bool>,
    pub count: Option<i64>,
    pub shown: Option<bool>,
    pub urgent: Option<bool>,
}

impl Update {
    pub fn json(&self) -> String {
        let mut fields = vec![format!("\"app\":{}", quote(&self.app))];
        if let Some(v) = self.progress {
            fields.push(format!("\"progress\":{v:.3}"));
        }
        if let Some(v) = self.visible {
            fields.push(format!("\"progressVisible\":{v}"));
        }
        if let Some(v) = self.count {
            fields.push(format!("\"count\":{v}"));
        }
        if let Some(v) = self.shown {
            fields.push(format!("\"countVisible\":{v}"));
        }
        if let Some(v) = self.urgent {
            fields.push(format!("\"urgent\":{v}"));
        }
        format!("{{{}}}", fields.join(","))
    }
}

#[derive(Default)]
pub struct Reader {
    current: Option<Update>,
    key: Option<String>,
}

fn quoted(line: &str) -> Option<&str> {
    let rest = line.trim().strip_prefix("string \"")?;
    rest.strip_suffix('"')
}

impl Reader {
    pub fn feed(&mut self, line: &str) -> Option<Update> {
        if line.starts_with("signal ") {
            let done = self.current.take();
            if line.contains("interface=com.canonical.Unity.LauncherEntry")
                && line.contains("member=Update")
            {
                self.current = Some(Update::default());
            }
            return done.filter(|u| !u.app.is_empty());
        }
        let update = self.current.as_mut()?;
        let trimmed = line.trim();
        if update.app.is_empty() {
            if let Some(uri) = quoted(line) {
                let name = uri.strip_prefix("application://").unwrap_or(uri);
                update.app = name.strip_suffix(".desktop").unwrap_or(name).to_string();
            }
            return None;
        }
        if let Some(key) = quoted(line) {
            self.key = Some(key.to_string());
            return None;
        }
        if let Some(value) = trimmed.strip_prefix("variant") {
            let value = value.trim();
            let mut parts = value.split_whitespace();
            let kind = parts.next().unwrap_or("");
            let raw = parts.next().unwrap_or("");
            match (self.key.take().as_deref(), kind) {
                (Some("progress"), "double") => update.progress = raw.parse().ok(),
                (Some("progress-visible"), "boolean") => update.visible = Some(raw == "true"),
                (Some("count"), _) => update.count = raw.parse().ok(),
                (Some("count-visible"), "boolean") => update.shown = Some(raw == "true"),
                (Some("urgent"), "boolean") => update.urgent = Some(raw == "true"),
                _ => {}
            }
            return None;
        }
        if trimmed == "]" && line.starts_with("   ]") {
            return self.current.take().filter(|u| !u.app.is_empty());
        }
        None
    }
}

pub fn run() -> Result<(), String> {
    let mut child = Command::new("dbus-monitor")
        .args([
            "--session",
            "type='signal',interface='com.canonical.Unity.LauncherEntry',member='Update'",
        ])
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .map_err(|e| format!("dbus-monitor: {e}"))?;
    let stdout = child.stdout.take().ok_or("no output")?;
    let monitor = child.id();
    let parent = std::os::unix::process::parent_id();
    std::thread::spawn(move || {
        loop {
            std::thread::sleep(std::time::Duration::from_secs(2));
            if std::os::unix::process::parent_id() != parent {
                let _ = Command::new("kill").arg(monitor.to_string()).status();
                std::process::exit(0);
            }
        }
    });
    let mut reader = Reader::default();
    let mut out = std::io::stdout();
    for line in BufReader::new(stdout).lines().map_while(Result::ok) {
        if let Some(update) = reader.feed(&line) {
            if writeln!(out, "{}", update.json())
                .and_then(|_| out.flush())
                .is_err()
            {
                break;
            }
        }
    }
    let _ = child.kill();
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_launcher_updates() {
        let text = "signal time=1 sender=:1.5 -> destination=(null destination) serial=9 path=/x; interface=com.canonical.Unity.LauncherEntry; member=Update
   string \"application://firefox.desktop\"
   array [
      dict entry(
         string \"progress\"
         variant             double 0.42
      )
      dict entry(
         string \"progress-visible\"
         variant             boolean true
      )
      dict entry(
         string \"count\"
         variant             int64 3
      )
   ]";
        let mut reader = Reader::default();
        let found: Vec<Update> = text.lines().filter_map(|l| reader.feed(l)).collect();
        assert_eq!(found.len(), 1);
        assert_eq!(found[0].app, "firefox");
        assert_eq!(found[0].progress, Some(0.42));
        assert_eq!(found[0].visible, Some(true));
        assert_eq!(found[0].count, Some(3));
        assert_eq!(
            found[0].json(),
            "{\"app\":\"firefox\",\"progress\":0.420,\"progressVisible\":true,\"count\":3}"
        );
    }
}
