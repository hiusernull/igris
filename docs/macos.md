# Igris for macOS-style Sway sessions

The profile uses Sway, Quickshell and the existing Igris services. The visual reference is [Apple's macOS interface](https://www.apple.com/macos/). The cloud menu and application actions belong to Igris. The menu bar shows the focused application's name and common window commands. It cannot import every application's own menus.

## Using the profile

Use `igris style macos` in an installed Igris checkout containing this profile. This command changes the session, so the development checks below use a private home. The profile keeps the current wallpaper. Choose **Use Coastal Wallpaper** from the cloud menu to opt into the bundled image.

| Shortcut | Action |
| --- | --- |
| Super + Space | Open Spotlight |
| Super + D | Browse applications |
| Super + A | Open Control Center |
| Super + N | Open notifications and calendar |
| Super + comma | Open System Settings |
| Ctrl + Up or Super + Tab | Show spaces and windows |
| Super + M or Super + minus | Send the focused window to the scratchpad or show a scratchpad window, respectively |
| Super + W | Close the focused window |
| Super + Shift + O | Open the home folder |
| Super + Shift + D | Open Downloads |
| Super + Ctrl + W | Browse wallpapers |
| Super + F1 | Show shortcuts |

The menu symbol ⌘ maps to Super. Type an app, a settings page, a filename or arithmetic into Spotlight. Use the arrow keys to select an item, Enter to open it or copy a result, and Escape to dismiss. The prefixes `:`, `.`, `?` and `>` select actions, emoji, web search and command mode. Use the grid button in an empty search to browse applications.

System Settings opens on Appearance. Choose Light or Dark, set the accent, reduce transparency or motion, and turn Dock magnification on or off. Open Desktop profiles to change the desktop style. The arrows in the header navigate the pages visited in this window.

The calendar icon follows the system date and opens Notification Center. The folder opens Downloads. Pictures opens the user's picture directory when no image viewer is pinned. The file, settings, downloads and trash icons use local vector artwork. Other desktop entries keep their installed icons inside a common tile.

Click a running app to cycle through its windows. Right-click a Dock icon for window selection, pinning and magnification. An application needs a matching desktop entry for pinning. Preferences live in `$XDG_CONFIG_HOME/igris/macos.json`, with the default configuration root at `~/.config`. File actions use the desktop's URL handler, including its support for `trash:///`.

In Control Center, click a connectivity icon to toggle a device or its label to open details. Missing devices show an unavailable state. Focus toggles Do Not Disturb. The split circle toggles Dark Mode and the cup keeps the display awake. The clock opens Notification Center.

## Checks and limits

Use [the shared test queue](../CONTRIBUTING.md). The development run used a private D-Bus session, a temporary home, a minimal headless Sway 1.12 configuration, software rendering and a separate validation of the generated SwayFX configuration. It covered the menu bar, right-click removal of a pinned application, Spotlight input and arithmetic, the application grid, Control Center, notifications, settings and the workspace strip. Screenshots used 1440 × 900 light and dark sessions and a 1280 × 720 light session. The dark session also verified opening Desktop Profiles and returning to Appearance with the back button. These are functional checks, not a performance benchmark.

Hardware actions, real audio playback, real network changes, multi-monitor scaling, lock transitions, installation and idle resource targets still need verification. This branch uses icon previews in the workspace overview. The controls simulate translucent glass with gradients and opacity. Application-owned decorations and blur depend on the app and compositor.

## Wallpaper

[Coastal wallpaper](../shell/assets/coast.jpg) is an optional JPEG backdrop for the macOS profile.
