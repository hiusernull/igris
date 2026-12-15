import QtQuick
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.fluent ? 3 : 6

    Entry {
        width: root.width
        card: true
        title: "Window controls"
        detail: "Hover at the top center of a window to minimize, maximize or close it"
        interactive: false

        Switch {
            checked: Settings.windowButtons
            onToggled: value => Settings.windowButtons = value
        }
    }

    Entry {
        width: root.width
        card: true
        title: "Start apps minimized"
        detail: "Hide new main windows until you select them · Super + Ctrl + M"
        interactive: false

        Switch {
            checked: Settings.startMinimized
            onToggled: value => Settings.startMinimized = value
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "open_in_full"
        title: "Resize a window"
        detail: "Press Alt + F8, then drag with Super and the right mouse button"
        interactive: false
    }

    Entry {
        width: root.width
        card: true
        visible: !Theme.legacy
        icon: "splitscreen"
        title: "Snap windows"
        detail: "Super + arrow keys snap the focused window to a half of the screen"
        interactive: false
    }

    Entry {
        width: root.width
        card: true
        visible: !Theme.legacy
        title: "Show snap suggestions to fill the rest of the screen"
        detail: "After snapping a window, pick another one for the free half"
        interactive: false

        Switch {
            checked: Settings.snapAssist
            onToggled: value => Settings.snapAssist = value
        }
    }

    Label {
        topPadding: 14
        bottomPadding: 4
        text: "Desktops"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        icon: "window"
        title: "Show all open windows when I press Alt+Tab"
        interactive: false

        Choice {
            options: ["On all desktops", "Only on the desktop I'm using"]
            current: Settings.switcherAll ? 0 : 1
            onPicked: index => Settings.switcherAll = index === 0
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "desktop_windows"
        title: "Task view"
        detail: "See every desktop and window with Super + Tab"
        onClicked: Panels.toggle("taskview")

        Icon {
            name: "open_in_new"
            size: 16
        }
    }
}
