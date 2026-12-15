use std::env;
use std::path::{Path, PathBuf};

pub struct Paths {
    pub root: PathBuf,
    pub home: PathBuf,
    pub config: PathBuf,
    pub state: PathBuf,
    pub generated: PathBuf,
}

fn xdg(key: &str, home: &Path, fallback: &str) -> PathBuf {
    env::var_os(key)
        .map(PathBuf::from)
        .filter(|p| p.is_absolute())
        .unwrap_or_else(|| home.join(fallback))
}

impl Paths {
    pub fn detect() -> Result<Self, String> {
        let home = PathBuf::from(env::var_os("HOME").ok_or("HOME is not set")?);
        let root = env::var_os("IGRIS_ROOT")
            .map(PathBuf::from)
            .unwrap_or_else(|| PathBuf::from(concat!(env!("CARGO_MANIFEST_DIR"), "/../..")));
        let root = root
            .canonicalize()
            .map_err(|e| format!("repository not found at {}: {e}", root.display()))?;
        let config = xdg("XDG_CONFIG_HOME", &home, ".config");
        let state = xdg("XDG_STATE_HOME", &home, ".local/state").join("igris");
        let generated = state.join("generated");
        Ok(Self {
            root,
            home,
            config,
            state,
            generated,
        })
    }

    pub fn data(&self) -> PathBuf {
        xdg("XDG_DATA_HOME", &self.home, ".local/share")
    }

    pub fn expand(&self, text: &str) -> PathBuf {
        match text.strip_prefix("~/") {
            Some(rest) => self.home.join(rest),
            None => PathBuf::from(text),
        }
    }
}
