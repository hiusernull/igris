import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Row {
    id: root

    spacing: 2

    Component.onCompleted: {
        Stats.users++;
        Weather.refresh();
    }
    Component.onDestruction: Stats.users--

    Button {
        visible: Settings.weather && Weather.ready
        icon: Weather.icon
        text: Weather.temperature + "°"
        onClicked: Panels.toggle("dashboard")
        anchors.verticalCenter: parent.verticalCenter
    }

    Rectangle {
        implicitWidth: meters.implicitWidth + 20
        implicitHeight: 32
        radius: Theme.size.round
        color: area.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"
        anchors.verticalCenter: parent.verticalCenter

        Row {
            id: meters

            anchors.centerIn: parent
            spacing: 12

            Repeater {
                model: [
                    {
                        icon: "speed"
                    },
                    {
                        icon: "memory_alt"
                    },
                    {
                        icon: "thermostat"
                    }
                ]

                Row {
                    id: meter

                    required property var modelData
                    required property int index
                    readonly property real value: index === 0 ? Stats.cpu : index === 1 ? Stats.memory : Stats.temperature / 100
                    readonly property string reading: index === 2 ? Math.round(Stats.temperature) + "°" : Math.round(value * 100) + "%"

                    spacing: 4
                    visible: index !== 2 || Stats.temperature > 0

                    Icon {
                        text: meter.modelData.icon
                        size: 16
                        color: meter.value > 0.85 ? Theme.c.error : Theme.c.primary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Label {
                        text: meter.reading
                        width: 30
                        font.pixelSize: Theme.font.small
                        font.family: Theme.font.mono
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }
            }
        }

        MouseArea {
            id: area

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: Quickshell.execDetached(["sh", "-c", "footclient btop || foot btop"])
        }
    }
}
