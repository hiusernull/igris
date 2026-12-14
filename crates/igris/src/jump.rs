use std::collections::HashSet;
use std::fs;
use std::path::{Path, PathBuf};
use std::time::UNIX_EPOCH;

const DIRS: [&str; 9] = [
    "Desktop",
    "Documents",
    "Downloads",
    "Music",
    "Pictures",
    "Pictures/Screenshots",
    "Videos",
    "Videos/Recordings",
    "Projects",
];

fn field<'a>(text: &'a str, key: &str) -> Option<&'a str> {
    let mut main = false;
    for line in text.lines() {
        let line = line.trim();
        if line.starts_with('[') {
            main = line == "[Desktop Entry]";
        } else if main && let Some(value) = line.strip_prefix(key).and_then(|r| r.strip_prefix('='))
        {
            return Some(value);
        }
    }
    None
}

fn program(exec: &str) -> String {
    let first = exec
        .split_whitespace()
        .find(|w| !w.contains('=') && *w != "env")
        .unwrap_or("");
    let first = first.trim_matches(|c| c == '\'' || c == '"');
    first.rsplit('/').next().unwrap_or(first).to_string()
}

fn decode(uri: &str) -> Option<PathBuf> {
    let rest = uri.strip_prefix("file://")?;
    let bytes = rest.as_bytes();
    let mut out = Vec::with_capacity(bytes.len());
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b'%'
            && i + 2 < bytes.len()
            && let Some(b) = std::str::from_utf8(&bytes[i + 1..i + 3])
                .ok()
                .and_then(|h| u8::from_str_radix(h, 16).ok())
        {
            out.push(b);
            i += 3;
        } else {
            out.push(bytes[i]);
            i += 1;
        }
    }
    Some(PathBuf::from(String::from_utf8(out).ok()?))
}

fn attr<'a>(tag: &'a str, name: &str) -> Option<&'a str> {
    let key = format!("{name}=\"");
    let at = tag
        .match_indices(&key)
        .find(|(i, _)| *i == 0 || tag.as_bytes()[i - 1].is_ascii_whitespace())?
        .0
        + key.len();
    let end = tag[at..].find('"')?;
    Some(&tag[at..at + end])
}

fn unescape(text: &str) -> String {
    text.replace("&quot;", "\"")
        .replace("&apos;", "'")
        .replace("&lt;", "<")
        .replace("&gt;", ">")
        .replace("&amp;", "&")
}

fn used(xbel: &str, app: &str, name: &str) -> Vec<PathBuf> {
    let mut out = Vec::new();
    for block in xbel.split("<bookmark ").skip(1) {
        let Some(href) = attr(block, "href").and_then(decode) else {
            continue;
        };
        let mine = block.split("<bookmark:application ").skip(1).any(|a| {
            let exec = attr(a, "exec").map(unescape).unwrap_or_default();
            attr(a, "name").is_some_and(|n| n.eq_ignore_ascii_case(name))
                || (!app.is_empty() && program(&exec) == app)
        });
        if mine {
            out.push(href);
        }
    }
    out.reverse();
    out
}

fn globs(mimes: &HashSet<String>) -> Vec<String> {
    let text = fs::read_to_string("/usr/share/mime/globs2").unwrap_or_default();
    text.lines()
        .filter_map(|line| {
            let mut parts = line.splitn(3, ':');
            let (_, mime, glob) = (parts.next()?, parts.next()?, parts.next()?);
            let ext = glob.strip_prefix("*.")?;
            (mimes.contains(mime) && !ext.contains(['*', '[', '?']))
                .then(|| format!(".{}", ext.to_lowercase()))
        })
        .collect()
}

fn stamp(path: &Path) -> f64 {
    fs::metadata(path)
        .and_then(|m| m.modified())
        .ok()
        .and_then(|t| t.duration_since(UNIX_EPOCH).ok())
        .map_or(0.0, |d| d.as_secs_f64())
}

fn nearby(home: &Path, ends: &[String]) -> Vec<(f64, PathBuf)> {
    let mut files = Vec::new();
    if ends.is_empty() {
        return files;
    }
    for dir in DIRS {
        let Ok(entries) = fs::read_dir(home.join(dir)) else {
            continue;
        };
        for entry in entries.flatten() {
            let name = entry.file_name().to_string_lossy().to_lowercase();
            if name.starts_with('.') || !ends.iter().any(|e| name.ends_with(e.as_str())) {
                continue;
            }
            if entry.file_type().is_ok_and(|t| t.is_file()) {
                files.push((stamp(&entry.path()), entry.path()));
            }
        }
    }
    files.sort_by(|a, b| b.0.total_cmp(&a.0));
    files
}

pub fn run(id: &str) -> Result<(), String> {
    let file = crate::launch::entry(id).ok_or_else(|| format!("no desktop entry for {id}"))?;
    let text = fs::read_to_string(&file).map_err(|e| e.to_string())?;
    let home = PathBuf::from(std::env::var("HOME").map_err(|e| e.to_string())?);
    let data = std::env::var("XDG_DATA_HOME").map_or(home.join(".local/share"), PathBuf::from);
    let xbel = fs::read_to_string(data.join("recently-used.xbel")).unwrap_or_default();
    let app = program(field(&text, "Exec").unwrap_or(""));
    let name = field(&text, "Name").unwrap_or("");
    let mimes: HashSet<String> = field(&text, "MimeType")
        .unwrap_or("")
        .split(';')
        .filter(|m| !m.is_empty() && !m.starts_with("x-scheme-handler/"))
        .map(str::to_string)
        .collect();
    let mut seen = HashSet::new();
    let mut list: Vec<(f64, PathBuf)> = used(&xbel, &app, name)
        .into_iter()
        .filter(|p| p.is_file())
        .map(|p| (stamp(&p), p))
        .collect();
    list.extend(nearby(&home, &globs(&mimes)));
    for (time, path) in list {
        if seen.len() >= 6 {
            break;
        }
        if seen.insert(path.clone()) {
            println!("{time}\t{}", path.display());
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn finds_program_name() {
        assert_eq!(
            program("/usr/bin/mpv --player-operation-mode=pseudo-gui -- %U"),
            "mpv"
        );
        assert_eq!(program("env GDK_BACKEND=x11 'brave' %u"), "brave");
    }

    #[test]
    fn decodes_file_uri() {
        assert_eq!(
            decode("file:///home/a/My%20Doc.txt"),
            Some(PathBuf::from("/home/a/My Doc.txt"))
        );
        assert_eq!(decode("https://x"), None);
    }

    #[test]
    fn reads_bookmarks_by_app() {
        let xbel = r#"<xbel><bookmark href="file:///a.txt" modified="x"><info><metadata><bookmark:applications><bookmark:application name="gedit" exec="&apos;gedit %u&apos;" count="1"/></bookmark:applications></metadata></info></bookmark>
<bookmark href="file:///b.png"><bookmark:application name="Image Viewer" exec="&apos;loupe&apos;"/></bookmark></xbel>"#;
        assert_eq!(
            used(xbel, "gedit", "Text Editor"),
            vec![PathBuf::from("/a.txt")]
        );
        assert_eq!(used(xbel, "loupe", ""), vec![PathBuf::from("/b.png")]);
    }

    #[test]
    fn reads_main_section() {
        let text =
            "[Desktop Entry]\nName=Files\nExec=pcmanfm-qt %U\n[Desktop Action new]\nName=New\n";
        assert_eq!(field(text, "Name"), Some("Files"));
        assert_eq!(field(text, "MimeType"), None);
    }
}
