import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import qs.theme

Rectangle {
    id: root

    property int size: 32
    readonly property string face: Quickshell.env("HOME") + "/.face"
    property bool found: false

    width: size
    height: size
    radius: size / 2
    color: Theme.c.primaryContainer

    FileView {
        path: root.face
        watchChanges: true
        onLoaded: root.found = true
        onLoadFailed: root.found = false
        onFileChanged: {
            root.found = false;
            reload();
        }
    }

    Image {
        id: picture

        anchors.fill: parent
        source: root.found ? "file://" + root.face : ""
        sourceSize.width: root.size * 2
        sourceSize.height: root.size * 2
        fillMode: Image.PreserveAspectCrop
        cache: false
        visible: false
    }

    Rectangle {
        id: round

        anchors.fill: parent
        radius: width / 2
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

    Icon {
        visible: picture.status !== Image.Ready
        anchors.centerIn: parent
        name: "person"
        size: root.size * 0.58
        fill: 1
        color: Theme.c.onPrimaryContainer
    }
}
