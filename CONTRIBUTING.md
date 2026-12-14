# Igris

Follow [the shared engineering rules](docs/profiles.md). Write project content in English. Avoid unnecessary comments and underscores in module names. Keep macOS and Windows work in separate local commits. Stage only your own changes.

## Test coordination

Run one check at a time across all worktrees. Prefix each build, test, lint or compositor check with `tests/serial` from the repository root. Wait for earlier unwrapped runs to finish first. The shared lock only coordinates commands using this wrapper.

- `tests/serial cargo test --locked`
- `tests/serial node tests/shell.test.js`
- `tests/serial cargo clippy --locked --all-targets -- -D warnings`

Wrap the entire foreground test session once. Do not nest wrappers. Close the test compositor and its helpers before the command exits. Leave other contributors' processes and the user's desktop alone. Use the waiting time for review or documentation.
