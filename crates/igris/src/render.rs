use std::collections::HashMap;

pub fn fill(template: &str, vars: &HashMap<String, String>) -> String {
    let mut out = String::with_capacity(template.len() + 256);
    let mut rest = template;
    while let Some(start) = rest.find("{{") {
        out.push_str(&rest[..start]);
        let tail = &rest[start + 2..];
        match tail.find("}}") {
            Some(end) => {
                let key = tail[..end].trim();
                match vars.get(key) {
                    Some(value) => out.push_str(value),
                    None => out.push_str(&rest[start..start + end + 4]),
                }
                rest = &tail[end + 2..];
            }
            None => {
                out.push_str(&rest[start..]);
                rest = "";
            }
        }
    }
    out.push_str(rest);
    out
}

#[cfg(test)]
mod tests {
    use super::*;

    fn vars() -> HashMap<String, String> {
        HashMap::from([
            ("primary".to_string(), "#ff0000".to_string()),
            ("primary.strip".to_string(), "ff0000".to_string()),
        ])
    }

    #[test]
    fn replaces_known_keys() {
        assert_eq!(
            fill("a {{primary}} b {{ primary.strip }}", &vars()),
            "a #ff0000 b ff0000"
        );
    }

    #[test]
    fn keeps_unknown_keys() {
        assert_eq!(
            fill("{{missing}} {{primary}}", &vars()),
            "{{missing}} #ff0000"
        );
    }

    #[test]
    fn keeps_unterminated_text() {
        assert_eq!(fill("x {{primary", &vars()), "x {{primary");
    }
}
