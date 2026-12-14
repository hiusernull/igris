import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    spacing: Theme.fluent ? 3 : 6

    Label {
        bottomPadding: 4
        text: "Taskbar items"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        icon: "search"
        title: "Search"
        onClicked: searchBox.showMenu()

        Choice {
            id: searchBox
            options: ["Hide", "Search icon only", "Search box"]
            current: Settings.taskbarSearch
            onPicked: index => Settings.taskbarSearch = index
        }
    }

    Repeater {
        model: [["view_carousel", "Task view", "taskbarView"], ["partly_cloudy_day", "Widgets", "weather"], ["monitoring", "Usage meters", "meters"]]

        Entry {
            id: option

            required property var modelData

            width: root.width
            card: true
            icon: modelData[0]
            title: modelData[1]
            onClicked: Settings[modelData[2]] = !Settings[modelData[2]]

            Switch {
                checked: Settings[option.modelData[2]]
                onToggled: value => Settings[option.modelData[2]] = value
            }
        }
    }

    Label {
        topPadding: 8
        bottomPadding: 4
        text: "Taskbar behaviors"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        icon: "vertical_align_bottom"
        title: "Taskbar alignment"
        onClicked: alignment.showMenu()

        Choice {
            id: alignment
            options: ["Left", "Center"]
            current: Settings.taskbarLeft ? 0 : 1
            onPicked: index => Settings.taskbarLeft = index === 0
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "minimize"
        title: "Show smaller taskbar buttons"
        onClicked: Settings.taskbarSmall = !Settings.taskbarSmall

        Switch {
            checked: Settings.taskbarSmall
            onToggled: value => Settings.taskbarSmall = value
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "notifications_unread"
        title: "Show badges on taskbar apps"
        onClicked: Settings.taskbarBadges = !Settings.taskbarBadges

        Switch {
            checked: Settings.taskbarBadges
            onToggled: value => Settings.taskbarBadges = value
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "vertical_align_bottom"
        title: "Automatically hide the taskbar"
        onClicked: Settings.taskbarHide = !Settings.taskbarHide

        Switch {
            checked: Settings.taskbarHide
            onToggled: value => Settings.taskbarHide = value
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "desktop_windows"
        title: "Select the far corner of the taskbar to show the desktop"
        onClicked: Settings.taskbarCorner = !Settings.taskbarCorner

        Switch {
            checked: Settings.taskbarCorner
            onToggled: value => Settings.taskbarCorner = value
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "desktop_windows"
        title: "Show my taskbar on all displays"
        detail: Quickshell.screens.length + (Quickshell.screens.length === 1 ? " display connected" : " displays connected")
        onClicked: Settings.taskbarAll = !Settings.taskbarAll

        Switch {
            checked: Settings.taskbarAll
            onToggled: value => Settings.taskbarAll = value
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "apps"
        title: "When using multiple displays, show my taskbar apps on"
        onClicked: taskFilter.showMenu()

        Choice {
            id: taskFilter
            options: ["All taskbars", "Main taskbar and taskbar where window is open", "Taskbar where window is open"]
            current: Settings.taskbarWhere
            onPicked: index => Settings.taskbarWhere = index
        }
    }
}
