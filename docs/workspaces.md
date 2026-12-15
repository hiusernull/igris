# Hyprland and Terminal on Sway

Select either profile under Desktop Profiles or use `igris style hyprland` and `igris style terminal`. Both run on Sway. The Terminal card shows the return shortcut before you switch.

## Hyprland

The segmented bar shows numbered workspaces on the current output, the focused title, a centered clock and system controls. It hides secondary information as space gets tight. The launcher, sidebar and focused window border use the active wallpaper palette. Switch between dark and light with Super+Shift+T. Standard Sway uses straight edges on application windows. SwayFX can also apply rounded corners and compositing effects.

| Action | Keys |
| --- | --- |
| Open the launcher | Super+D or Super+Space |
| Cycle apps, actions, commands, web and emoji | Tab or Shift+Tab in the launcher |
| Select a result | Up or Down, then Enter |
| Open quick controls | Super+A |
| Open calendar and notifications | Super+M |
| Collapse or expand the sidebar | Ctrl+B in the sidebar |
| Switch sidebar views | Ctrl+Tab in the sidebar |
| Open Settings | Super+I |
| Change wallpaper | Super+W |
| Open the session menu | Super+Escape |

Use the Top Bar page to hide window titles or media controls. Search modes opens each launcher mode directly. Right-click the launcher button for Settings. Scroll over workspaces to change desktops or over the volume area to adjust sound.

## Terminal

A cold start opens one opaque Foot window with no gaps or outer border. The graphical Igris service, its clipboard watchers and the wallpaper process stay off. The Igris Bash integration uses a short directory prompt. Other shells and user startup scripts keep their own behavior. The terminal palette stays dark.

Entering from an occupied workspace moves the newly started Foot window to a free workspace. Other applications remain open. Opening more terminals tiles them normally. Closing the last window leaves an empty workspace. Press Super+Enter to open another terminal or **Super+Shift+F12** to return to your previous graphical profile. The equivalent command is `igris style return`.

| Action | Keys |
| --- | --- |
| Open a terminal | Super+Enter |
| Read the shortcut guide | Super+F1 |
| Focus or move a window | Super+arrows or Super+Shift+arrows |
| Switch workspaces or transfer a window | Super+1…0 or Super+Shift+1…0 |
| Go to the previous workspace | Super+Backspace |
| Resize | Super+R, arrows, Enter |
| Choose horizontal or vertical split | Super+B or Super+V |
| Toggle fullscreen | Super+F |
| Close the focused window | Super+Q |
| Lock using swaylock | Super+Ctrl+L |

Foot and swaylock must be installed for the terminal and lock actions. The return command uses the installed Igris user service. Install the updated binary, Sway configuration and user units together. A new Sway session picks up the changes to startup programs. The saved profile is in the Igris state directory under `graphical`. A missing or invalid saved profile falls back to Windows 11.

## Verification

Run each command separately from the repository root.

```sh
tests/serial cargo build --locked
tests/serial cargo test --locked
tests/serial node tests/desktops.test.js
tests/serial node tests/profiles.test.js
```

The profile test uses an isolated home with no desktop tools in its search path. It checks all seven round trips, saved wallpaper and bindings, locked transitions and failure recovery. For interactive verification, start two terminals, resize one, send it to workspace 2, change workspaces and return to workspace 1. Check that the picker can start Terminal above an existing application and that the return chord restores the launcher.

The reference run used isolated Sway sessions with software rendering. It exercised the Hyprland layout at 1440 × 900 and 800 × 600, the Terminal session at 1440 × 900, and real Foot, Quickshell and swaylock processes. A temporary service controller replaced the user systemd manager. The units passed static verification. The test ended the isolated compositor after verifying lock activation and refusal of a profile change. A [separate two-display run](displays.md#regression-checks) verified virtual outputs in Hyprland and Terminal. Password authentication, a real user service restart and hardware actions remain unverified.
