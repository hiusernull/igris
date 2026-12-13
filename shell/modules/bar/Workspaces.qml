import QtQuick
import Quickshell
import Quickshell.I3
import qs.theme

Row {
    id: root

    required property ShellScreen screen
    readonly property var items: I3.workspaces.values.filter(w => w.monitor?.name === screen?.name).sort((a, b) => a.number - b.number)

    spacing: 4

    Repeater {
        model: root.items

        Rectangle {
            id: pill

            required property var modelData
            readonly property bool current: modelData.focused || modelData.active && modelData.monitor?.focused === false

            anchors.verticalCenter: parent.verticalCenter
            height: 22
            width: modelData.focused ? 40 : 22
            radius: Theme.size.round
            color: modelData.focused ? Theme.c.primary : modelData.urgent ? Theme.c.error : area.containsMouse ? Theme.c.surfaceContainerHighest : Theme.c.surfaceContainerHigh

            Behavior on width {
                NumberAnimation {
                    duration: Theme.anim.normal
                    easing.type: Easing.OutCubic
                }
            }

            Behavior on color {
                ColorAnimation {
                    duration: Theme.anim.fast
                }
            }

            Text {
                anchors.centerIn: parent
                text: pill.modelData.number > 0 ? pill.modelData.number : pill.modelData.name
                color: pill.modelData.focused ? Theme.c.onPrimary : pill.modelData.urgent ? Theme.c.onError : Theme.c.onSurfaceVariant
                font.family: Theme.font.mono
                font.pixelSize: Theme.font.small
                font.bold: pill.current
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: area

                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: pill.modelData.activate()
            }
        }
    }

    WheelHandler {
        acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
        onWheel: event => I3.dispatch(event.angleDelta.y > 0 ? "workspace prev_on_output" : "workspace next_on_output")
    }
}
