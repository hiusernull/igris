# Windows 11 on Sway

Select Windows 11 in the profile picker or run `igris style windows` in a Igris installation that contains this profile. Changing profiles preserves your current wallpaper. **Settings → Personalization → Background** offers two original images alongside files in your wallpaper folder. XP also offers these images through **Super+W**.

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

Igris implements shell controls, menus, desktop icons and settings on Sway. The Linux file manager, application icons and client-drawn title bars come from installed software. Some system controls need the corresponding device, service or permission. A disconnected audio or network service limits the available actions. Advanced XP and 2000 settings reuse Igris pages.

The two local Fluent System Icons fonts retain the 200 code points per face used by `shell/lib/fluent.js`. The [Microsoft license](../shell/assets/fonts/LICENSE.fluent) accompanies the files. Extend a subset from the full upstream face before adding a new code point.

## Development checks

Follow the [shared test queue](profiles.md#7-verification-and-delivery). Run `tests/serial node tests/windows.test.js` for pin order, tile filtering, search, preview placement, key collisions and help labels. The shared and macOS suites cover other bindings and application behavior. Validate the complete generated Sway config in an isolated home under both Sway and SwayFX.

For a manual pass, open Search from Start, switch to Quick Settings and the calendar, then right-click the taskbar and dismiss it. Press Super+X, then U and R. Verify that Restart is selected and cancel. Test missing desktop and wallpaper directories before adding sample files. Change profiles with the shell running and check that only the new profile responds to Start.

## Observed results on the integration branch

The complete configurations for Windows 11, XP, 2000, macOS, GNOME and KDE passed validation with Sway 1.12 and SwayFX 0.6.1. A separate 1440 × 900 headless Sway session switched from Windows 11 through XP, 2000 and macOS and back to Windows 11. The corresponding launcher opened after each switch. A second Windows 11 pass checked Start, Settings, Quick Settings, the calendar and the Quick Link submenu at 800 × 600.

With one 1440 × 900 output at scale 1 and software rendering, Windows 11 dark mode used 218.2 MiB RSS and 161.2 MiB PSS for Quickshell after a minute without opening panels. Early samples before opening Start were 168.3 MiB RSS on XP and 154.7 MiB on 2000. These early samples do not represent steady-state use. The graphical memory target remains open. Helpers and the compositor are excluded.

The private session had no real PipeWire, system bus, network or Bluetooth devices. Power commands were isolated. Hardware operations, power transitions, multi-output layouts, fractional scaling and long-run memory retention need separate checks.

## Windows artwork

The shell resolves application artwork through `WinArt` so Start, Search, the taskbar and window previews share the same local assets. Applications without a Igris override retain their installed icon. The Settings sidebar uses separate color artwork and falls back to monochrome glyphs in high contrast.

The home, settings, picture, document, video, cloud, sun and clock SVGs in `shell/assets/windows` use [Fluent UI System Icons](https://github.com/microsoft/fluentui-system-icons) from `@fluentui/svg-icons` 1.1.348. The settings gear has an added blue ring. See the [MIT license](../shell/assets/fonts/LICENSE.fluent).

Windows Start stores pin edits in `windowsPinned`. An existing custom `pinned` order, including folders or an empty list, seeds the Windows list. The factory layout adds local system tools and keeps other applications under **Show all**. File Explorer launches PCManFM-Qt and Terminal launches Foot. Built-in tools can be pinned to Start. Their menus omit package removal and desktop file actions.

## Run and panel shortcuts

Alt+F4 dismisses the active Igris panel. When no panel is open, it requests that the focused application close. In Run, Browse returns a path to the input field. Up and Down recall saved commands.

See the [Windows review](windows-checks.md) for tested interactions and remaining checks.
