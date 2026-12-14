import QtQuick
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property bool folders: false

    spacing: Theme.fluent ? 3 : 6

    Entry {
        visible: !root.folders
        width: root.width
        card: true
        icon: "folder_open"
        title: "Folders"
        detail: "These folders appear on Start next to the Power button"
        onClicked: root.folders = true

        Icon {
            name: "chevron_right"
            size: 16
        }
    }

    Repeater {
        model: root.folders ? Places.list : []

        Entry {
            required property var modelData

            width: root.width
            card: true
            icon: modelData.icon
            title: modelData.name

            Switch {
                checked: Settings.startFolders.includes(parent.parent.modelData.key)
                onToggled: value => Places.toggle(parent.parent.modelData.key, value)
            }
        }
    }
}
