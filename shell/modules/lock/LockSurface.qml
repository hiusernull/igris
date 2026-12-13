import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services

WlSessionLockSurface {
    id: root

    required property var lock
    readonly property bool gpu: probe.GraphicsInfo.api !== GraphicsInfo.Software && probe.GraphicsInfo.api !== GraphicsInfo.Unknown

    color: Theme.c.background

    Item {
        id: probe
    }

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Image {
        id: wall

        anchors.fill: parent
        source: Theme.wallpaper ? "file://" + Theme.wallpaper : ""
        sourceSize: Qt.size(Math.max(1, root.width / 10), Math.max(1, root.height / 10))
        fillMode: Image.PreserveAspectCrop
        smooth: true
        asynchronous: true
        visible: false
    }

    Image {
        anchors.fill: parent
        visible: !root.gpu && wall.status === Image.Ready
        source: wall.source
        sourceSize: wall.sourceSize
        fillMode: Image.PreserveAspectCrop
        smooth: true
    }

    Rectangle {
        anchors.fill: parent
        visible: !root.gpu
        color: Theme.alpha(Theme.c.surface, 0.5)
    }

    ShaderEffect {
        anchors.fill: parent
        visible: root.gpu && wall.status === Image.Ready
        property var source: wall
        property color tint: Theme.c.surface
        property real strength: 0.45
        property point texel: Qt.point(1 / Math.max(1, wall.implicitWidth), 1 / Math.max(1, wall.implicitHeight))
        fragmentShader: Qt.resolvedUrl("../../shaders/frost.frag.qsb")
    }

    Column {
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -60
        spacing: 4

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.date, Settings.clock24 ? "HH:mm" : "h:mm")
            font.pixelSize: 96
            font.weight: Font.Light
            color: Theme.c.onSurface
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(clock.date, "dddd, d MMMM")
            font.pixelSize: Theme.font.title + 2
            color: Theme.c.onSurfaceVariant
        }
    }

    Rectangle {
        id: field

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.verticalCenter
        anchors.topMargin: 60
        width: 320
        height: 52
        radius: Theme.size.round
        color: Theme.alpha(Theme.c.surfaceContainerHigh, 0.9)
        border.width: 2
        border.color: root.lock.message ? Theme.c.error : input.activeFocus ? Theme.c.primary : "transparent"

        Icon {
            id: glyph

            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            text: root.lock.busy ? "hourglass_top" : "lock"
            color: Theme.c.onSurfaceVariant
        }

        Row {
            anchors.centerIn: parent
            spacing: 6

            Repeater {
                model: Math.min(root.lock.input.length, 24)

                Rectangle {
                    width: 8
                    height: 8
                    radius: 4
                    color: Theme.c.onSurface
                }
            }
        }

        Label {
            anchors.centerIn: parent
            visible: root.lock.input.length === 0
            text: root.lock.message || "Enter password"
            color: root.lock.message ? Theme.c.error : Theme.c.onSurfaceVariant
        }

        TextInput {
            id: input

            anchors.fill: parent
            opacity: 0
            focus: true
            echoMode: TextInput.Password
            enabled: !root.lock.busy
            text: root.lock.input
            onTextChanged: root.lock.input = text
            onAccepted: root.lock.submit()
            Component.onCompleted: forceActiveFocus()
        }
    }

    Row {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 40
        spacing: 10

        Rectangle {
            visible: Media.player !== null
            height: 44
            width: tune.implicitWidth + 24
            radius: Theme.size.round
            color: Theme.alpha(Theme.c.surfaceContainerHigh, 0.9)

            Row {
                id: tune

                anchors.centerIn: parent
                spacing: 6

                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "skip_previous"
                    onClicked: Media.player?.previous()
                }

                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: Media.live ? "pause" : "play_arrow"
                    active: true
                    onClicked: Media.player?.togglePlaying()
                }

                Button {
                    anchors.verticalCenter: parent.verticalCenter
                    icon: "skip_next"
                    onClicked: Media.player?.next()
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: Math.min(implicitWidth, 260)
                    text: Media.title
                    color: Theme.c.onSurfaceVariant
                }
            }
        }

        Rectangle {
            visible: Power.present
            height: 44
            width: charge.implicitWidth + 28
            radius: Theme.size.round
            color: Theme.alpha(Theme.c.surfaceContainerHigh, 0.9)

            Row {
                id: charge

                anchors.centerIn: parent
                spacing: 6

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Power.icon
                    size: 18
                    color: Power.low ? Theme.c.error : Theme.c.onSurfaceVariant
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round(Power.level * 100) + "%"
                    color: Theme.c.onSurfaceVariant
                }
            }
        }
    }
}
