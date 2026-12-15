# Windows 11 on Sway

Select Windows 11 in the profile picker or run `igris style windows` in an Igris installation that contains this profile. Changing profiles preserves your current wallpaper. **Settings → Personalization → Background** offers two original images alongside files in your wallpaper folder. XP also offers these images through **Super+W**.

## Start and the taskbar

Use the [Windows Start menu](https://support.microsoft.com/en-us/windows/experience/personalization/customize-the-windows-start-menu) and [taskbar](https://support.microsoft.com/en-us/windows/experience/personalization/customize-the-taskbar-in-windows) as visual references. Igris uses the applications installed on your Linux desktop. Right-click a pinned app to manage it. Choose Category, Grid or List under All. Open a category or folder and press Escape to go back. Type to search, or click the taskbar search box directly.

Right-click Start for the Quick Link menu. Right-click empty space on the taskbar for Task Manager and Taskbar settings. Hover over a grouped application to choose a window. Use the arrow keys to move between previews. The network and sound cluster opens Quick Settings. Its arrows open more device controls. The clock opens notifications and the calendar.

| Shortcut | Action |
| --- | --- |
| Left Super or Super+Space | Start |
| Super+S | Search |
| Super+E | Home folder |
| Super+Enter | Terminal |
| Super+I | Settings |
| Super+A | Quick Settings |
| Super+N | Notifications and calendar |
| Super+R | Run |
| Super+X | Quick Link menu |
| Super+X, U | Power submenu |
| Super+Shift+Left or Right | Move the window to another output |
| Super+Alt+R | Screen recording |
| Super+Shift+Alt+R | Random wallpaper from the configured directory |
| Super+F1 | Active keyboard shortcuts |

Choose **Shut down**, **Restart** or **Sign out** to enter the session dialog. Escape dismisses it. In Settings, search for a specific control such as mouse speed and use Back to return to the previous page.

## Implementation limits

Igris implements shell controls, menus, desktop icons and settings on Sway. The Linux file manager, application icons and client-drawn title bars come from installed software. Some system controls need the corresponding device, service or permission. A disconnected audio or network service limits the available actions. XP and Windows 2000 share the settings logic and provide separate navigation, window frames and controls.

The two local Fluent System Icons fonts retain the 200 code points per face used by `shell/lib/fluent.js`. The [Microsoft license](../shell/assets/fonts/LICENSE.fluent) accompanies the files. Extend a subset from the full upstream face before adding a new code point.

## Development checks

Follow the [shared test queue](profiles.md#7-verification-and-delivery). Run `tests/serial node tests/windows.test.js` for pin order, tile filtering, search, preview placement, key collisions and help labels. The shared and macOS suites cover other bindings and application behavior. Validate the complete generated Sway config in an isolated home under both Sway and SwayFX.

For a manual pass, open Search from Start, switch to Quick Settings and the calendar, then right-click the taskbar and dismiss it. Press Super+X, then U and R. Verify that Restart is selected and cancel. Test missing desktop and wallpaper directories before adding sample files. Change profiles with the shell running and check that only the new profile responds to Start.

## Observed results on the integration branch

The complete configurations for Windows 11, XP, 2000, macOS, GNOME and KDE passed validation with Sway 1.12 and SwayFX 0.6.1. A headless session switched through all six profiles and back to Windows 11, opening the launcher and settings on each desktop.

Before the loading and allocator changes, the Windows 11 dark desktop used 218.2 MiB RSS and 161.2 MiB PSS after one minute at 1440 × 900. The repeat measurement was 107.2 MiB RSS and 61.6 MiB PSS. Both measurements cover Quickshell alone. See the [review conditions and limitations](windows-checks.md#memory-and-lifecycle) for the light desktop, panel cycles and profile changes.

## Windows artwork

The shared fallback font `IgrisSymbols.ttf` is a renamed subset of Google's Material Symbols Rounded 2.874. It retains the icon ligatures used by the shell with their variable axes. The original copyright notice is in the font and the [Apache 2.0 license](../shell/assets/fonts/LICENSE.material) accompanies it. When adding symbol names, include their shaped glyphs in the subset and verify each name still forms one glyph. The system font remains available if the bundled font fails to load.

The shell resolves application artwork through `WinArt` so Start, Search, the taskbar and window previews share the same local assets. Applications without an Igris override retain their installed icon. The Settings sidebar uses separate color artwork and falls back to monochrome glyphs in high contrast.

The home, settings, picture, document, video, cloud, sun and clock SVGs in `shell/assets/windows` use [Fluent UI System Icons](https://github.com/microsoft/fluentui-system-icons) from `@fluentui/svg-icons` 1.1.348. The settings gear has an added blue ring. See the [MIT license](../shell/assets/fonts/LICENSE.fluent).

Windows Start stores pin edits in `windowsPinned`. An existing custom `pinned` order, including folders or an empty list, seeds the Windows list. The factory layout adds local system tools and keeps other applications under **Show all**. File Explorer launches PCManFM-Qt and Terminal launches Foot. Built-in tools can be pinned to Start. Their menus omit package removal and desktop file actions.

## Run and panel shortcuts

Alt+F4 dismisses the active Igris panel. When no panel is open, it requests that the focused application close. In Run, Browse returns a path to the input field. Up and Down recall saved commands.

See the [Windows review](windows-checks.md) for tested interactions and remaining checks.
