import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: root

    required property string name
    required property int size
    readonly property string art: name.startsWith("folder") ? "folder" : ({
        "computer": "computer", "user-desktop": "computer", "network-workgroup": "network",
        "network-wired": "network", "user-trash": "trash", "preferences-desktop-theme": "computer"
    })[name] ?? ""
    readonly property string symbol: ({
        "folder-pictures": "photo", "folder-music": "music_note", "folder-recent": "schedule",
        "folder-documents": "description", "printer": "print", "audio-volume-high": "volume_up",
        "system-search": "search", "help-browser": "question_mark", "utilities-terminal": "open_in_new",
        "preferences-system": "settings", "avatar-default": "person", "x-office-calendar": "calendar_month"
    })[name] ?? ""

    width: size
    height: size

    Image {
        anchors.fill: parent
        source: root.art ? root.art + ".svg" : ""
        sourceSize.width: root.size
        sourceSize.height: root.size
    }

    IconImage {
        visible: !root.art && !root.symbol
        anchors.centerIn: parent
        implicitSize: root.size
        source: visible ? Quickshell.iconPath(root.name, "text-x-generic") : ""
    }

    Rectangle {
        visible: root.symbol !== ""
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: root.art ? Math.round(root.size * 0.53) : root.size - 1
        height: width
        radius: ["question_mark", "person", "schedule"].includes(root.symbol) ? width / 2 : 3
        border.color: "#284d89"
        gradient: Gradient {
            GradientStop { position: 0; color: "#85cbff" }
            GradientStop { position: 1; color: "#1050b8" }
        }

        Text {
            anchors.centerIn: parent
            color: "white"
            text: root.symbol
            font.family: "Material Symbols Rounded"
            font.pixelSize: Math.round(parent.width * 0.78)
        }
    }
}
