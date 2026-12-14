# Igris desktop requirements

Igris runs on Sway. The planned profiles are Windows 11, macOS, GNOME, KDE Plasma, a Hyprland-inspired layout, Windows XP, Windows 2000 and a terminal-only session. These are goals. A profile name alone does not imply feature parity.

## Shared expectations

- Load only the selected desktop. Measure cold start, idle CPU and resident memory, then repeat after opening and closing panels. Stop work when the relevant surface closes.
- Match the reference desktop in layout, controls, typography, keyboard navigation, window handling and feedback. Compare equivalent screenshots in an isolated session. Document limitations of Sway and individual applications.
- Coordinate panels, settings, notifications, file manager, terminal, GTK and Qt applications, lock screen and optional login theme. Keep themes original. Use appropriately licensed icons.
- Support light and dark appearances, wallpaper colors, reduced motion and adjustable transparency. Respect historical design details in the classic profiles.
- Make search, settings, networking, Bluetooth, audio, media, power, clipboard, capture, recording and workspace controls functional. Show unavailable states and report failures accurately.
- Start the terminal profile directly in an opaque terminal with no desktop panels or wallpaper process. Keep keyboard access to daily tools, locking and a return to the last graphical profile.
- Preserve user configuration, running applications and profile preferences across changes. Test installation and removal in a disposable home directory.

## Development

Use a single repository with Rust, QML, GLSL, Lua, CSS and JavaScript. Write new code, interface text and documentation in English. Keep underscores out of module names. Omit comments unless required. Keep changes focused and verify them before delivery. Keep local commits separate and publish only on request.

The macOS work and Windows 11 work have separate owners. Isolate profile-specific surfaces and preserve all other profiles when changing a shared entry point.
