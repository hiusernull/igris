import QtQuick
import QtQuick.Effects
import Quickshell
import Qt.labs.folderlistmodel
import qs.theme

Rectangle {
    id: root

    property int size: 32
    property url fallback: ""
    readonly property string face: Quickshell.env("HOME") + "/.face"

    width: size
    height: size
    radius: size / 2
    color: Theme.fluent ? "#dce0e5" : Theme.c.primaryContainer

    FolderListModel {
        id: probe

        folder: "file://" + Quickshell.env("HOME")
        nameFilters: [".face"]
        showDirs: false
        showHidden: true
        showOnlyReadable: true
    }

    Timer {
        id: refresh

        interval: 200
        onTriggered: {
            picture.source = "";
            picture.source = probe.count > 0 ? "file://" + root.face : "";
        }
    }

    Connections {
        target: probe

        function onCountChanged() {
            refresh.restart();
        }

        function onStatusChanged() {
            refresh.restart();
        }
    }

    Image {
        id: picture

        anchors.fill: parent
        sourceSize.width: root.size * 2
        sourceSize.height: root.size * 2
        fillMode: Image.PreserveAspectCrop
        cache: false
        visible: false
    }

    Rectangle {
        id: round

        anchors.fill: parent
        radius: root.radius
        visible: false
        layer.enabled: true
    }

    MultiEffect {
        anchors.fill: parent
        source: picture
        maskEnabled: true
        maskSource: round
        visible: picture.status === Image.Ready
    }

    Image {
        id: artwork

        anchors.fill: parent
        visible: picture.status !== Image.Ready && status === Image.Ready
        source: root.fallback
    }

    Icon {
        visible: picture.status !== Image.Ready && !artwork.visible
        anchors.centerIn: parent
        name: "person"
        size: root.size * (Theme.fluent ? 0.69 : 0.58)
        fill: Theme.fluent ? 0 : 1
        color: Theme.fluent ? "#505660" : Theme.c.onPrimaryContainer
    }
}
