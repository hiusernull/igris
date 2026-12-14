import QtQuick
import Quickshell
import Quickshell.Widgets

Item {
    id: root

    required property string name
    required property int size
    property string app: ""
    readonly property string art: ({
        computer: "computer", "user-desktop": "computer", "network-workgroup": "network",
        "network-wired": "network", "network-offline": "network", "user-trash": "trash",
        "preferences-desktop-theme": "appearance", "preferences-system": "control",
        "folder-documents": "folder", "folder-recent": "folder", "folder-music": "folder",
        "folder-pictures": "folder", "folder": "folder", "text-x-generic": "paper",
        "audio-volume-high": "sound", "audio-volume-muted": "mute", "system-search": "find",
        "utilities-terminal": "run", "help-browser": "help", "avatar-default": "people",
        "x-office-calendar": "date", printer: "printer", foot: "terminal", footclient: "terminal",
        "foot-server": "terminal", "pcmanfm-qt": "folder", "system-file-manager": "folder",
        "nm-connection-editor": "network"
    })[app || name] ?? ""
    readonly property string badge: ({
        "folder-pictures": "photo", "folder-music": "music", "folder-recent": "date", "folder-documents": "paper"
    })[name] ?? ""

    width: size
    height: size

    IconImage {
        anchors.centerIn: parent
        implicitSize: root.size
        source: root.art ? Qt.resolvedUrl(root.art + ".svg") : Quickshell.iconPath(root.name, "application-x-executable")
    }

    Image {
        visible: root.badge !== ""
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        width: Math.round(root.size * 0.62)
        height: width
        sourceSize: Qt.size(width * 2, height * 2)
        source: root.badge ? root.badge + ".svg" : ""
    }

    Text {
        visible: root.name === "network-offline"
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        text: "×"
        font.pixelSize: Math.round(root.size * 0.8)
        font.bold: true
        color: "#ed1616"
        style: Text.Outline
        styleColor: "white"
    }
}
