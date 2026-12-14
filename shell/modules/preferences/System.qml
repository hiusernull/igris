import QtQuick
import qs.theme
import qs.components

Column {
    id: root

    property var pages: []
    readonly property var details: ({
            display: "Monitors, brightness, night light, display profile",
            sound: "Volume levels, output, input, sound devices",
            notifications: "Alerts from apps and system, do not disturb",
            power: "Sleep, battery usage, lock screen timeout",
            storage: "Storage space, drives, folders",
            multitasking: "Snap windows, desktops, task switching",
            clipboard: "Cut and copy history, sync, clear",
            about: "Device specifications, rename PC, system version"
        })
    readonly property var keys: ["display", "sound", "notifications", "power", "storage", "multitasking", "clipboard", "about"]

    signal go(string key)

    spacing: Theme.fluent ? 3 : 6

    Repeater {
        model: root.keys.map(k => root.pages.find(p => p.key === k)).filter(p => p)

        Entry {
            required property var modelData

            width: root.width
            card: true
            icon: modelData.icon
            title: modelData.name
            detail: root.details[modelData.key] ?? ""
            onClicked: root.go(modelData.key)

            Icon {
                name: "chevron_right"
                size: 16
            }
        }
    }
}
