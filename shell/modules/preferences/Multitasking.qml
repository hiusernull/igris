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
