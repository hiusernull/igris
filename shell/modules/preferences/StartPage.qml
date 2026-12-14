import QtQuick
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property bool folders: false
    signal requested

    spacing: Theme.fluent ? 3 : 6

    Entry {
        visible: !root.folders
        width: root.width
        card: true
        icon: "keep"
        title: "Show all pinned apps"
        onClicked: Settings.startExpanded = !Settings.startExpanded

        Switch {
            checked: Settings.startExpanded
            onToggled: value => Settings.startExpanded = value
        }
    }

    Entry {
        visible: !root.folders
        width: root.width
        card: true
        icon: "history"
        title: "Show recommendations"
        detail: "Recently added and opened apps and files"
        onClicked: Settings.startRecommended = !Settings.startRecommended

        Switch {
            checked: Settings.startRecommended
            onToggled: value => Settings.startRecommended = value
        }
    }

    Entry {
        visible: !root.folders
        width: root.width
        card: true
        icon: "folder_open"
        title: "Folders"
        detail: "These folders appear on Start next to the Power button"
        onClicked: root.requested()

        Icon {
            name: "chevron_right"
            size: 16
        }
    }

    Repeater {
        model: root.folders ? Places.list : []

        Entry {
            id: folderRow
            required property var modelData

            width: root.width
            card: true
            icon: modelData.icon
            title: modelData.name
            onClicked: Places.toggle(modelData.key, !Settings.startFolders.includes(modelData.key))

            Switch {
                checked: Settings.startFolders.includes(folderRow.modelData.key)
                onToggled: value => Places.toggle(folderRow.modelData.key, value)
            }
        }
    }
}
