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

    property bool curtain: Theme.fluent && !Settings.lockOnly
    readonly property bool raised: !Theme.fluent || !curtain

    color: Theme.c.background

    Timer {
        running: Theme.fluent && !Settings.lockOnly && !root.curtain && root.lock.input === "" && !root.lock.busy
        interval: 30000
        onTriggered: root.curtain = true
    }

    MouseArea {
        anchors.fill: parent
        z: 1
        enabled: root.curtain
        onClicked: root.curtain = false
        onWheel: root.curtain = false
    }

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
        source: Settings.lockWallpaper && (Theme.fluent || Theme.mac) ? "file://" + Settings.lockWallpaper : Theme.wallpaper ? "file://" + Theme.wallpaper : ""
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

    Image {
        anchors.fill: parent
        visible: Theme.fluent
        opacity: root.curtain ? 1 : 0
        source: root.curtain || opacity > 0 ? wall.source : ""
        sourceSize: Qt.size(root.width, root.height)
        fillMode: Image.PreserveAspectCrop
        asynchronous: true

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.anim.slow
            }
        }

        Rectangle {
            anchors.fill: parent
            gradient: Gradient {
                GradientStop {
                    position: 0
                    color: Qt.rgba(0, 0, 0, 0.35)
                }

                GradientStop {
                    position: 0.45
                    color: Qt.rgba(0, 0, 0, 0)
                }
            }
        }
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
        visible: !Theme.fluent
        Component.onCompleted: {
            if (Theme.mac && Settings.lockWeather && Settings.weather)
                Weather.refresh();
        }
        anchors.centerIn: parent
        anchors.verticalCenterOffset: -60
        spacing: 4

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.date, Settings.clock24 ? "HH:mm" : Theme.mac ? "h:mm AP" : "h:mm")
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

        Row {
            visible: Theme.mac
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 16

            Label {
                visible: Settings.weather && Settings.lockWeather && Weather.ready
                width: Math.min(implicitWidth, root.width * 0.48)
                textFormat: Text.PlainText
                text: Weather.temperature + "°C  " + Weather.condition
            }

            Label {
                visible: Settings.lockStatus && Notifs.history.length > 0
                text: Notifs.history.length + (Notifs.history.length === 1 ? " notification" : " notifications")
            }
        }
    }

    Column {
        visible: Theme.fluent
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.curtain ? root.height * 0.1 : -height - 40
        opacity: root.curtain ? 1 : 0
        spacing: 0

        Behavior on y {
            NumberAnimation {
                duration: Theme.anim.slow
                easing.type: Easing.OutCubic
            }
        }

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.anim.normal
            }
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.date, Settings.clock24 ? "HH:mm" : "h:mm")
            font.pixelSize: 124
            font.weight: Font.DemiBold
            color: "#ffffff"
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(clock.date, "dddd, MMMM d")
            font.pixelSize: 24
            font.weight: Font.Medium
            color: "#ffffff"
        }

        Item {
            width: 1
            height: 24
        }

        Rectangle {
            visible: Settings.lockWeather && Settings.weather && Weather.ready
            anchors.horizontalCenter: parent.horizontalCenter
            width: sky.implicitWidth + 32
            height: 44
            radius: Theme.size.control * 2
            color: Qt.rgba(0, 0, 0, 0.28)

            Row {
                id: sky

                anchors.centerIn: parent
                spacing: 10

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: Weather.icon
                    size: 22
                    fill: 1
                    color: "#ffffff"
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Weather.temperature + "°C"
                    font.pixelSize: Theme.font.title
                    font.weight: Font.DemiBold
                    color: "#ffffff"
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Weather.condition
                    color: "#ffffff"
                }
            }
        }
    }

    Column {
        visible: Theme.fluent
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.verticalCenter
        anchors.bottomMargin: 10
        opacity: root.raised ? 1 : 0
        spacing: 14

        Behavior on opacity {
            NumberAnimation {
                duration: Theme.anim.normal
            }
        }

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 176
            height: 176
            radius: 88
            color: Theme.alpha(Theme.c.surfaceContainerHighest, 0.9)

            Icon {
                anchors.centerIn: parent
                name: "person"
                size: 96
                fill: 1
                color: Theme.c.onSurfaceVariant
            }
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Quickshell.env("USER") ?? ""
            font.pixelSize: 28
            font.weight: Font.DemiBold
        }
    }

    Rectangle {
        id: field

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.verticalCenter
        anchors.topMargin: Theme.fluent ? 14 : 60
        width: Theme.fluent ? 296 : 320
        height: Theme.fluent ? 36 : 52
        radius: Theme.fluent ? Theme.size.control : Theme.size.round
        opacity: root.raised ? 1 : 0
        color: Theme.alpha(Theme.c.surfaceContainerHigh, 0.9)
        border.width: Theme.fluent ? 1 : 2
        border.color: root.lock.message ? Theme.c.error : Theme.fluent ? Theme.stroke : input.activeFocus ? Theme.c.primary : "transparent"

        Rectangle {
            visible: Theme.fluent
            anchors.bottom: parent.bottom
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width - 2
            height: 2
            color: root.lock.message ? Theme.c.error : Theme.c.primary
        }

        Rectangle {
            visible: Theme.fluent && root.lock.input.length > 0
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.rightMargin: 4
            width: 28
            height: 28
            radius: Theme.size.control
            color: go.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.1) : "transparent"

            Icon {
                anchors.centerIn: parent
                name: "arrow_forward"
                size: 18
            }

            MouseArea {
                id: go

                anchors.fill: parent
                hoverEnabled: true
                onClicked: root.lock.submit()
            }
        }

        Icon {
            id: glyph

            visible: !Theme.fluent || root.lock.busy
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            name: root.lock.busy ? "hourglass_top" : "lock"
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
            text: root.lock.message || (Theme.fluent ? "Password" : "Enter password")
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
            onTextChanged: {
                root.lock.input = text;
                if (text !== "")
                    root.curtain = false;
            }
            Keys.onPressed: root.curtain = false
            onAccepted: root.lock.submit()
            Component.onCompleted: forceActiveFocus()
        }
    }

    Row {
        visible: Theme.fluent && !Settings.lockOnly
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 28
        spacing: 18

        Row {
            visible: Settings.lockStatus && Notifs.history.length > 0
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "notifications"
                size: 22
                color: "#ffffff"
            }

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Notifs.history.length
                font.weight: Font.DemiBold
                color: "#ffffff"
            }
        }

        Repeater {
            model: [Net.icon, Power.present ? Power.icon : ""].filter(i => i !== "")

            Icon {
                required property string modelData

                name: modelData
                size: 22
                color: "#ffffff"
            }
        }
    }

    Row {
        anchors.horizontalCenter: Theme.fluent ? undefined : parent.horizontalCenter
        anchors.left: Theme.fluent ? parent.left : undefined
        anchors.bottom: parent.bottom
        anchors.bottomMargin: Theme.fluent ? 28 : 40
        anchors.leftMargin: 28
        spacing: 10

        Rectangle {
            visible: !Settings.lockOnly && Media.player !== null && Settings.lockMedia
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
            visible: Power.present && !Theme.fluent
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
                    name: Power.icon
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
