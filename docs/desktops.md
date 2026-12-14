# GNOME and KDE Plasma profiles

Igris renders both profiles in Quickshell on Sway. Use `igris style gnome` or `igris style kde`. Both support `igris mode light` and `igris mode dark`.

| Action | GNOME | KDE Plasma |
| --- | --- | --- |
| Open the launcher | Left Super or Super+Space | Left Super or Super+Space |
| Show applications | Super+A | Tab from Kickoff favorites |
| Open system controls | Super+S | Super+A |
| Open notifications and calendar | Super+M or Super+V | Super+M |
| Open Settings | Super+I | Super+I |
| Open KRunner | — | Alt+Space or Alt+F2 |
| Start a terminal | Super+Enter | Super+Enter |
| Split vertically | Super+Ctrl+V | Super+V |
| Lock | Super+L | Super+L |

In the calendar, arrows select days and weeks, Page Up and Page Down change months, and Home returns to today. Settings lets you change the shared date and time format. Each desktop keeps its own favorites.

## GNOME

The [GNOME overview](https://help.gnome.org/gnome-help/shell-introduction.html) guides the layout. Open Activities from the workspace indicator or keyboard. Start typing to search, then press Enter to open a result. In the window overview, select a window with the arrows, use Shift+Left or Shift+Right to move it to another workspace, and change workspaces with Page Up or Page Down.

The dash opens the application grid. Use Page Up and Page Down to browse pages. Right-click an application or press Shift+F10 on a selection to change favorites. The Dash page in Settings can reorder and remove favorites. The top bar clock opens the calendar. The status cluster opens Quick Settings.

## KDE Plasma

The [Plasma desktop](https://kde.org/plasma-desktop/) guides the panel, grouped tasks, virtual desktops and system tray. In Kickoff, use Tab and Shift+Tab to move through categories. Type to search and press Enter to launch. Ctrl+D changes launcher favorites. Ctrl+P changes panel pins for applications. KRunner accepts searches and calculations such as `72*6`.

Right-click the panel to move it between the top and bottom edges. The Plasma Panel page in System Settings offers the same preference. The panel position, task pins and launcher favorites persist separately from the Windows taskbar.

## Verification

Run `tests/serial node tests/desktops.test.js` for shortcut conflicts, keyboard guide entries and favorite changes with unavailable applications. Run the shared checks in [the desktop specification](profiles.md) separately.

Isolated Sway sessions at 1440 × 900 and 800 × 600 covered both appearances across the two sizes. The checks included opening Foot through each launcher, moving one of two Foot windows to a second workspace in Activities, paging through applications, selecting a calendar day, moving and removing favorites with the pointer, changing Plasma pins, and restarting with the panel at the top. Sway and SwayFX both accepted the six graphical configurations.

The sessions used software rendering and disconnected hardware services. They covered missing-device states. Physical audio routing, network changes, Bluetooth pairing, power controls and multi-monitor placement still need device testing. Qt reported occasional keyboard focus warnings when the virtual keyboard disconnected.
