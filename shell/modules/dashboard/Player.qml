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
            width: progress.visible ? 72 : 96
            height: width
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

        Item {
            id: progress

            readonly property var player: Media.player
            readonly property real length: player?.lengthSupported ? player.length : 0
            property real position: 0

            function time(seconds) {
                const s = Math.max(0, Math.floor(seconds));
                return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
            }

            width: parent.width
            height: 22
            visible: length > 0

            Timer {
                interval: 1000
                repeat: true
                triggeredOnStart: true
                running: progress.visible && Media.live
                onTriggered: progress.position = progress.player?.position ?? 0
            }

            Connections {
                target: progress.player
                function onPositionChanged() {
                    progress.position = progress.player.position;
                }
                function onTrackTitleChanged() {
                    progress.position = 0;
                }
            }

            Rectangle {
                id: track

                anchors.top: parent.top
                width: parent.width
                height: 4
                radius: 2
                color: Theme.c.surfaceContainerHighest

                Rectangle {
                    width: parent.width * Math.min(1, progress.position / Math.max(1, progress.length))
                    height: parent.height
                    radius: 2
                    color: Theme.c.primary
                }
            }

            Label {
                anchors.left: parent.left
                anchors.bottom: parent.bottom
                text: progress.time(progress.position)
                color: Theme.c.onSurfaceVariant
                font.pixelSize: Theme.font.small - 1
                font.family: Theme.font.mono
            }

            Label {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                text: progress.time(progress.length)
                color: Theme.c.onSurfaceVariant
                font.pixelSize: Theme.font.small - 1
                font.family: Theme.font.mono
            }

            MouseArea {
                anchors.fill: track
                anchors.margins: -6
                enabled: progress.player?.canSeek ?? false
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: mouse => {
                    const target = progress.length * Math.max(0, Math.min(1, mouse.x / width));
                    progress.player.position = target;
                    progress.position = target;
                }
            }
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
