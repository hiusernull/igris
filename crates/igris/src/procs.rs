use crate::json::{self, Value, quote};
use crate::sway;
use std::collections::{BTreeMap, HashMap, HashSet};
use std::fs;
use std::io::Write;
use std::process::Command;
use std::thread;
use std::time::Duration;

#[derive(Debug, PartialEq)]
pub struct Stat {
    pub ppid: u32,
    pub ticks: u64,
    pub threads: u32,
    pub kernel: bool,
}

pub fn parse_stat(text: &str) -> Option<Stat> {
    let after = &text[text.rfind(')')? + 2..];
    let fields: Vec<&str> = after.split_whitespace().collect();
    let num = |i: usize| -> Option<u64> { fields.get(i)?.parse().ok() };
    let flags = num(6)?;
    Some(Stat {
        ppid: num(1)? as u32,
        ticks: num(11)? + num(12)?,
        threads: num(17)? as u32,
        kernel: flags & 0x0020_0000 != 0,
    })
}

pub fn total_ticks(text: &str) -> u64 {
    text.lines()
        .find(|l| l.starts_with("cpu "))
        .map(|l| {
            l.split_whitespace()
                .skip(1)
                .filter_map(|v| v.parse::<u64>().ok())
                .sum()
        })
        .unwrap_or(0)
}

fn meminfo() -> (u64, u64) {
    let text = fs::read_to_string("/proc/meminfo").unwrap_or_default();
    let field = |name: &str| -> u64 {
        text.lines()
            .find(|l| l.starts_with(name))
            .and_then(|l| l.split_whitespace().nth(1)?.parse().ok())
            .unwrap_or(0)
            * 1024
    };
    let total = field("MemTotal:");
    (total - field("MemAvailable:").min(total), total)
}

struct Proc {
    pid: u32,
    name: String,
    stat: Stat,
    rss: u64,
}

fn scan(page: u64) -> Vec<Proc> {
    let mut out = Vec::new();
    let Ok(dir) = fs::read_dir("/proc") else {
        return out;
    };
    for entry in dir.flatten() {
        let Some(pid) = entry
            .file_name()
            .to_str()
            .and_then(|n| n.parse::<u32>().ok())
        else {
            continue;
        };
        let base = entry.path();
        let Some(stat) = fs::read_to_string(base.join("stat"))
            .ok()
            .and_then(|t| parse_stat(&t))
        else {
            continue;
        };
        if stat.kernel {
            continue;
        }
        let rss = fs::read_to_string(base.join("statm"))
            .ok()
            .and_then(|t| t.split_whitespace().nth(1)?.parse::<u64>().ok())
            .unwrap_or(0)
            * page;
        let name = fs::read_to_string(base.join("comm"))
            .unwrap_or_default()
            .trim()
            .to_string();
        out.push(Proc {
            pid,
            name,
            stat,
            rss,
        });
    }
    out
}

fn window_pids() -> HashSet<u32> {
    let mut pids = HashSet::new();
    fn walk(node: &Value, pids: &mut HashSet<u32>) {
        let pid = node.num("pid");
        if pid > 0.0 {
            pids.insert(pid as u32);
        }
        for child in node.list("nodes").iter().chain(node.list("floating_nodes")) {
            walk(child, pids);
        }
    }
    if let Some(tree) = sway::tree().ok().and_then(|t| json::parse(&t)) {
        walk(&tree, &mut pids);
    }
    pids
}

#[derive(Default)]
struct Group {
    pids: Vec<u32>,
    ticks: u64,
    rss: u64,
    threads: u32,
    app: bool,
}

fn frame(previous: &mut HashMap<u32, u64>, last_total: &mut u64, page: u64) -> String {
    let total = total_ticks(&fs::read_to_string("/proc/stat").unwrap_or_default());
    let span = total.saturating_sub(*last_total).max(1) as f64;
    let procs = scan(page);
    let windows = window_pids();
    let mut groups: BTreeMap<String, Group> = BTreeMap::new();
    let mut seen = HashMap::new();
    let mut busy = 0u64;
    for p in &procs {
        let delta = previous
            .get(&p.pid)
            .map_or(0, |before| p.stat.ticks.saturating_sub(*before));
        seen.insert(p.pid, p.stat.ticks);
        busy += delta;
        let group = groups.entry(p.name.clone()).or_default();
        group.pids.push(p.pid);
        group.ticks += delta;
        group.rss += p.rss;
        group.threads += p.stat.threads;
        group.app |= windows.contains(&p.pid);
    }
    let first = *last_total == 0;
    *previous = seen;
    *last_total = total;
    let (used, memory) = meminfo();
    let rows: Vec<String> = groups
        .iter()
        .map(|(name, g)| {
            let cpu = if first { 0.0 } else { g.ticks as f64 / span * 100.0 };
            let pids: Vec<String> = g.pids.iter().map(u32::to_string).collect();
            format!(
                "{{\"name\":{},\"pids\":[{}],\"cpu\":{:.1},\"memory\":{},\"threads\":{},\"app\":{}}}",
                quote(name),
                pids.join(","),
                cpu,
                g.rss,
                g.threads,
                g.app
            )
        })
        .collect();
    let cpu = if first {
        0.0
    } else {
        busy as f64 / span * 100.0
    };
    format!(
        "{{\"cpu\":{:.1},\"used\":{},\"memory\":{},\"count\":{},\"groups\":[{}]}}",
        cpu,
        used,
        memory,
        procs.len(),
        rows.join(",")
    )
}

fn started(text: &str) -> Option<u64> {
    text[text.rfind(')')? + 2..]
        .split_whitespace()
        .nth(19)?
        .parse()
        .ok()
}

pub fn tally(
    apps: &mut BTreeMap<String, f64>,
    previous: &HashMap<String, (String, u64)>,
    current: &HashMap<String, (String, u64)>,
) {
    for (key, (name, ticks)) in previous {
        if !current.contains_key(key) {
            *apps.entry(name.clone()).or_insert(0.0) += *ticks as f64 / 100.0;
        }
    }
}

fn history() -> Result<(), String> {
    use std::os::unix::fs::MetadataExt;
    let paths = crate::paths::Paths::detect()?;
    let file = paths.state.join("history.json");
    let saved = fs::read_to_string(&file).ok().and_then(|t| json::parse(&t));
    let now = std::time::SystemTime::now()
        .duration_since(std::time::UNIX_EPOCH)
        .map_or(0, |d| d.as_secs());
    let since = saved
        .as_ref()
        .map(|v| v.num("since") as u64)
        .filter(|s| *s > 0)
        .unwrap_or(now);
    let mut apps = BTreeMap::new();
    let mut previous = HashMap::new();
    if let Some(Value::Obj(fields)) = saved.as_ref().and_then(|v| v.get("apps")) {
        for (name, value) in fields {
            if let Value::Num(n) = value {
                apps.insert(name.clone(), *n);
            }
        }
    }
    if let Some(Value::Obj(fields)) = saved.as_ref().and_then(|v| v.get("live")) {
        for (key, value) in fields {
            if let Value::Arr(pair) = value
                && let [Value::Str(name), Value::Num(ticks)] = pair.as_slice()
            {
                previous.insert(key.clone(), (name.clone(), *ticks as u64));
            }
        }
    }
    let me = fs::metadata("/proc/self").map(|m| m.uid()).unwrap_or(0);
    let mut current = HashMap::new();
    let mut memory: HashMap<String, u64> = HashMap::new();
    for proc in scan(4096) {
        let base = format!("/proc/{}", proc.pid);
        if fs::metadata(&base).map(|m| m.uid()).ok() != Some(me) || proc.name.is_empty() {
            continue;
        }
        let Some(start) = fs::read_to_string(format!("{base}/stat"))
            .ok()
            .and_then(|t| started(&t))
        else {
            continue;
        };
        *memory.entry(proc.name.clone()).or_insert(0) += proc.rss;
        current.insert(
            format!("{}:{start}", proc.pid),
            (proc.name, proc.stat.ticks),
        );
    }
    tally(&mut apps, &previous, &current);
    let mut totals = apps.clone();
    for (name, ticks) in current.values() {
        *totals.entry(name.clone()).or_insert(0.0) += *ticks as f64 / 100.0;
    }
    let apps_json: Vec<String> = apps
        .iter()
        .map(|(n, v)| format!("{}:{v:.2}", quote(n)))
        .collect();
    let live_json: Vec<String> = current
        .iter()
        .map(|(k, (n, t))| format!("{}:[{},{t}]", quote(k), quote(n)))
        .collect();
    let _ = fs::create_dir_all(&paths.state);
    fs::write(
        &file,
        format!(
            "{{\"since\":{since},\"apps\":{{{}}},\"live\":{{{}}}}}\n",
            apps_json.join(","),
            live_json.join(",")
        ),
    )
    .map_err(|e| e.to_string())?;
    let mut rows: Vec<(&String, &f64)> = totals.iter().filter(|(_, v)| **v >= 1.0).collect();
    rows.sort_by(|a, b| b.1.total_cmp(a.1));
    let body: Vec<String> = rows
        .iter()
        .take(80)
        .map(|(name, cpu)| {
            format!(
                "{{\"name\":{},\"cpu\":{cpu:.0},\"memory\":{},\"since\":{since}}}",
                quote(name),
                memory.get(*name).copied().unwrap_or(0)
            )
        })
        .collect();
    println!("[{}]", body.join(","));
    Ok(())
}

pub fn users_map(text: &str) -> HashMap<u32, String> {
    text.lines()
        .filter_map(|l| {
            let mut f = l.split(':');
            let name = f.next()?;
            let uid = f.nth(1)?.parse().ok()?;
            Some((uid, name.to_string()))
        })
        .collect()
}

pub fn status(letter: &str) -> &'static str {
    match letter {
        "R" => "Running",
        "S" | "I" => "Sleeping",
        "D" => "Waiting",
        "T" | "t" => "Suspended",
        "Z" => "Zombie",
        _ => "Unknown",
    }
}

fn details(by_user: bool) -> Result<(), String> {
    use std::os::unix::fs::MetadataExt;
    let page = 4096;
    let sample = || {
        let total = total_ticks(&fs::read_to_string("/proc/stat").unwrap_or_default());
        let ticks: HashMap<u32, u64> = scan(page)
            .into_iter()
            .map(|p| (p.pid, p.stat.ticks))
            .collect();
        (total, ticks)
    };
    let (before_total, before) = sample();
    thread::sleep(Duration::from_millis(400));
    let total = total_ticks(&fs::read_to_string("/proc/stat").unwrap_or_default());
    let span = total.saturating_sub(before_total).max(1) as f64;
    let names = users_map(&fs::read_to_string("/etc/passwd").unwrap_or_default());
    let mut rows = Vec::new();
    let mut users: BTreeMap<String, (f64, u64, u32)> = BTreeMap::new();
    for p in scan(page) {
        let base = format!("/proc/{}", p.pid);
        let uid = fs::metadata(&base).map(|m| m.uid()).unwrap_or(0);
        let user = names.get(&uid).cloned().unwrap_or_else(|| uid.to_string());
        let cpu = before.get(&p.pid).map_or(0.0, |b| {
            p.stat.ticks.saturating_sub(*b) as f64 / span * 100.0
        });
        let entry = users.entry(user.clone()).or_default();
        entry.0 += cpu;
        entry.1 += p.rss;
        entry.2 += 1;
        if by_user {
            continue;
        }
        let state = fs::read_to_string(format!("{base}/stat"))
            .ok()
            .and_then(|t| {
                Some(
                    t[t.rfind(')')? + 2..]
                        .split_whitespace()
                        .next()?
                        .to_string(),
                )
            })
            .unwrap_or_default();
        rows.push((p.rss, format!(
            "{{\"name\":{},\"pid\":{},\"status\":{},\"user\":{},\"cpu\":{cpu:.1},\"memory\":{},\"threads\":{}}}",
            quote(&p.name),
            p.pid,
            quote(status(&state)),
            quote(&user),
            p.rss,
            p.stat.threads
        )));
    }
    if by_user {
        let body: Vec<String> = users
            .iter()
            .map(|(user, (cpu, memory, count))| {
                format!(
                    "{{\"user\":{},\"cpu\":{cpu:.1},\"memory\":{memory},\"count\":{count}}}",
                    quote(user)
                )
            })
            .collect();
        println!("[{}]", body.join(","));
        return Ok(());
    }
    rows.sort_by_key(|row| std::cmp::Reverse(row.0));
    let body: Vec<String> = rows.into_iter().map(|(_, r)| r).collect();
    println!("[{}]", body.join(","));
    Ok(())
}

pub fn run(args: &[String]) -> Result<(), String> {
    match args.first().map(String::as_str) {
        Some("history") => history(),
        Some("details") => details(false),
        Some("users") => details(true),
        Some("end") => {
            let pids: Vec<&String> = args[1..]
                .iter()
                .filter(|p| p.parse::<u32>().is_ok())
                .collect();
            if pids.is_empty() {
                return Err("usage: igris procs end <pid>...".into());
            }
            Command::new("kill")
                .args(pids)
                .status()
                .map_err(|e| format!("kill: {e}"))?;
            Ok(())
        }
        Some("watch") | None => {
            let every = args
                .get(1)
                .and_then(|v| v.parse::<u64>().ok())
                .unwrap_or(1500);
            let page = 4096;
            let mut previous = HashMap::new();
            let mut total = 0;
            let mut out = std::io::stdout();
            loop {
                let line = frame(&mut previous, &mut total, page);
                if writeln!(out, "{line}").and_then(|_| out.flush()).is_err() {
                    return Ok(());
                }
                if args.is_empty() {
                    return Ok(());
                }
                thread::sleep(Duration::from_millis(every));
            }
        }
        _ => Err("usage: igris procs [watch <ms> | end <pid>... | history]".into()),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_users_and_states() {
        let map = users_map("root:x:0:0::/root:/bin/bash\nnull:x:1000:1000::/home/null:/bin/zsh\n");
        assert_eq!(map.get(&1000).map(String::as_str), Some("null"));
        assert_eq!(status("S"), "Sleeping");
        assert_eq!(status("Z"), "Zombie");
    }

    #[test]
    fn reads_proc_stat_with_spaces_in_the_name() {
        let line = "42 (Web Content) S 7 42 42 0 -1 4194560 10 0 0 0 150 50 0 0 20 0 12 0 100 1000 300 18446744073709551615";
        let stat = parse_stat(line).unwrap();
        assert_eq!(stat.ppid, 7);
        assert_eq!(stat.ticks, 200);
        assert_eq!(stat.threads, 12);
        assert!(!stat.kernel);
    }

    #[test]
    fn adds_finished_processes() {
        let mut apps = BTreeMap::new();
        let previous = HashMap::from([
            ("1:5".to_string(), ("foot".to_string(), 250)),
            ("2:6".to_string(), ("brave".to_string(), 100)),
        ]);
        let current = HashMap::from([("2:6".to_string(), ("brave".to_string(), 150))]);
        tally(&mut apps, &previous, &current);
        assert_eq!(apps.get("foot"), Some(&2.5));
        assert_eq!(apps.get("brave"), None);
    }

    #[test]
    fn reads_start_time() {
        let stat = "42 (a b) S 1 42 42 0 -1 4194304 1 0 0 0 7 3 0 0 20 0 1 0 98765 1000 100";
        assert_eq!(started(stat), Some(98765));
    }

    #[test]
    fn sums_total_cpu_ticks() {
        assert_eq!(total_ticks("cpu  1 2 3 4\ncpu0 1 1 1 1\n"), 10);
    }
}
