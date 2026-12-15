# igris

A light, fast desktop for sway. One Quickshell process draws the bar, launcher, notifications, OSD, dashboard, Wi-Fi, Bluetooth and sound panels, clipboard history, screenshot and recording tools, settings, wallpaper picker, shortcut sheet, session menu, polkit dialog and lock screen. The wallpaper itself is shown by swaybg, which costs about 12 MB instead of the 70 MB two full screen Qt surfaces would. A small Rust tool derives a full color scheme from the wallpaper and applies it everywhere.

Nothing polls in the background. Every widget is driven by events from sway IPC, PipeWire, UPower, NetworkManager, BlueZ, MPRIS and logind. Panels are created when they open and destroyed when they close. System stats, track position and the weather are read only while the dashboard is visible.

Igris has seven graphical profiles and a [terminal-only workspace](docs/workspaces.md#terminal). The [Hyprland profile](docs/workspaces.md#hyprland) keeps Sway as the compositor. In Terminal, press Super+Enter to open Foot and Super+Shift+F12 to restore your previous graphical desktop.

## Layout

```
igris/
├── crates/igris/       Rust: palette, templates, sway IPC, wallpapers, gradients, color picker,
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
├── tests/               tests for the shell's JavaScript
└── templates/           sway, foot.ini, gtk.css, nvim.lua, btop.theme, imv, sddm.conf
```

## Requirements

```
sudo pacman -S --needed sway swaybg swaylock quickshell qt6-declarative qt6-shadertools qt6-svg \
  foot neovim fastfetch btop pcmanfm-qt qt6ct imv mpv brightnessctl grim slurp wl-clipboard cliphist wtype swappy \
  network-manager-applet libnotify ripgrep wlsunset wf-recorder xdg-desktop-portal-wlr \
  inter-font ttf-jetbrains-mono ttf-material-symbols-variable noto-fonts-emoji wqy-microhei unicode-emoji adw-gtk-theme papirus-icon-theme rustup
rustup default stable
```

## Install

```
git clone <this repo> ~/igris
cd ~/igris
cargo run --release -- install
igris wall ~/Pictures/Wallpapers/some.jpg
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

```
tests/serial cargo build --locked
tests/serial cargo test --locked
tests/serial node tests/shell.test.js
tests/serial bash tests/monitors
```

## Session

sway starts `sway-session.target`, which binds `graphical-session.target`, so user units tied to the graphical session follow sway. In graphical profiles, terminals are `footclient` windows of one socket activated foot server: the server starts with the first terminal, and every further window costs a few MB instead of a whole process. If the server is unavailable, plain `foot` opens instead.

## Session environment

`config/environment/igris.conf` is linked into `~/.config/environment.d`. It makes Electron apps and Qt apps run natively on Wayland, and sets `_JAVA_AWT_WM_NONREPARENTING` so Java tools such as Burp Suite draw their windows under sway. Screen sharing in browsers, Discord and other apps goes through xdg-desktop-portal-wlr; when an app asks, click the output to share. Qt apps such as pcmanfm-qt take the scheme through qt6ct, GTK apps through adw-gtk3 and the generated gtk.css; the shell itself ignores qt6ct. There is no GNOME or XFCE component: browsers keep their passwords in their own store.

## Login screen

`sddm/` is an SDDM theme in the same style. `igris sddm` copies it with the current colors and wallpaper to `~/.local/state/igris/sddm` and prints the commands that install it system wide; nothing outside your home is touched until you run them. Preview it first with `sddm-greeter-qt6 --test-mode --theme ~/.local/state/igris/sddm`.

## Keys

| Key | Action |
| --- | --- |
| `Super+D`, `Super+Space` | launcher, also a calculator |
| `Super+A` | dashboard |
| `Super+W` | wallpaper picker (`~/Pictures/Wallpapers` or `$IGRIS_WALLPAPERS`) |
| `Super+Escape` | session menu |
| `Super+Ctrl+L` | lock |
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
| `Super+Alt+Left/Right`, `Super+Alt+R` | previous, next or random wallpaper |
| `Print` / `Ctrl+Print` / `Shift+Print` | region / window / output screenshot, saved and copied |

## IPC

Everything the keys do is available from scripts:

```
qs -c igris ipc call panel toggle launcher|dashboard|walls|session|wifi|bluetooth|audio|clipboard|capture|preferences|keys|snap|tray|weather|taskview|emoji
qs -c igris ipc call switcher next|prev
qs -c igris ipc call shot region|window|screen|edit
qs -c igris ipc call record region|screen|stop
qs -c igris ipc call display awake|night
qs -c igris ipc call audio up|down|mute|mic
qs -c igris ipc call brightness up|down
qs -c igris ipc call media toggle|next|previous
qs -c igris ipc call notifications clear|dnd
qs -c igris ipc call lock lock
```

## Settings

The bar sits at the bottom like a taskbar. On the left it shows the weather and CPU, memory and temperature, which open btop on click. In the middle the app menu button, workspaces and an icon for each open window: click to focus, middle click to close. On the right media, tray, screenshot, clipboard, keyboard layout, network, Bluetooth, volume and battery, a clock with the date and the notification bell, and power. `Super+D` or the menu button opens a start menu with pinned and often used apps, All apps, and lock, sleep and power at the bottom; right click pins an app. Typing searches as before. Preferences can move the bar back to the top.

`Super+,` opens the settings panel. Values live in `~/.config/igris/settings.json` and apply instantly, including when the file is edited by hand: dark mode, animations, bar position, clock format, date in bar, lock and screen off delays, do not disturb, popup time, launcher results, wallpaper and screenshot folders.

## Panels

Wi-Fi lists networks while open and stops scanning when closed. Click a network to join it, a saved or open one connects directly, a secured one asks for the password and shows the failure reason if it does not work. Click the connected network to disconnect or forget it. Bluetooth scans on demand, pairs, trusts and connects new devices in one click, and shows battery levels. Right click the Network or Bluetooth tile in the dashboard, or use its arrow, to open these panels.

Clipboard history is recorded by `cliphist`, two `wl-paste --watch` processes of about 2 MB each. The panel reads it only when opened, previews the selected image, and asks once more before clearing everything. On the Windows design a picked entry is pasted straight into the focused app with `wtype`. Screenshots go to `~/Pictures/Screenshots`, are copied to the clipboard, and can be opened in swappy with Edit last. Recordings go to `~/Videos/Recordings`; while one runs, the bar shows its time and stops it on click.

Sound lists outputs and inputs to switch between, and a slider for every app that plays audio. The launcher ranks apps by how often you open them, evaluates math, runs a shell command after `>`, searches the web after `?` and lists shell actions after `:`, from locking and toggling night light to recording or opening any panel. After `.` (or Super+.) it finds an emoji by name and copies it. The session menu takes L, S, E, R and P, and asks twice before logging out, restarting or shutting down. Chat notifications that offer it can be answered inline from the popup.

The dashboard shows the weather from wttr.in, fetched only while it is open and at most every 30 minutes; set a city in preferences or turn it off.

The shell is also the polkit agent, so apps that need administrator rights ask for the password in a themed dialog instead of failing silently.

The dashboard holds Awake, which keeps the session from idling, Night light, which runs wlsunset at the temperature set in preferences only while it is on, and the keyboard layout, which switches on click.

## Windows design

`igris style windows` follows Windows 11 Fluent rules: 8 px corners on windows and flyouts, 4 px on controls, a one pixel stroke and a soft shadow on every flyout, and an acrylic tint whose strength is set by Transparency effects and Panel opacity in Personalization (off makes every panel opaque). The taskbar centers the start button, search and tasks, groups network, sound and battery into one button for quick settings, and hides tray icons behind a chevron. Quick settings has the nine Windows tiles with split arrows into the Wi-Fi, Bluetooth and sound pages, brightness and volume sliders and a footer with battery, capture, clipboard and settings. The clock opens notifications above a calendar. Start shows pinned apps, Recommended and All, where All switches between category folders, a grid and a list. The weather button opens the widgets board on the left, `Super+Z` the six snap layouts, and `Super+Shift+V` the clipboard flyout. Settings is a three column window with caption buttons, a Find a setting box, the page and a column with the account, connections and usage; it opens on Home and has Network and internet, Bluetooth and devices and Sound pages.

The taskbar has a Task View button instead of workspace pills, groups windows per app with Windows indicators, keeps pinned apps (right click, Pin to taskbar), previews an app's windows on hover and ends in a show desktop sliver. `Super+Tab` opens task view, where cards can be dragged onto another desktop, and `Alt+Tab` the window switcher. Volume and brightness show the small Windows flyout, notifications arrive as Windows toasts, `Super+.` opens the emoji panel, the capture panel is a snipping toolbar, polkit asks like User Account Control, the session menu is the Shut down dialog, Start's power and account buttons open their menus, and the lock screen has a clock curtain that rises to the sign-in stage. The CPU, memory and temperature meters can be hidden in Themes.

## Rendering

The shell renders in software by default (`//@ pragma Env QT_QUICK_BACKEND=software` in `shell/shell.qml`). On this kind of UI that is cheaper than the GPU path: no GL driver in the process, roughly half the memory, and no render thread waking up. Remove that line to use the GPU; the lock screen then uses the `frost.frag` shader instead of the plain fallback.

## Robustness

The shell runs as the `igris.service` systemd user unit with `Restart=on-failure` and a 450 MB memory ceiling. The lock state is written to `~/.local/state/igris/locked`, so if the shell dies while the session is locked, the restarted shell locks again and the password prompt comes back instead of a dead screen. The marker is cleared at login by `igris restore`.

## Idle

The shell dims the backlight 30 seconds before it locks after 5 minutes, restores it on any input, and turns outputs off after 10, honoring idle inhibitors such as video players. It also locks whenever logind prepares for sleep, so closing the lid or running `systemctl suspend` never resumes into an open session. On battery it can suspend after an idle time set in preferences. Below 15% and 5% battery it warns once each.
