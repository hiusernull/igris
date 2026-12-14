# Windows profile review

The 14 December 2026 review used the integration branch, a private home, isolated D-Bus and a headless Sway output at 800 × 600, scale 1, with software rendering. The panel sweeps ran separately for each profile. Additional display and memory checks used the output sizes below. The desktop and settings captures show how the shell behaves when device services are unavailable.

## Coverage

| Pass | What was checked |
| --- | --- |
| Panel sweep | Opened and closed 22 Windows 11 panels, 19 XP panels and 15 Windows 2000 panels. Checked the layer names, screenshots and QML diagnostics. Repeated the sweep after fixes. |
| Windows 11 Settings | Opened the 37 distinct destinations exposed by the settings search catalog in light and dark mode. Checked compact layouts, empty states and page headings. |
| Pointer and keyboard | Tested Start to calendar with one taskbar click on each profile, Alt+F4 over Start, Run file browsing, cancellation, selection of a filename containing spaces, the control command and command history. |
| Windows 11 | Changed the taskbar search presentation with a row click and arrow keys, then restored it. Toggled a Start folder using the row and reversed the change with its switch. Tested Tab scrolling and Ctrl+F navigation to a failed update check. |
| XP | Switched Control Panel views. Checked the unavailable clock and printer states. Held Enter on Turn Off Computer and checked that key repeat did not confirm it. |
| Windows 2000 | Tested search while Start was open, the applications mnemonic, empty file and web searches, and the shutdown list. Down followed by Escape kept the original action and the dialog open. |
| Advanced settings | Reviewed 34 destinations each on XP and Windows 2000. Checked search and mouse settings, XP minimize and restore, and Ctrl+Tab on Windows 2000. |
| Window switching | Used two Foot windows on each Windows desktop. Checked that the first forward selection changed focus, closing Start left both windows open, and reverse selection returned to the previous window. |
| Two displays | Used virtual 1600 × 1000 and 1920 × 1080 outputs at 125% and 150%. Checked Start and display settings on both sides and inspected the inactive screen on all three profiles. |
| Larger text | Set text size to 125% and turned off animations and transparency. Reviewed Start, Installed apps, Mouse, Taskbar, Accessibility and Accounts on each profile at 800 × 600. |

Run `tests/serial node tests/windows.test.js` for the static checks. The suite matches search routes to QML views and checks common control declarations for direct handlers or explicitly noninteractive rows. The scan covers 443 declarations at this revision. It cannot prove runtime behavior, enumerate dynamic menu entries, or validate every MouseArea. Use the [shared test queue](profiles.md#7-verification-and-delivery) for all checks.

## Repeating the interaction pass

1. In a disposable session, open Start and press Alt+F4. Check that the panel closes. Reopen Start and click the clock. Verify that the calendar appears immediately.
2. Open Run with Super+R. Select Browse, cancel, then select a file with spaces in its name. The selected path should appear in Run without opening the file. Enter `control`, close the resulting panel and reopen Run. Press Down to inspect history.
3. Open Settings → Personalization → Taskbar on Windows 11. Click Search, change the option with an arrow and Enter, and check the taskbar. Restore the original setting. Tab down past the bottom of the page. Verify that focus stays visible.
4. With hardware and power commands isolated, inspect offline Widgets, an empty tray, failed update checks and unavailable time synchronization. Dismiss power dialogs after testing navigation. Use a disposable mock for any confirmation tests.

## Memory and lifecycle

The initial performance pass used one 1440 × 900 Sway output at scale 1, software rendering and an isolated home. Values come from the Quickshell process in `/proc` and exclude helpers, wallpaper and compositor. Idle samples were taken after 60 seconds with no panels open.

| Windows 11 run | RSS (MiB) | PSS (MiB) |
| --- | ---: | ---: |
| Earlier dark baseline | 218.2 | 161.2 |
| Light, on-demand loading with default allocator settings | 152.8 | 107.1 |
| Light, on-demand loading with service allocator settings | 112.5 | 64.3 |
| Dark, on-demand loading with service allocator settings | 107.2 | 61.6 |
| Light, five seconds after 20 panel cycles | 146.5 | 93.5 |

Both new idle runs with the service settings used two CPU ticks in a minute at 100 ticks per second, approximately 0.03% of one core. They met the [initial idle targets](profiles.md#3-performance-and-lifecycle) in this environment. Panel cycles alternated Start, Quick Settings, Settings and the calendar five times.

### Profile changes

The light-mode test moved from Windows 11 through XP, Windows 2000, macOS, GNOME and KDE and back to Windows 11. Each visit opened the launcher and settings in turn. Each run used a fresh process and kept that process alive across all switches.

| Windows 11 after profile changes | RSS (MiB) | PSS (MiB) |
| --- | ---: | ---: |
| Previous build, one round, 60 seconds idle | 160.4 | 108.0 |
| Compact symbols, one round, 60 seconds idle | 156.5 | 102.2 |
| Compact symbols and on-demand settings, one round, 5 seconds idle | 171.5 | 103.7 |
| Same run, 60 seconds idle | 146.3 | 93.2 |
| Repeat run, 5 seconds after round one | 177.6 | 106.3 |
| Repeat run, 5 seconds after round two | 173.7 | 104.4 |
| Repeat run, 60 seconds after round two | 152.4 | 95.6 |

One minute after a single round the shell used 153.4 MB RSS. The repeat run reached 159.8 MB after two rounds. The [initial target](profiles.md#3-performance-and-lifecycle) is 160 MB, or approximately 152.6 MiB. Transient peaks are higher. These short runs cannot establish a long-term limit.

The test launched Quickshell directly with the same `MALLOC_CONF` as the [user service](../config/systemd/igris.service). This setting applies to builds using jemalloc. Child processes can inherit the variable. The measurements do not predict memory usage on other allocators or a session with live device services.

To repeat the desktop measurements, use an isolated session with the Windows profile and a fixed wallpaper. Read `Rss` and `Pss` in `/proc/<pid>/smaps_rollup` and divide the KiB readings by 1024. For idle CPU, take the change in user and system ticks from `/proc/<pid>/stat`, divide by `getconf CLK_TCK` and by the elapsed seconds, then multiply by 100. Use a fresh process for each idle run and keep the process alive for the entire profile switch test.

## Device coverage

A separate read-only probe loaded the shell services against the host. Wi-Fi connection state, Bluetooth adapter power, audio input and output availability, volume, battery and power profile agreed with the system tools. CUPS was running with no configured printer. Isolated commands simulated three queues, including two with overlapping names. Checks covered state, job counts, default selection, adding a printer, submitting a test page, cancelling jobs and rejecting an unknown queue.

### Follow-up interaction tests

| Area | Setup and result |
| --- | --- |
| Settings | Reopened all 37 Windows 11 routes in light and dark mode and 34 routes on each legacy desktop after changing view creation. Reviewed 142 captures. |
| GPU | Sway used the AMD Radeon render node with Mesa and GLES. Quickshell retained its software Qt Quick backend. Opened Start, settings and Bluetooth on each profile, then checked both mixed-scale virtual outputs with GPU composition. |
| Pairing | A private D-Bus service exposed a test adapter and headset. The first pairing request was rejected. The panel offered retry and sent no trust request. The second attempt paired, set trust, connected, disconnected and reconnected. |
| Printing | Ran a separate CUPS scheduler on a private Unix socket. Set a temporary queue as default. A loopback receiver got the complete 40,141-byte test PDF and matched it byte for byte. Held a second job, verified the count, cancelled it through Igris and verified an empty queue. |
| Power | In disposable sessions, a stand-in for systemctl recorded the commands. Escape sent no command. Shutdown, restart and sleep produced poweroff, reboot and suspend in that order on each profile. The test session entered its lock screen on suspend. |

## Physical verification

The host has no configured printer. A physical print, pairing with an actual accessory, changing live network or audio devices, physical monitor modesetting, login authentication and actual suspend, restart or shutdown require a dedicated hardware session. The isolated tests left the active desktop and its power state untouched. The control scan does not prove every dynamic action or third-party application decoration.
