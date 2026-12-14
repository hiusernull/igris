use std::collections::BTreeMap;
use std::process::Command;

use crate::json::quote;

pub fn families(list: &str) -> BTreeMap<String, usize> {
    let mut out = BTreeMap::new();
    for line in list.lines() {
        let family = line.split('\t').next().unwrap_or("").trim();
        if !family.is_empty() && !family.starts_with('.') {
            *out.entry(family.to_string()).or_insert(0) += 1;
        }
    }
    out
}

pub fn run() -> Result<(), String> {
    let out = Command::new("fc-list")
        .args(["--format", "%{family[0]}\t%{style[0]}\n"])
        .output()
        .map_err(|e| format!("fc-list: {e}"))?;
    let list = families(&String::from_utf8_lossy(&out.stdout));
    let body: Vec<String> = list
        .iter()
        .map(|(name, styles)| format!("{{\"name\":{},\"styles\":{styles}}}", quote(name)))
        .collect();
    println!("[{}]", body.join(","));
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn counts_styles() {
        let list = families("Inter\tRegular\nInter\tBold\nNoto Sans\tRegular\n\tx\n");
        assert_eq!(list.get("Inter"), Some(&2));
        assert_eq!(list.len(), 2);
    }
}
