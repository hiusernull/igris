import QtQuick
import qs.components
import qs.theme
import qs.services

Column {
    id: root

    required property bool start
    readonly property var options: start ? [
        ["legacyPrograms", Theme.classic ? "Show recent programs in Programs" : "Show frequently used programs"],
        ["legacyDocuments", Theme.classic ? "List recently opened documents" : "Show My Recent Documents"]
    ] : [
        [Theme.classic ? "classicQuick" : "lunaQuick", Theme.classic ? "Show Quick Launch" : "Show Desktop shortcut"],
        [Theme.classic ? "classicClock" : "lunaClock", "Show the clock"],
        ["clock24", "Use a 24-hour clock"]
    ]

    spacing: 4

    Label {
        text: root.start ? "Start Menu" : "Taskbar and Notification Area"
        font.bold: true
    }

    Repeater {
        model: root.options

        Entry {
            id: option
            required property var modelData
            readonly property string setting: modelData[0]
            width: root.width
            title: modelData[1]
            card: true
            onClicked: Settings[setting] = !Settings[setting]

            Switch {
                checked: Settings[option.setting]
                onToggled: value => Settings[option.setting] = value
            }
        }
    }

    Label {
        width: root.width
        topPadding: 6
        visible: root.start
        text: "Hiding items keeps the existing history."
        wrapMode: Text.Wrap
        color: Theme.c.onSurfaceVariant
    }
}
