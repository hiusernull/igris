use crate::json::quote;
use std::process::{Command, Stdio};

fn output(program: &str, args: &[&str]) -> String {
    Command::new(program)
        .args(args)
        .env("LC_ALL", "C")
        .stderr(Stdio::null())
        .output()
        .map(|o| String::from_utf8_lossy(&o.stdout).into_owned())
        .unwrap_or_default()
}

pub struct Printer {
    pub name: String,
    pub state: String,
}

pub fn parse(text: &str) -> Vec<Printer> {
    text.lines()
        .filter_map(|line| {
            let rest = line.strip_prefix("printer ")?;
            let (name, tail) = rest.split_once(' ')?;
            let state = if tail.contains("disabled") {
                "Offline"
            } else if tail.starts_with("now printing") {
                "Printing"
            } else {
                "Idle"
            };
            Some(Printer {
                name: name.to_string(),
                state: state.to_string(),
            })
        })
        .collect()
}

pub fn default_of(text: &str) -> Option<String> {
    text.lines()
        .find_map(|l| l.strip_prefix("system default destination: "))
        .map(|s| s.trim().to_string())
}

fn valid(name: &str) -> bool {
    !name.is_empty()
        && name
            .chars()
            .all(|c| c.is_ascii_alphanumeric() || "-_.@".contains(c))
}

fn known(name: &str) -> Result<(), String> {
    if valid(name)
        && parse(&output("lpstat", &["-p"]))
            .iter()
            .any(|p| p.name == name)
    {
        Ok(())
    } else {
        Err(format!("unknown printer '{name}'"))
    }
}

fn queued_jobs(jobs: &str, printer: &str) -> usize {
    jobs.lines()
        .filter_map(|line| line.split_whitespace().next()?.rsplit_once('-'))
        .filter(|(name, id)| *name == printer && id.parse::<u32>().is_ok())
        .count()
}

fn list() -> Result<(), String> {
    let printers = parse(&output("lpstat", &["-p"]));
    let chosen = default_of(&output("lpstat", &["-d"]));
    let jobs = output("lpstat", &["-o"]);
    let rows: Vec<String> = printers
        .iter()
        .map(|p| {
            let queued = queued_jobs(&jobs, &p.name);
            format!(
                "{{\"name\":{},\"state\":{},\"default\":{},\"jobs\":{queued}}}",
                quote(&p.name),
                quote(&p.state),
                chosen.as_deref() == Some(p.name.as_str())
            )
        })
        .collect();
    println!("[{}]", rows.join(","));
    Ok(())
}

fn spawn(program: &str, args: &[&str]) -> Result<(), String> {
    Command::new(program)
        .args(args)
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .map(|_| ())
        .map_err(|e| format!("{program}: {e}"))
}

pub fn run(args: &[String]) -> Result<(), String> {
    let name = args.get(1).map(String::as_str).unwrap_or("");
    match args.first().map(String::as_str) {
        None => list(),
        Some("add") => spawn("system-config-printer", &[]),
        Some("default") => {
            known(name)?;
            spawn("lpoptions", &["-d", name])
        }
        Some("test") => {
            known(name)?;
            spawn(
                "lp",
                &["-d", name, "/usr/share/cups/data/default-testpage.pdf"],
            )
        }
        Some("cancel") => {
            known(name)?;
            spawn("cancel", &["-a", name])
        }
        _ => Err("usage: igris printers [add|default <name>|test <name>|cancel <name>]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn counts_jobs_for_the_exact_queue() {
        let jobs = "Office-2-41 user 1024\n Office-42 user 2048\nOffice-2-43 user 512\nOffice-\n";
        assert_eq!(queued_jobs(jobs, "Office"), 1);
        assert_eq!(queued_jobs(jobs, "Office-2"), 2);
        assert_eq!(queued_jobs(jobs, "Office-3"), 0);
    }

    #[test]
    fn reads_printers() {
        let list = parse(
            "printer Office is idle.  enabled since Mon\nprinter Lab_2 disabled since Tue -\n\treason\n",
        );
        assert_eq!(list.len(), 2);
        assert_eq!(list[0].name, "Office");
        assert_eq!(list[0].state, "Idle");
        assert_eq!(list[1].state, "Offline");
        assert_eq!(
            default_of("system default destination: Office\n").as_deref(),
            Some("Office")
        );
        assert!(!valid("a b"));
        assert!(valid("HP_LaserJet-2"));
    }
}
