# Igris

[![CI](https://github.com/hiusernull/igris/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/hiusernull/igris/actions/workflows/ci.yml)
[![GitHub stars](https://img.shields.io/github/stars/hiusernull/igris?style=social)](https://github.com/hiusernull/igris/stargazers)

**Eight desktops. One Sway.** Igris is a collection of Sway dotfiles for Arch Linux. Switch between seven graphical layouts and a keyboard-only Foot session. Each profile has its own controls and shortcuts. A Rust helper builds the color palette from your wallpaper.

[Install](#install) · [Requirements](#requirements) · [Profile commands](#choose-a-profile) · [Displays](docs/displays.md) · [Contributing](CONTRIBUTING.md) · [Security](SECURITY.md) · [MIT license](LICENSE)

**Languages** · [QML](shell) · [Rust](crates/igris) · [JavaScript](shell/lib) · [CSS](templates/windows/gtk.css) · [Lua](config/nvim) · [Shell](config/bash) · [GLSL](shell/shaders/frost.frag)

**Maintainer** · [@hiusernull](https://github.com/hiusernull) · [Contributors](https://github.com/hiusernull/igris/graphs/contributors) · [Report a bug](https://github.com/hiusernull/igris/issues/new/choose) · [Report a security concern privately](https://github.com/hiusernull/igris/security/advisories/new)

## Gallery

| Windows 11 | macOS |
| :---: | :---: |
| [![Start menu and centered taskbar](docs/images/windows.jpg)](docs/images/windows.jpg) | [![Liquid Glass controls and Dock](docs/images/macos.jpg)](docs/images/macos.jpg) |

| GNOME | KDE Plasma |
| :---: | :---: |
| [![Application grid and dash](docs/images/gnome.jpg)](docs/images/gnome.jpg) | [![Launcher with favorites](docs/images/kde.jpg)](docs/images/kde.jpg) |

| Hyprland | Terminal |
| :---: | :---: |
| [![Workspace bar and quick controls](docs/images/hyprland.jpg)](docs/images/hyprland.jpg) | [![Foot with the keyboard guide open](docs/images/terminal.jpg)](docs/images/terminal.jpg) |

| Windows XP | Windows 2000 |
| :---: | :---: |
| [![Luna Start menu](docs/images/xp.jpg)](docs/images/xp.jpg) | [![Classic Start menu and taskbar](docs/images/2000.jpg)](docs/images/2000.jpg) |

Open any preview for the full 1440 × 900 capture. These are isolated Sway sessions with a sample application list. Device controls reflect the available services.

## Choose a profile

After [installation](#install), use Desktop Profiles in Settings or run a command from the table. All eight profiles run on Sway. Graphical sessions share one Quickshell process. Press **Super+F1** to see the active shortcuts.

| Profile | Command | Start here |
| --- | --- | --- |
| [Windows 11](docs/windows11.md) | `igris style windows` | Press Super for Start or Super+A for Quick Settings. |
| [macOS](docs/macos.md) | `igris style macos` | Open Spotlight with Super+Space. Choose an appearance in System Settings. |
| [GNOME](docs/desktops.md#gnome) | `igris style gnome` | Press Super for the overview or Super+A for applications. |
| [KDE Plasma](docs/desktops.md#kde-plasma) | `igris style kde` | Open the launcher with Super or KRunner with Alt+Space. |
| [Hyprland](docs/workspaces.md#hyprland) | `igris style hyprland` | Press Super+D to search or Super+M for the sidebar. |
| [Windows XP](docs/luna.md) | `igris style xp` | Press Ctrl+Esc for Start or Super+I for Control Panel. |
| [Windows 2000](docs/classic.md) | `igris style 2000` | Open Start with Ctrl+Esc or Run with Super+R. |
| [Terminal](docs/workspaces.md#terminal) | `igris style terminal` | Open Foot with Super+Enter. Return to the previous desktop with Super+Shift+F12. |

See the [profile specification](docs/profiles.md) for design goals and the [display guide](docs/displays.md) for multi-monitor controls.

## Layout

```
igris/
├── crates/igris/        Rust: palette, templates, sway IPC, wallpapers, gradients, color picker,
│                        installer, doctor, login theme staging
├── shell/               Quickshell (QML, JS, GLSL)
│   ├── shell.qml
│   ├── theme/           Theme singleton, reads scheme.json live
│   ├── services/        Audio, Net, Power, Media, Notifs, Stats, Brightness, Clips, Shot, Record,
│   │                    Display, Keyboard, Launches, Weather, Emoji, Settings, Panels
│   ├── components/      Icon, Label, Button, Slider, Switch, Stepper, Entry, Header, Island, Panel, Overlay
│   ├── modules/         bar, launcher, notifications, osd, dashboard, connect, clipboard, capture,
│   │                    preferences, session, lock, wallpaper, keys, polkit
│   ├── lib/             fuzzy.js, keys.js
│   └── shaders/         frost.frag, used by the lock screen in GPU mode
├── config/              sway, foot, nvim (Lua), bash, fastfetch, btop, mpv, systemd, environment.d,
│                        xdg-desktop-portal-wlr
├── sddm/                login screen theme (QML)
├── tests/               shell, shortcut, profile and multi-display checks
└── templates/           sway, foot.ini, gtk.css, nvim.lua, btop.theme, imv, sddm.conf
```

## Requirements

```
sudo pacman -S --needed sway swaybg swaylock quickshell qt6-declarative qt6-shadertools qt6-svg \
  foot neovim fastfetch btop pcmanfm-qt qt6ct imv mpv brightnessctl grim slurp wl-clipboard cliphist wtype swappy \
  network-manager-applet libnotify ripgrep wlsunset wf-recorder xdg-desktop-portal-wlr xdg-desktop-portal-gtk \
  inter-font ttf-jetbrains-mono ttf-material-symbols-variable noto-fonts-emoji wqy-microhei unicode-emoji adw-gtk-theme papirus-icon-theme rustup
rustup default stable
```

## Install

Keep the checkout in its permanent location. Igris links configuration files to it. Install the [dependencies](#requirements) first.

```sh
git clone https://github.com/hiusernull/igris.git ~/igris
cd ~/igris
cargo run --locked --release -- install
```

Run `igris doctor` to see which tools and fonts are still missing. `install` also picks pcmanfm-qt for folders, imv for images, mpv for audio and video and Neovim for text, but only for types you have not chosen an app for in `~/.config/mimeapps.list`.

`install` adds one line to `~/.bashrc` that sources `config/bash/igris.bash`: a short prompt with the git branch and a red marker after failures, shared history and a few aliases. Everything else in your `.bashrc` stays as it is.

`install` writes the first theme, compiles the shaders, links `config/*` and `shell` into `~/.config`, and copies the binary to `~/.local/bin/igris`. Without a wallpaper it paints one from the scheme. Anything it would overwrite is renamed to `*.backup-<time>` first. Start a new Sway session to pick up the graphical services and clipboard watchers. Keep `swaylock` installed for the Terminal profile.

## Uninstall

```
igris uninstall
```

removes every link `install` made, moves the newest `*.backup-<time>` of each replaced config back in place and drops the line from `~/.bashrc`. The theme state and the binary stay until you delete them.

## Theme

```
igris wall <image> [dark|light]   derive the scheme from a wallpaper
igris wall next|prev|random       step through the wallpaper folder
igris pick [theme]                copy a screen color, or use it as the seed
igris gradient [dark|light]       paint a dithered wallpaper from the current scheme
igris color <hex> [dark|light]    derive the scheme from one color
igris mode [dark|light]           toggle or set the mode
igris style windows|macos|gnome|kde|xp|2000|hyprland|terminal
igris style return               return from Terminal to the previous graphical profile
igris snap <x> <y> <w> <h> | tile  float the focused window into a screen zone, or tile it again
igris windows                     list windows as JSON
```

The seed color is the most chromatic hue cluster of the image, measured in OKLab. Every role (primary, surfaces, containers, terminal colors) is built in OKLCH and mapped into sRGB, so contrast stays stable for any wallpaper. Output goes to `~/.local/state/igris`: `scheme.json` for the shell, and rendered templates in `generated/`. The shell reloads instantly, sway borders change over IPC, open Neovim instances repaint on `SIGUSR1`, and new foot windows pick up the colors.

Add a template by dropping a file into `templates/`. Use `{{name}}` for `#rrggbb`, `{{name.strip}}` for `rrggbb` and `{{name.rgb}}` for `r, g, b`. `{{mode}}` and `{{wallpaper}}` are also available.

## Displays

Select a monitor in Display settings or enable **Link brightness** to adjust all active displays together. See [Displays and brightness](docs/displays.md) for hardware support, optional `ddcutil`, software dimming and Terminal behavior.

## Tests

Run the portable checks with Rust, rustfmt, Clippy, Node.js and the Arch `unicode-emoji` package installed. The [monitor suite](docs/displays.md#regression-checks) uses a private Sway session and runs separately.

```sh
tests/serial tests/check
tests/serial bash tests/monitors
```

The [CI workflow](.github/workflows/ci.yml) runs the portable checks and an optimized build. See [release instructions](CONTRIBUTING.md#releases) for version tags and checksums.

## Session

sway starts `sway-session.target`, which binds `graphical-session.target`, so user units tied to the graphical session follow sway. In graphical profiles, terminals are `footclient` windows of one socket activated foot server: the server starts with the first terminal, and every further window costs a few MB instead of a whole process. If the server is unavailable, plain `foot` opens instead.

## Session environment

`config/environment/igris.conf` is linked into `~/.config/environment.d`. It enables native Wayland support for Qt and Electron. Screen sharing uses xdg-desktop-portal-wlr. The GTK portal provides desktop preferences and file dialogs.

### Application appearance

Igris generates a shared palette, font and icon theme for GTK 3, GTK 4 and Qt Widgets. The launcher, folder shortcuts and interactive Bash sessions pass the Qt theme on to new applications. PCManFM-Qt uses `qt6ct` and Thunar uses GTK. For older Qt 5 applications, install the optional `qt5ct` plugin. Windows 2000 keeps its classic light controls in both modes.

Folder and navigation icons follow the active desktop. The Windows profiles reuse the artwork from their desktop and Start menu. macOS, KDE and Hyprland use their own folder drawings. GNOME uses Adwaita. The custom themes inherit additional icons from Papirus, Adwaita and hicolor. If `user-dirs.dirs` is missing, the installer registers existing standard folders without moving them.

With adw-gtk-theme installed, Igris publishes a named GTK theme per profile and mode. PCManFM-Qt and Thunar can change appearance while open. Other applications may cache some settings.

When updating an existing installation, run `igris install` to link the new settings and sign back in. Reopen apps that cache their theme at startup. In applications with their own appearance selector, choose the system theme. Sandboxed apps, browsers, games and custom interfaces may use only the light or dark preference or keep their own design.

## Login screen

`sddm/` is an SDDM theme in the same style. `igris sddm` copies it with the current colors and wallpaper to `~/.local/state/igris/sddm` and prints the commands that install it system wide; nothing outside your home is touched until you run them. Preview it first with `sddm-greeter-qt6 --test-mode --theme ~/.local/state/igris/sddm`.

## Keys

These bindings describe the default layout. Profile shortcuts can override them. Check the [active key maps](config/sway/keys) or press Super+F1 in a graphical session.

| Key | Action |
| --- | --- |
| `Super+D`, `Super+Space` | launcher, also a calculator |
| `Super+A` | dashboard |
| `Super+W` | wallpaper picker (`~/Pictures/Wallpapers` or `$IGRIS_WALLPAPERS`) |
| `Super+Escape` | session menu |
| `Super+Ctrl+L` or `Super+Shift+U` | Lock the session |
| `Super+,` | settings |
| `Super+Shift+V` | clipboard history |
| `Super+Z` | snap layouts for the focused window |
| `Super+Tab` | task view: windows of a desktop, desktops, new desktop |
| `Alt+Tab` / `Alt+Shift+Tab` | switch windows in recent order |
| `Super+Shift+S` | screenshot panel |
| `Super+Shift+W` / `Super+Shift+B` / `Super+Shift+A` | Wi-Fi / Bluetooth / sound |
| `Super+Shift+R` / `Super+Ctrl+R` | record a region / the output, again to stop |
| `Super+Shift+P` | pick a color from the screen and copy its hex |
| `Super+F1` | every shortcut, read live from the sway config |
| three fingers left / right | next / previous workspace |
| three fingers up / down, four up | dashboard / close panels, launcher |
| `Super+N` / `Super+Shift+N` | do not disturb / clear notifications |
| `Super+Shift+T` | dark or light |
| `Super+Alt+Left/Right` | Previous or next wallpaper |
| `Super+Alt+R` | Random wallpaper in the default layout, screen recording in Windows 11 |
| `Super+Shift+Alt+R` | Random wallpaper in Windows 11 |
| `Print` / `Ctrl+Print` / `Shift+Print` | region / window / output screenshot, saved and copied |

### Window controls

All seven graphical profiles keep the application's own toolbar and use a thin border by default. Pause over the small grip at the top center of the focused window to reveal minimize, maximize or restore, and close. The controls follow the active profile and hide when the pointer leaves. Fullscreen windows have no grip. Use `Super+Ctrl+B` to cycle the border style of one window. On a system title bar the buttons stay visible.

| Shortcut | Action |
| --- | --- |
| `Alt+F9` or `Super+Shift+-` | Minimize the focused window |
| `Alt+Shift+F9` or `Super+-` | Restore the last minimized window to the current desktop |
| `Alt+F10` | Maximize within the work area or restore the previous size |
| `Alt+F8` or `Super+F8` | Float the window for manual resizing |
| `Super` + right drag | Resize a floating window from anywhere inside it |
| `Super` + left drag | Move a floating window |
| `Super+Ctrl+F8` | Resize with the arrow keys and finish with Enter or Esc |
| `Super+Shift+Space` | Toggle between floating and tiling |
| `Super+Ctrl+M` | Toggle starting new main windows minimized |

You can also drag a floating window's edges or corners. Applications may enforce a minimum size. The resize grip in the bottom right of Settings and Task Manager remembers each panel's dimensions per profile. Double-click the grip to reset them.

In **Settings → System → Multitasking**, choose whether to show title bar controls or start apps minimized. New installations open apps normally by default. The settings keys are `windowButtons` and `startMinimized`. When animations are on, an app icon moves toward the panel during minimize or close and back during restore or open. Compatible SwayFX versions also animate the window itself. Game mode turns off these effects.

## IPC

Everything the keys do is available from scripts:

```
qs -c igris ipc call panel toggle launcher|dashboard|walls|session|wifi|bluetooth|audio|clipboard|capture|preferences|keys|snap|tray|weather|taskview|emoji
qs -c igris ipc call switcher next|prev
qs -c igris ipc call shot region|window|screen|edit
qs -c igris ipc call record region|screen|stop
qs -c igris ipc call display awake|night
qs -c igris ipc call audio up|down|mute|mic
qs -c igris ipc call brightness up|down|status
qs -c igris ipc call media toggle|next|previous
qs -c igris ipc call notifications clear|dnd
qs -c igris ipc call lock lock
```

## Settings

Choose the settings shortcut for your profile. The Windows taskbar, macOS menu bar, GNOME overview and Plasma panel use different layouts. The [Windows guide](docs/windows.md) compares the three Start menus.

Settings live in `~/.config/igris/settings.json` and apply instantly, including when the file is edited by hand: dark mode, animations, bar position, clock format, date in bar, lock and screen off delays, do not disturb, popup time, launcher results, wallpaper and screenshot folders.

## Panels

Wi-Fi lists networks while open and stops scanning when closed. Click a network to join it, a saved or open one connects directly, a secured one asks for the password and shows the failure reason if it does not work. Click the connected network to disconnect or forget it. Bluetooth scans on demand, pairs, trusts and connects new devices in one click, and shows battery levels. Right click the Network or Bluetooth tile in the dashboard, or use its arrow, to open these panels.

Clipboard history is recorded by `cliphist`, two `wl-paste --watch` processes of about 2 MB each. The panel reads it only when opened, previews the selected image, and asks once more before clearing everything. On the Windows design a picked entry is pasted straight into the focused app with `wtype`. Screenshots go to `~/Pictures/Screenshots`, are copied to the clipboard, and can be opened in swappy with Edit last. Recordings go to `~/Videos/Recordings`; while one runs, the bar shows its time and stops it on click.

Sound lists outputs and inputs to switch between, and a slider for every app that plays audio. The launcher ranks apps by how often you open them, evaluates math, runs a shell command after `>`, searches the web after `?` and lists shell actions after `:`, from locking and toggling night light to recording or opening any panel. After `.` (or Super+.) it finds an emoji by name and copies it. The session menu takes L, S, E, R and P, and asks twice before logging out, restarting or shutting down. Chat notifications that offer it can be answered inline from the popup.

The dashboard shows the weather from wttr.in, fetched only while it is open and at most every 30 minutes; set a city in preferences or turn it off.

The shell is also the polkit agent, so apps that need administrator rights ask for the password in a themed dialog instead of failing silently.

The dashboard holds Awake, which keeps the session from idling, Night light, which runs wlsunset at the temperature set in preferences only while it is on, and the keyboard layout, which switches on click.

## Windows design

`igris style windows` uses 8 px corners on windows and flyouts and 4 px corners on controls. A one-pixel stroke defines each flyout without an outer shadow. Panel opacity in Personalization controls the acrylic tint. Turning off Transparency effects makes panels opaque. The taskbar centers the start button, search and tasks, groups network, sound and battery into one button for quick settings, and hides tray icons behind a chevron. Quick settings has the nine Windows tiles with split arrows into the Wi-Fi, Bluetooth and sound pages, brightness and volume sliders and a footer with battery, capture, clipboard and settings. The clock opens notifications above a calendar. Start shows pinned apps, Recommended and All, where All switches between category folders, a grid and a list. The weather button opens the widgets board on the left, `Super+Z` the six snap layouts, and `Super+Shift+V` the clipboard flyout. Settings is a three column window with caption buttons, a Find a setting box, the page and a column with the account, connections and usage; it opens on Home and has Network and internet, Bluetooth and devices and Sound pages.

The taskbar has a Task View button instead of workspace pills, groups windows per app with Windows indicators, keeps pinned apps (right click, Pin to taskbar), previews an app's windows on hover and ends in a show desktop sliver. `Super+Tab` opens task view, where cards can be dragged onto another desktop, and `Alt+Tab` the window switcher. Volume and brightness show the small Windows flyout, notifications arrive as Windows toasts, `Super+.` opens the emoji panel, the capture panel is a snipping toolbar, polkit asks like User Account Control, the session menu is the Shut down dialog, Start's power and account buttons open their menus, and the lock screen has a clock curtain that rises to the sign-in stage. The CPU, memory and temperature meters can be hidden in Themes.

## Rendering

The shell renders in software by default (`//@ pragma Env QT_QUICK_BACKEND=software` in `shell/shell.qml`). On this kind of UI that is cheaper than the GPU path: no GL driver in the process, roughly half the memory, and no render thread waking up. Remove that line to use the GPU; the lock screen then uses the `frost.frag` shader instead of the plain fallback.

## Robustness

The shell runs as the `igris.service` systemd user unit with `Restart=on-failure`. Helpers from launched apps sometimes stay in this unit. Its memory pressure threshold is 4 GiB and its hard limit is 8 GiB for the group. Neither setting reserves memory. After updating an existing linked installation, run `systemctl --user daemon-reload` to apply the limits. The lock state is written to `~/.local/state/igris/locked`, so if the shell dies while the session is locked, the restarted shell locks again and the password prompt comes back instead of a dead screen. The marker is cleared at login by `igris restore`.

## Idle

Enable **Settings → System → Power & lock → Lock only when idle** to keep background jobs running while the lid is open. Set **Lock after** to the desired inactivity timeout (120 minutes for two hours). The password prompt appears even when a fullscreen app inhibits idle actions. In this mode Igris skips dimming, display power-off and automatic suspend. The previous power timers are restored when the option is turned off. The system still handles lid closure and explicit sleep. The corresponding setting in `settings.json` is `lockOnly`.

By default the shell adds a temporary shade 30 seconds before the five-minute lock timeout. Input clears the shade. The screen turns off after ten minutes. Applications such as video players can inhibit idle actions. It also locks whenever logind prepares for sleep, so closing the lid or running `systemctl suspend` never resumes into an open session. On battery it can suspend after an idle time set in preferences. Below 15% and 5% battery it warns once each.

## License

Original Igris code is available under the [MIT license](LICENSE). Third-party fonts and artwork retain their own terms. See the [Fluent System Icons license](shell/assets/fonts/LICENSE.fluent), the [Material Symbols license](shell/assets/fonts/LICENSE.material) and the [artwork credits](docs/windows11.md#windows-artwork).
