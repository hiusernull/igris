import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

Column {
    spacing: 9

    Label {
        width: parent.width
        text: "Choose the layout for your desktop, menus and panels."
        wrapMode: Text.WordWrap
        color: Theme.c.onSurfaceVariant
        bottomPadding: 6
    }

    Repeater {
        model: [
            ["macos", "macOS", "Menu bar, Dock and Spotlight", "laptop_mac"],
            ["windows", "Windows 11", "Taskbar, Start and quick settings", "window"],
            ["xp", "Windows XP", "Luna taskbar and two-column Start menu", "desktop_windows"],
            ["2000", "Windows 2000", "Classic menus and beveled controls", "computer"],
            ["gnome", "GNOME", "Top bar, Activities and app grid", "apps"],
            ["kde", "KDE", "Panel, Kickoff and task list", "desktop_windows"],
            ["hyprland", "Hyprland", "Floating bar, launcher and sidebar", "view_quilt"],
            ["terminal", "Terminal", "Foot only. Return with Super+Shift+F12", "terminal"]
        ]

        Entry {
            id: profile
            required property var modelData
            width: parent.width
            card: true
            title: modelData[1]
            detail: modelData[2]
            icon: modelData[3]
            interactive: modelData[0] !== Theme.style
            onClicked: Panels.selectProfile(profile.modelData[0])
            Icon {
                name: profile.interactive ? "chevron_right" : "check_circle"
                color: profile.interactive ? Theme.c.onSurfaceVariant : Theme.macAccent
                fill: 1
            }
        }
    }
    Button { text: "Appearance"; icon: "contrast"; onClicked: Panels.settings("appearance") }
}
