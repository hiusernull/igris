import QtQuick
import Quickshell.Bluetooth
import qs.theme
import qs.components
import qs.services

Rectangle {
    id: root

    implicitWidth: row.implicitWidth + 16
    implicitHeight: 32
    radius: Theme.size.round
    color: area.containsMouse || Panels.open === "dashboard" ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

    Row {
        id: row

        anchors.centerIn: parent
        spacing: 10

        Icon {
            visible: Audio.sharing
            text: "screen_share"
            fill: 1
            color: Theme.c.error
        }

        Icon {
            visible: Audio.listening
            text: Audio.micMuted ? "mic_off" : "mic"
            fill: 1
            color: Audio.micMuted ? Theme.c.onSurfaceVariant : Theme.c.error
        }

        Icon {
            text: Net.icon
            color: Net.online ? Theme.c.onSurface : Theme.c.onSurfaceVariant
        }

        Icon {
            visible: Bluetooth.defaultAdapter?.enabled ?? false
            text: Bluetooth.devices.values.some(d => d.connected) ? "bluetooth_connected" : "bluetooth"
        }

        Icon {
            text: Audio.icon
        }

        Row {
            visible: Power.present
            spacing: 2

            Icon {
                text: Power.icon
                rotation: 90
                color: Power.low ? Theme.c.error : Power.charging ? Theme.c.primary : Theme.c.onSurface
            }

            Label {
                text: Math.round(Power.level * 100)
                font.pixelSize: Theme.font.small
                font.family: Theme.font.mono
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    MouseArea {
        id: area

        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        onClicked: mouse => mouse.button === Qt.MiddleButton ? Audio.toggleMute() : Panels.toggle(mouse.button === Qt.RightButton ? "audio" : "dashboard")
        onWheel: wheel => Audio.step(wheel.angleDelta.y > 0 ? 0.05 : -0.05)
    }
}
