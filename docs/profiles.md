# Igris desktop specification

Igris is a single Sway dotfiles repository for Arch Linux. It aims to deliver seven distinct graphical desktops and a terminal-only workspace. A user familiar with the reference desktop should recognize where to open an app, change a setting, manage a window and end a session without reading a manual.

This document distinguishes project goals from released behavior. A feature listed under a target profile still requires implementation and verification. The initial implementation column records the starting point before the profile integration. The last column links to the current implementation notes.

## 1. Scope and ownership

| Profile | Initial implementation | Goal | Implementation notes |
| --- | --- | --- | --- |
| Windows 11 | Taskbar, Start, search, quick settings, Task View and system tools | Fluent appearance and Windows keyboard and pointer behavior throughout | [Windows 11](windows11.md) |
| macOS | Basic menu bar and Dock, shared application grid | Current Golden Gate visual language, application menus, Spotlight, Control Center and Spaces | [macOS](macos.md) |
| GNOME | Top bar and shared grid | Overview-first navigation and coherent Adwaita surfaces | [GNOME](desktops.md#gnome) |
| KDE Plasma | Panel and Kickoff | Configurable Plasma workspace with Breeze controls and KRunner | [KDE Plasma](desktops.md#kde-plasma) |
| Hyprland-inspired | No profile | Keyboard-first tiling and a restrained, wallpaper-aware bar on Sway | [Hyprland](workspaces.md#hyprland) |
| Windows XP | No profile | Luna desktop, two-column Start and period-specific controls | [Windows XP](luna.md) |
| Windows 2000 | No profile | Compact classic desktop, cascading menus and beveled controls | [Windows 2000](classic.md) |
| Terminal | Foot configuration only | Direct terminal session without the graphical shell | [Terminal](workspaces.md#terminal) |

Keep profile changes in focused commits. Coordinate edits to shared files and use the test queue across all checkouts.

## 2. Engineering rules

1. Keep one repository. Rust owns system integration, theme generation, processing, installation and command-line helpers. QML owns the shell and interactions. Use small JavaScript helpers for deterministic UI logic, GLSL for optional shaders, Lua for Neovim and CSS or QSS for application styling. Keep native configuration formats for Sway, systemd, Foot and Bash.
2. Write new code, user-facing strings, errors, documentation, tests and commit messages in English. Preserve user content, filenames and valid localized input. Keep keyboard layouts configurable, including Turkish Q.
3. Never use underscores in module names. Use descriptive PascalCase QML component names and short lowercase Rust module names. Preserve external protocol identifiers and standard library conventions.
4. Omit comments unless the syntax, licensing or a genuinely non-obvious constraint requires one. Prefer clear control flow and names. Keep shell commands out of QML inline scripts. Pass arguments separately and use the Rust helper for multi-step system work.
5. Build Igris surfaces from original components. Use reference screenshots to match hierarchy, measurements and behavior. Reuse appropriately licensed fonts and icons with attribution. Keep the existing user wallpaper unless the user chooses a replacement.
6. Share service data and operations. Let each profile own layout, controls, labels, focus order, shortcuts, spacing, animation and styling. Avoid scattered per-profile conditionals by selecting components at their entry points.
7. Avoid extra runtimes, daemons and dependencies unless the existing stack cannot meet a documented need. Evaluate their effect on cold start, idle memory and maintenance. Keep ordinary Sway functional. Enable SwayFX-specific effects only on compatible installations.
8. Preserve active user work and local configuration. Run development checks in an isolated home and compositor. Never restart the live shell, change the active profile, apply an SDDM theme, modify package state or alter hardware as a side effect of testing.

## 3. Performance and lifecycle

The existing Windows plan targets less than 160 MB of idle Quickshell RSS and less than 0.5% idle CPU. Use these as initial graphical targets and record the measurement units. These figures remain goals until measured consistently.

- Run one graphical shell per session. Construct the selected bar, launcher and desktop. Do not instantiate six other desktop trees in the background.
- Load panels and heavy settings pages on demand. Stop scans, timers, file searches and subscriptions when no visible consumer needs them. Keep a clock at minute precision unless seconds are displayed. Use shared event sources across outputs.
- Prefer event delivery from Sway IPC, PipeWire, NetworkManager, BlueZ, UPower, MPRIS and logind. Rate-limit expensive reads, cancel stale search work and bound caches. A failed network request must not cause a tight retry loop.
- Keep software rendering usable without blur. Offer optional compositor effects, reduced motion and opaque surfaces. Put wallpaper display in a lightweight process. Avoid full-screen background textures per panel.
- Measure cold start to an interactive desktop, one minute idle, each main panel, twenty open and close cycles and repeated profile switches. Record shell RSS, helper-process memory, CPU usage, process count, display count, scale and rendering backend. Check retained memory after settling. A single RSS sample cannot establish a leak.
- For the terminal profile, count Foot and essential services separately. Verify there is no Quickshell, graphical dashboard, wallpaper renderer, clipboard history watcher or weather service started by Igris.

## 4. Features shared by graphical profiles

The following defines the intended behavior. Location and presentation follow each reference desktop.

| Area | Expected behavior |
| --- | --- |
| Launch and search | Keyboard and pointer activation, app ranking, pinned and recent items, file and folder results, settings deep links, calculator, explicit command mode, web search, emoji and shell actions. Clear empty, pending and failure states. |
| Tasks and windows | Activate, open another instance, minimize, restore, close, select among grouped windows, mark attention, manage floating and tiled layouts, switch recent windows and move between workspaces and outputs. |
| Desktop and spaces | Per-output bars, workspace selection, creation, naming and moving windows. Profile-appropriate context menus, desktop icons, overview and drag operations where supported. |
| Connections | Show wired status, Wi-Fi networks, connection state and failure reasons. Pair and disconnect Bluetooth devices, show battery where available. Expose VPN, airplane mode, proxy and hotspot controls when supported. |
| Sound and media | Switch output and input, control app volume, mute and microphone, media title and artwork, playback and supported transport actions. Show capture indicators. |
| Power and display | Battery state and warnings, power modes, brightness, night light, keep-awake, display arrangement, resolution, refresh, scale, rotation and projection. Provide a timed rollback for display changes. |
| Notifications and time | Notification history, grouping, dismiss, clear, reply when offered, sender preferences, sounds, Do Not Disturb, focus timer, calendar, date format, week start and time zone. Restore preferences after overlapping focus and game sessions. |
| Clipboard and input | Opt-in history controls, previews, text and image copy, pin, delete, clear confirmation, paste where supported, emoji, symbols, keyboard layouts and a searchable shortcut guide. |
| Capture | Region, focused window and screen capture, delay, copy, edit, recording start and stop, elapsed time, saved location. Distinguish cancel, failure and successful file creation. |
| Personalization | Discoverable profile picker, dark and light appearances, accent and wallpaper colors, slideshows, lock background, fonts, text scaling, contrast, animation and transparency controls. Persist choices without contaminating other profiles. |
| Settings | Searchable pages for system, display, audio, devices, networking, appearance, apps, defaults, startup, account, time, language, gaming, accessibility, privacy, storage, updates and device information. Deep links must open the requested page. |
| Applications | Consistent GTK and Qt menus, fields, toolbars, sidebars, selection and dialogs. Coordinate PCManFM-Qt, Foot, Bash, Neovim, btop, imv and other supported apps. Document limits of client-drawn decorations. |
| System tools | Task manager, resource views, running applications, startup entries and user services. Require deliberate actions for closing processes or emptying trash. Surface command failures. |
| Session | Lock, idle dimming, display power, suspend and resume, sign out, restart and shutdown with confirmation. Keep authorization prompts and locking available across transitions. Treat the SDDM login theme as a separately applied system integration. |

## 5. Profile details and first acceptance flows

### macOS

Use [Apple's macOS Golden Gate design](https://www.apple.com/macos/) as the visual target. Use the Igris identity. Keep translucent layers readable against detailed photography and provide solid-color fallbacks.

- Top menu bar with active app name, useful application and desktop actions, window navigation, help, status indicators, search, Control Center and time. Clearly distinguish Igris actions from application-exported menus.
- Floating Dock with a curved translucent surface, consistent icon sizing, hover feedback, running indicators, pinned applications, window selection, folders, settings and Trash. Fit small displays without clipping.
- Spotlight with immediate input focus, keyboard navigation, calculator, apps, settings, files and quick actions. Offer an application browser separate from text results.
- Control Center with distinct connectivity controls, appearance, focus, display, audio and media. Notification Center opens from the clock and combines history with the calendar.
- Mission Control with a workspace strip and grouped windows. Support moving, selecting and closing windows and creating spaces. Label icon-based previews honestly when live capture is unavailable.
- System Settings with leading window controls, compact sidebar, search and clear grouping. Coordinate GTK and Qt controls, file manager, session prompts, notifications and lock appearance. Respect application-owned title bars.

**First flow.** Launch from Spotlight, switch windows from the Dock, adjust a supported control, open a space, find a setting by name and return to the same application. Repeat in both appearances with motion disabled.

### Windows 11

See the [Windows profile comparison](windows.md) and the [verification record](windows-checks.md) for tested behavior and current limits.

- Fluent taskbar, centered Start, search, pinned and running apps, notification area, system tray, clock and optional weather and resource buttons. Keep the left-side buttons individually actionable.
- Start folders, recommendations and app views. Quick Settings, notification calendar, widgets, Task View, window switching, Snap layouts and assistance, Run, clipboard, emoji and capture panels.
- Windows-style Settings, Task Manager, lock and session dialogs, context menus, GTK and Qt styling. Track preview capture, edge snapping and snap groups separately.

**First flow.** Open Start with Super, find and pin an app, open multiple windows, select a specific preview, minimize and restore, place the window and open Quick Settings.

### GNOME

Use the [GNOME desktop](https://www.gnome.org/) as the reference. Provide a slim top bar, centered clock, workspace indicator, overview, favorites dash, application grid, integrated search, quick settings and Adwaita-style controls.

**First flow.** Enter the overview with Super, type to launch, move a window to another workspace and open calendar and system controls.

### KDE Plasma

Use [KDE Plasma](https://kde.org/plasma-desktop/) as the reference. Provide a configurable panel, Kickoff, KRunner-style commands, grouped tasks, tray popups, widgets, virtual desktops, Breeze controls and a categorized settings experience.

**First flow.** Pin an app, start it via search, switch audio devices, move the panel and verify the preference survives a restart.

### Hyprland-inspired

Keep Sway as the compositor. Compare [end-4](https://github.com/end-4/dots-hyprland), [HyDE](https://github.com/HyDE-Project/HyDE), [Caelestia](https://github.com/caelestia-dots/shell) and [ML4W](https://github.com/mylinuxforwork/dotfiles). The proposed layout uses a thin segmented top bar, numbered workspaces, centered clock, restrained status cluster, contrasting focus border, centered search and a collapsible side panel.

**First flow.** Launch two applications, tile them, resize, transfer one between workspaces and return using the keyboard alone.

### Windows XP

Use [Windows XP Professional screenshots](https://guidebookgallery.org/screenshots/winxppro/) as a reference for Luna blue, the green Start button, account header, two-column Start menu, All Programs, labeled tasks, notification area, grouped windows and period-specific controls.

**First flow.** Open a personal folder, navigate All Programs, select a window from a task group and reach the session dialog.

### Windows 2000

Use [Windows 2000 Professional screenshots](https://guidebookgallery.org/screenshots/win2000pro/) as a reference for a compact taskbar, single-column Start, cascading submenus, beveled gray controls, rectangular windows, blue active titles and high-contrast selection. Keep classic geometry distinct from modern profiles.

**First flow.** Navigate Programs entirely by keyboard, go back one menu with Escape, open Run and switch between labeled tasks.

### Terminal

Start with a single opaque Foot window filling the available area. Use a plain background and short prompt. Do not start a bar, dock, desktop widgets, splash or automatic system summary. Open the second terminal as a normal tiled window. Leave terminal Control and Alt bindings available to applications.

**First flow.** Start at a prompt, create and move a second terminal, close the last window, open a new one, lock, unlock and return to the last graphical profile without relying on a shell IPC endpoint.

## 6. Profile lifecycle and keyboard policy

- Preserve the existing `igris style windows|xp|2000|macos|gnome|kde|hyprland|terminal` interface. Use `igris style return` to restore the previous graphical profile.
- Switch styling and active components together. Preserve running applications, independent pin lists and the user's wallpaper. Save the last graphical profile before entering terminal mode. Prevent transitions while locked. Recover the last working configuration after an error.
- Keep `Super+Enter` for a terminal, `Super+F1` for help and `Super+Ctrl+L` for lock. Use profile-specific keys for launch, overview, settings, search and notification controls. Generate help from the active bindings and common bindings together.
- The terminal defaults use Super with arrows for focus, Shift with those keys for movement, Super with digits for workspaces, Super+Shift with digits for transfers, Super+F for full screen, Super+Q for close and Super+Shift+F12 for graphical return. Check every combination against the installed layout.
- Keep system-wide defaults, user overrides and profile preferences distinct. Honor XDG directories consistently. Serialize concurrent profile and theme updates. Back up ordinary files and symbolic links before installation. Preserve existing shell startup content even when it cannot be decoded as UTF-8.

## 7. Verification and delivery

**Known baseline issues.** Recheck installation rollback, startup file preservation, ordinary Sway compatibility, duplicate QML type names, the first window-switch selection, concurrent theme writes, shortcut discovery, failed update queries and failed recordings. Existing tests do not exercise all of these paths.

**Shared test queue.** Run one check at a time across all worktrees. Wait for any earlier unwrapped run to finish. From the repository root, use `tests/serial cargo test --locked`, `tests/serial node tests/shell.test.js` or the same prefix with another command. The wrapper takes a common Git lock, lowers CPU priority and limits Cargo jobs and Rust test threads to one. It only coordinates participating invocations. Wrap a whole foreground compositor test once, including its cleanup. Never nest the wrapper or leave test processes running after releasing the lock.

**Verification order**

1. Run `cargo fmt --all -- --check`, `cargo test --locked`, `node tests/shell.test.js` and the relevant profile tests. Track `cargo clippy --locked --all-targets -- -D warnings` separately from build success.
2. Render templates for each affected profile in an isolated home. Check unresolved substitutions, duplicate bindings, both Sway variants and diagnostic output even when the exit code is zero.
3. Launch Quickshell in a private Wayland session. Check each IPC action produces exactly one intended surface. Exercise keyboard focus, pointer dismissal, empty data, missing devices, disconnected services and rapid reopening.
4. Compare screenshots at small and large resolutions, light and dark appearances, fractional scaling and multiple monitors. Check long names, text scaling, reduced motion and zero transparency. Record which configurations were actually exercised.
5. Verify representative real-device actions separately with appropriate authorization. Explicitly label simulations, unavailable hardware, open bugs and untested features.
6. Save focused local commits regularly. Stage exact paths or hunks. Never include another contributor's unfinished edits. Keep Windows and macOS branches separate. Review shared changes before merging. Push only on explicit request.

A profile is ready when its core flow, failure handling, persistence, performance and visual checks have evidence. Report remaining gaps even when the automated tests pass.
