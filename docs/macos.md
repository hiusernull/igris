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

## System Settings

System Settings opens on Appearance. Choose Light, Dark or Liquid Glass, set the accent and panel opacity, or reduce transparency and motion. Open Desktop Profiles to change the desktop style. Pages load on the first visit and stay available until the window closes. This keeps in-progress controls alive while navigating and avoids starting checks for pages you never open.

The sidebar contains 21 pages. Spotlight and the search field also find 12 subpages under Wi-Fi & Network, Bluetooth, Applications and Wallpaper. General links to common tasks including Login Items, Fonts and Lock Screen. In Date & Time, Short date sets the menu bar format when Show date in menu bar is enabled. The weekday and month format is available at the end of the list. Desktop & Dock lets you show the Dock, adjust magnification, reorder pinned apps and choose which spaces appear in the app switcher. The View menu can also restore a hidden Dock.

| Control | Action |
| --- | --- |
| Ctrl + F | Search settings. Use the arrow keys and Return to open a result. |
| Alt + Left or Right | Go back or forward, including nested pages. |
| Page Up or Page Down | Scroll the open page. |
| Escape | Dismiss a menu or search, leave a subpage, or close the window. |
| Red, yellow and green controls | Close, remember the current page on reopening, or toggle the window size. |

The yellow control remembers the route for one reopen within this shell session. It does not create a separate Sway window. Software Update reads cached results when opened. Choose Check Now to request a new check. The Weather card in Notification Center appears when a forecast is available and there is space above the Dock.

The calendar icon follows the system date and opens Notification Center. The folder opens Downloads. Pictures opens the user's picture directory when no image viewer is pinned. The file, settings, downloads and trash icons use local vector artwork. Other desktop entries keep their installed icons inside a common tile.

Click a running app to cycle through its windows. Right-click a Dock icon for window selection, pinning and magnification. An application needs a matching desktop entry for pinning. Preferences live in `$XDG_CONFIG_HOME/igris/macos.json`, with the default configuration root at `~/.config`. File actions use the desktop's URL handler, including its support for `trash:///`.

In the Light and Dark versions of Control Center, click a connectivity icon to toggle a device or its label to open details. Missing devices show an unavailable state. Focus toggles Do Not Disturb. The split circle toggles Dark Mode and the cup keeps the display awake. The clock opens Notification Center.

## Liquid Glass

Open System Settings with Super + comma, choose Appearance, and select the third tile, Liquid Glass. The choice is saved independently of the underlying light or dark color scheme. Select Light or Dark to return to the original controls. The optional **Use Dune wallpaper** row applies the bundled [Dune background](../shell/assets/dune.jpg), an original gradient composition rendered from vector paths. Selecting the appearance alone preserves the current wallpaper.

Open Control Center with Super + A. The layout uses 62-pixel rows and 11-pixel gaps at standard scale. The panel shrinks to fit short outputs. Each surface draws a separate rounded edge. When the desktop has focus, the controls can use a small sample of the configured wallpaper to simulate refraction. Igris does not capture the screen for this effect. Reduce Transparency selects solid surfaces.

- Click a radio icon to toggle it or its text to see devices. Sharing lists compatible installed transfer apps, Bluetooth devices and an email action. This does not implement Apple AirDrop.
- The four circular controls open Mission Control and Displays, switch the underlying color scheme and toggle the Dock. The View menu can restore a hidden Dock. Focus toggles Do Not Disturb.
- Drag or scroll over the thin Display and Sound tracks to adjust their levels. Click their headings to open details. When no device is available, the track opens details instead of adjusting a value.
- The activity badge reflects Igris recording and the existing PipeWire screen sharing and microphone indicators. A recent activity label lasts 15 seconds. This is not an exhaustive camera or application permission monitor.

## Checks and limits

Use [the shared test queue](../CONTRIBUTING.md). The development run used a private D-Bus session, a temporary home, a minimal headless Sway 1.12 configuration, software rendering and a separate validation of the generated SwayFX configuration. It covered the menu bar, right-click removal of a pinned application, Spotlight input and arithmetic, the application grid, Control Center, notifications, settings and the workspace strip. Screenshots used 1440 × 900 light and dark sessions and a 1280 × 720 light session. The dark session also verified opening Desktop Profiles and returning to Appearance with the back button. These are functional checks, not a performance benchmark.

Liquid Glass checks covered switching from Dark and back, preference persistence, opening Sharing and dismissing it with Escape, toggling Focus and Dock visibility, reduced transparency, the wallpaper file argument, and a native 2× capture at 2304 × 1440. The test session had no audio output, Bluetooth adapter, Wi-Fi device or controllable backlight.

The System Settings review opened all 21 top-level pages and 12 nested pages in each of the three appearances. The test session used 1280 × 720 for Light and 1440 × 900 for Dark and Liquid Glass. A separate 1024 × 768 pass checked nine pages at 150% text size with transparency disabled. Keyboard checks covered settings search, opening a VPN page, history navigation, Escape, a scrollable choice menu and a Spotlight search for mouse speed. The Dock test added, reordered and removed favorites in a temporary configuration. These checks cover rendering and selected interactions. They do not exercise every button or hardware state.

A separate pointer test checked 31 links from System Settings, including quick returns from Wi-Fi, the wallpaper picker and the volume mixer. The preference checks read values back from the temporary configuration. Notification tests checked the sound request with sounds enabled, disabled and suppressed by Focus. A private compositor displayed the lock screen with a selected picture, simulated weather and a notification count. Authentication was outside this test. To check panel transitions, open Sharing in Liquid Glass, choose Bluetooth Devices and immediately return to Control Center. The main grid should accept input even while the previous panel fades away.

Hardware actions, real audio playback, real network changes, multi-monitor scaling, live-session locking, installation and idle resource targets still need verification. This branch uses icon previews in the workspace overview. The controls simulate translucent glass with gradients and opacity. Application-owned decorations and blur depend on the app and compositor.

## Wallpaper

[Coastal wallpaper](../shell/assets/coast.jpg) is an optional JPEG backdrop for the macOS profile.
