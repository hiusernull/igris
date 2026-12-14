# Windows profile review

The 14 December 2026 review used the integration branch, a private home, isolated D-Bus and a headless Sway output at 800 × 600, scale 1, with software rendering. Each profile ran separately. The desktop and settings captures show how the shell behaves when device services are unavailable.

## Coverage

| Pass | What was checked |
| --- | --- |
| Panel sweep | Opened and closed 22 Windows 11 panels, 19 XP panels and 15 Windows 2000 panels. Checked the layer names, screenshots and QML diagnostics. Repeated the sweep after fixes. |
| Windows 11 Settings | Opened the 37 distinct destinations exposed by the settings search catalog in light and dark mode. Checked compact layouts, empty states and page headings. |
| Pointer and keyboard | Tested Start to calendar with one taskbar click on each profile, Alt+F4 over Start, Run file browsing, cancellation, selection of a filename containing spaces, the control command and command history. |
| Windows 11 | Changed the taskbar search presentation with a row click and arrow keys, then restored it. Toggled a Start folder using the row and reversed the change with its switch. Tested Tab scrolling and Ctrl+F navigation to a failed update check. |
| XP | Switched Control Panel views. Checked the unavailable clock and printer states. Held Enter on Turn Off Computer and checked that key repeat did not confirm it. |
| Windows 2000 | Tested search while Start was open, the applications mnemonic, empty file and web searches, and the shutdown list. Down followed by Escape kept the original action and the dialog open. |

Run `tests/serial node tests/windows.test.js` for the static checks. The suite matches search routes to QML views and checks common control declarations for direct handlers or explicitly noninteractive rows. The scan covers 435 declarations at this revision. It cannot prove runtime behavior, enumerate dynamic menu entries, or validate every MouseArea. Use the [shared test queue](profiles.md#7-verification-and-delivery) for all checks.

## Repeating the interaction pass

1. In a disposable session, open Start and press Alt+F4. Check that the panel closes. Reopen Start and click the clock. Verify that the calendar appears immediately.
2. Open Run with Super+R. Select Browse, cancel, then select a file with spaces in its name. The selected path should appear in Run without opening the file. Enter `control`, close the resulting panel and reopen Run. Press Down to inspect history.
3. Open Settings → Personalization → Taskbar on Windows 11. Click Search, change the option with an arrow and Enter, and check the taskbar. Restore the original setting. Tab down past the bottom of the page. Verify that focus stays visible.
4. With hardware and power commands isolated, inspect offline Widgets, an empty tray, failed update checks and unavailable time synchronization. Dismiss power dialogs after testing navigation. Use a disposable mock for any confirmation tests.

## Open checks

- Real PipeWire, NetworkManager, Bluetooth, printers, power management, authentication, package installation and session transitions need device or service coverage. No physical power action was performed.
- Check mixed display scales, multiple outputs, GPU rendering, long labels, text scaling and third-party application chrome. XP and Windows 2000 still share advanced settings pages with Igris.
- Windows 11 remains above the [idle memory target](profiles.md#3-performance-and-lifecycle). Repeat one-minute measurements, opening cycles and profile switches before drawing conclusions about retained memory. See the [existing measurements](windows11.md#observed-results-on-the-integration-branch).
