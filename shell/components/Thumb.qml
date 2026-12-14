import QtQuick
import qs.theme
import qs.services

Item {
    id: root

    property int window: -1
    readonly property bool ready: picture.status === Image.Ready

    Rectangle {
        anchors.fill: parent
        clip: true
        color: Theme.c.surfaceContainerLowest
        visible: root.ready

        Image {
            id: picture

            anchors.fill: parent
            asynchronous: true
            cache: false
            fillMode: Image.PreserveAspectCrop
            verticalAlignment: Image.AlignTop
            horizontalAlignment: Image.AlignLeft
            source: Thumbs.url(root.window)
        }
    }
}
