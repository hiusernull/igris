import QtQuick
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Island {
    id: root

    color: Theme.c.surfaceContainer
    clip: true

    Image {
        anchors.fill: parent
        source: Media.art
        sourceSize: Qt.size(256, 256)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.18
        visible: status === Image.Ready
    }

    Column {
        anchors.fill: parent
        anchors.margins: Theme.size.pad
        spacing: 10

        ClippingRectangle {
            width: 96
            height: 96
            radius: Theme.size.radius
            color: Theme.c.surfaceContainerHighest
            anchors.horizontalCenter: parent.horizontalCenter

            Image {
                anchors.fill: parent
                source: Media.art
                sourceSize: Qt.size(192, 192)
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }

            Icon {
                anchors.centerIn: parent
                visible: Media.art === ""
                text: "music_note"
                size: 36
                color: Theme.c.onSurfaceVariant
            }
        }

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Media.title
            font.weight: Font.DemiBold
        }

        Label {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: Media.artist
            color: Theme.c.onSurfaceVariant
            font.pixelSize: Theme.font.small
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 6
            enabled: Media.player !== null
            opacity: enabled ? 1 : 0.4

            Button {
                icon: "skip_previous"
                onClicked: Media.player.previous()
            }

            Button {
                icon: Media.live ? "pause" : "play_arrow"
                iconSize: 22
                active: true
                onClicked: Media.player.togglePlaying()
            }

            Button {
                icon: "skip_next"
                onClicked: Media.player.next()
            }
        }
    }
}
