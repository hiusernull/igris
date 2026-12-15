# Igris

Follow [the shared engineering rules](docs/profiles.md). Write project content in English. Avoid unnecessary comments and underscores in module names. Keep macOS and Windows work in separate local commits. Stage only your own changes.

## Test coordination

Run one check at a time across all worktrees. Prefix each build, test, lint or compositor check with `tests/serial` from the repository root. Wait for earlier unwrapped runs to finish first. The shared lock only coordinates commands using this wrapper.

- `tests/serial cargo test --locked`
- `tests/serial node tests/shell.test.js`
- `tests/serial cargo clippy --locked --all-targets -- -D warnings`

Wrap the entire foreground test session once. Do not nest wrappers. Close the test compositor and its helpers before the command exits. Leave other contributors' processes and the user's desktop alone. Use the waiting time for review or documentation.

## Releases

The CI workflow checks pull requests targeting main, pushes to main and version tags. Run `tests/serial tests/check` locally first. The package includes desktop files, templates and assets. Build the installer from the directory where you plan to keep the checkout.

Before tagging, run `tests/serial bash tests/monitors` on a machine with Sway and Quickshell. Select a tested commit on main and match the tag to the version in `crates/igris/Cargo.toml`. A tag such as `v0.1.0` starts another verification run. After it passes, the release job checks the tag and main history, then publishes the source archive and SHA256SUMS. Ordinary pushes do not publish releases.

Download both files from the same release and run `sha256sum -c SHA256SUMS` in their directory before unpacking.
