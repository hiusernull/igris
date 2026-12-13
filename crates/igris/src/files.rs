use std::collections::VecDeque;
use std::fs;
use std::path::PathBuf;

const SKIP: [&str; 6] = [
    "node_modules",
    "target",
    "__pycache__",
    "venv",
    "build",
    "dist",
];

pub fn rank(name: &str, query: &str) -> Option<u8> {
    let name = name.to_lowercase();
    if name == query {
        Some(0)
    } else if name.starts_with(query) {
        Some(1)
    } else if name.contains(query) {
        Some(2)
    } else {
        None
    }
}

pub fn run(args: &[String]) -> Result<(), String> {
    let query = args
        .first()
        .ok_or("usage: igris files <query> [limit]")?
        .to_lowercase();
    if query.trim().is_empty() {
        return Ok(());
    }
    let limit: usize = args.get(1).and_then(|v| v.parse().ok()).unwrap_or(30);
    let home = PathBuf::from(std::env::var("HOME").map_err(|_| "HOME is not set")?);
    let mut queue = VecDeque::from([(home, 0usize)]);
    let mut found: Vec<(u8, bool, PathBuf)> = Vec::new();
    let mut visited = 0usize;
    while let Some((dir, depth)) = queue.pop_front() {
        let Ok(entries) = fs::read_dir(&dir) else {
            continue;
        };
        for entry in entries.flatten() {
            visited += 1;
            if visited > 80_000 {
                break;
            }
            let name = entry.file_name().to_string_lossy().to_string();
            if name.starts_with('.') {
                continue;
            }
            let Ok(kind) = entry.file_type() else {
                continue;
            };
            let folder = kind.is_dir();
            if let Some(score) = rank(&name, &query) {
                found.push((score, folder, entry.path()));
            }
            if folder && depth < 6 && !SKIP.contains(&name.as_str()) {
                queue.push_back((entry.path(), depth + 1));
            }
        }
    }
    found.sort_by_key(|(score, _, path)| (*score, path.components().count()));
    for (_, folder, path) in found.into_iter().take(limit) {
        println!("{}\t{}", if folder { "d" } else { "f" }, path.display());
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ranks_exact_then_prefix_then_substring() {
        assert_eq!(rank("Notes", "notes"), Some(0));
        assert_eq!(rank("notes.md", "notes"), Some(1));
        assert_eq!(rank("my-notes.md", "notes"), Some(2));
        assert_eq!(rank("todo.md", "notes"), None);
    }
}
