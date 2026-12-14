use std::path::{Path, PathBuf};
use std::process::{Command, Stdio};

pub fn words(text: &str) -> Result<Vec<String>, String> {
    let mut out = Vec::new();
    let mut word = String::new();
    let mut quote: Option<char> = None;
    let mut started = false;
    let mut chars = text.chars();
    while let Some(c) = chars.next() {
        match (quote, c) {
            (Some(q), c) if c == q => quote = None,
            (Some('"'), '\\') => {
                if let Some(next) = chars.next() {
                    word.push(next);
                }
            }
            (Some(_), c) => word.push(c),
            (None, '"' | '\'') => {
                quote = Some(c);
                started = true;
            }
            (None, '\\') => {
                if let Some(next) = chars.next() {
                    word.push(next);
                    started = true;
                }
            }
            (None, c) if c.is_whitespace() => {
                if started || !word.is_empty() {
                    out.push(std::mem::take(&mut word));
                    started = false;
                }
            }
            (None, c) => word.push(c),
        }
    }
    if quote.is_some() {
        return Err("a quote is not closed".into());
    }
    if started || !word.is_empty() {
        out.push(word);
    }
    Ok(out)
}

fn expand(word: &str) -> PathBuf {
    match word.strip_prefix('~') {
        Some(rest) if rest.is_empty() || rest.starts_with('/') => {
            PathBuf::from(std::env::var("HOME").unwrap_or_default() + rest)
        }
        _ => PathBuf::from(word),
    }
}

fn link(text: &str) -> bool {
    let scheme = text.split_once("://").is_some_and(|(s, _)| {
        !s.is_empty()
            && s.chars()
                .all(|c| c.is_ascii_alphanumeric() || "+.-".contains(c))
    });
    scheme || text.starts_with("www.") || text.starts_with("mailto:")
}

fn found(program: &str) -> bool {
    if program.contains('/') {
        return Path::new(program).is_file();
    }
    std::env::var("PATH")
        .unwrap_or_default()
        .split(':')
        .any(|dir| Path::new(dir).join(program).is_file())
}

fn spawn(program: &str, args: &[String]) -> Result<(), String> {
    Command::new(program)
        .args(args)
        .current_dir(std::env::var("HOME").unwrap_or_else(|_| "/".into()))
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .map(drop)
        .map_err(|e| format!("{program}: {e}"))
}

pub fn run(text: &str) -> Result<(), String> {
    let text = text.trim();
    if text.is_empty() {
        return Err("type a program, folder, document or website".into());
    }
    if link(text) {
        let url = if text.starts_with("www.") {
            format!("https://{text}")
        } else {
            text.to_string()
        };
        return spawn("xdg-open", &[url]);
    }
    let path = expand(text);
    if path.is_absolute() && path.exists() {
        return spawn("xdg-open", &[path.to_string_lossy().into_owned()]);
    }
    let list = words(text)?;
    let (program, args) = list.split_first().ok_or("nothing to run")?;
    let program = expand(program).to_string_lossy().into_owned();
    if !found(&program) {
        return Err(format!(
            "Cannot find '{text}'. Make sure you typed the name correctly, and then try again."
        ));
    }
    let args: Vec<String> = args
        .iter()
        .map(|a| expand(a).to_string_lossy().into_owned())
        .collect();
    spawn(&program, &args)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn splits_words_with_quotes() {
        assert_eq!(
            words(r#"foot -e "nvim a b" 'x y' c\ d"#).unwrap(),
            vec!["foot", "-e", "nvim a b", "x y", "c d"]
        );
        assert_eq!(words(r#"echo """#).unwrap(), vec!["echo", ""]);
        assert!(words("echo \"open").is_err());
    }

    #[test]
    fn spots_links() {
        assert!(link("https://example.com"));
        assert!(link("www.example.com"));
        assert!(!link("foot"));
        assert!(!link("/home/a"));
    }
}
