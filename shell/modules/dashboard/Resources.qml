import QtQuick
import qs.theme
import qs.components
import qs.services

Island {
    id: root

    function bytes(value) {
        return (value / 1073741824).toFixed(1) + " GB";
    }

    color: Theme.c.surfaceContainer

    Column {
        anchors.fill: parent
        anchors.margins: Theme.size.pad
        spacing: 14

        Repeater {
            model: [
                {
                    icon: "memory",
                    name: "CPU"
                },
                {
                    icon: "memory_alt",
                    name: "Memory"
                },
                {
                    icon: "thermostat",
                    name: "Temp"
                }
            ]

            Column {
                id: meter

                required property var modelData
                required property int index
                readonly property real value: index === 0 ? Stats.cpu : index === 1 ? Stats.memory : Math.min(1, Stats.temperature / 100)
                readonly property string reading: index === 0 ? Math.round(Stats.cpu * 100) + "%" : index === 1 ? root.bytes(Stats.memoryUsed) : Math.round(Stats.temperature) + "°C"

                width: parent.width
                spacing: 6

                Item {
                    width: parent.width
                    height: 18

                    Row {
                        spacing: 6

                        Icon {
                            name: modelData.icon
                            size: 16
                            color: Theme.c.primary
                        }

                        Label {
                            text: modelData.name
                            font.pixelSize: Theme.font.small
                        }
                    }

                    Label {
                        anchors.right: parent.right
                        text: meter.reading
                        font.pixelSize: Theme.font.small
                        font.family: Theme.font.mono
                        color: Theme.c.onSurfaceVariant
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 6
                    radius: 3
                    color: Theme.c.surfaceContainerHighest

                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, meter.value))
                        height: parent.height
                        radius: 3
                        color: meter.value > 0.85 ? Theme.c.error : Theme.c.primary

                        Behavior on width {
                            NumberAnimation {
                                duration: Theme.anim.slow
                            }
                        }
                    }
                }
            }
        }
    }

    Row {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: Theme.size.pad
        spacing: 10
        visible: Settings.weather && Weather.ready
        Component.onCompleted: Weather.refresh()

        Icon {
            anchors.verticalCenter: parent.verticalCenter
            name: Weather.icon
            size: 28
            fill: 1
            color: Theme.c.tertiary
        }

        Column {
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 38

            Label {
                width: parent.width
                text: Weather.temperature + "°  " + Weather.condition
                font.weight: Font.DemiBold
            }

            Label {
                width: parent.width
                text: Weather.place + " · feels " + Weather.feels + "°"
                color: Theme.c.onSurfaceVariant
                font.pixelSize: Theme.font.small
            }
        }
    }
}
