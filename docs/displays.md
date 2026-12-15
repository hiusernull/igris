# Displays and brightness

Windows 11, macOS, GNOME, KDE Plasma, Hyprland, Windows XP and Windows 2000 share the same display service. Open Display settings and choose a monitor on the map or by connector name. Use the slider for that monitor. Brightness keys and quick controls follow Sway focus.

Changes apply to one display by default. Turn on **Link brightness** and move a slider or press a brightness key to send the same target to all active displays. Each device applies its own limits and rounding. The switch persists across graphical sessions. Two different displays at the same percentage can still look different.

| Display setting | How it works | Range |
| --- | --- | --- |
| Brightness · Backlight | Igris reads the panel's Linux backlight and uses `brightnessctl` to write to that device. | 1–100% |
| Brightness · DDC/CI | Igris uses the display's DRM connector to find the I²C bus and reads the monitor's luminance setting with `ddcutil`. | 1–100% |
| Screen dimming · Software only | Quickshell places a transparent black surface on the selected output. Pointer events pass through it. The monitor's backlight stays unchanged. | 20–100% |

Hardware control needs write access. External monitors also need DDC/CI enabled, a connection that passes DDC commands, the optional `ddcutil` package and access to the corresponding I²C device. Igris uses [bus selection](https://www.ddcutil.com/display_selection/), [getvcp](https://www.ddcutil.com/command_getvcp/) and [setvcp](https://www.ddcutil.com/command_setvcp/) for feature 10. If Igris cannot identify or read the controller, the graphical shell offers software dimming. Reopen Display settings after changing hardware support. A failed hardware write leaves the last known level in the interface and shows an error in Display settings. Check the device before retrying.

Software dimming starts at 100% when the shell starts or a removed display returns. The temporary idle shade clears on activity. Disabled outputs can be selected in the display list and enabled again. Igris blocks disabling the last active output. Layout changes have a 15-second confirmation timer.

## Diagnostics

Run these read-only commands inside Sway.

```sh
igris brightness list
qs -c igris ipc call brightness status
```

The first command lists active outputs and their control methods. For a software output, its 100% value means the helper has no physical reading. The second command reports the graphical shell's current values, including dimming and pending changes.

Terminal runs without Quickshell. Its brightness keys call `igris brightness up` and `igris brightness down` on the focused display. Those commands and `igris brightness set OUTPUT PERCENT` control hardware only. They return an error for an unsupported output and leave the other displays alone. Linked brightness and software dimming require a graphical profile.

## Regression checks

Run one command at a time from the repository root with Sway, Quickshell, D-Bus and Python 3 available.

```sh
tests/serial cargo build --locked
tests/serial cargo test --locked
tests/serial bash tests/monitors
```

The monitor test starts an isolated compositor with 1280 × 800 at scale 1 and 1200 × 900 at scale 1.25. It exercises focus, individual and linked changes, the display panel, removal and reconnection in each graphical profile. When Grim is installed, the test also compares pixels immediately outside both launcher edges with the desktop on Windows 11, macOS, KDE and Hyprland. A delayed simulated backlight covers queued updates and a failed write alongside a software display.

A separate visual check measured the same 200 × 200 wallpaper regions before and after independent dimming in all seven graphical profiles. The RGB sums were 94.9% and 85.1% of their starting values for targets of 95% and 85%. These measurements describe rendered pixels. A separate Terminal run opened Foot on both outputs and confirmed that unsupported brightness controls failed on each one. Physical backlight changes, DDC/CI writes, real cable changes and power savings require device testing.
