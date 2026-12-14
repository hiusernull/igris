import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.theme
import qs.components
import qs.services

Rectangle {
    id: root

    color: Theme.fluent ? Theme.alpha(Theme.c.onSurface, 0.03) : Theme.c.surfaceContainer
    radius: Theme.size.overlay
    Component.onCompleted: Stats.users++
    Component.onDestruction: Stats.users--

    Rectangle {
        width: 1
        height: parent.height
        color: Theme.stroke
    }

    Row {
        id: actions

        anchors.horizontalCenter: parent.horizontalCenter
        y: 10
        spacing: 14

        Repeater {
            model: [["notifications", "center"], ["wallpaper", "walls"], ["keyboard", "keys"]]

            Button {
                required property var modelData

                icon: modelData[0]
                onClicked: Panels.toggle(modelData[1])
            }
        }
    }

    Column {
        anchors.top: actions.bottom
        anchors.topMargin: 22
        x: 16
        width: parent.width - 32
        spacing: Theme.fluent ? 3 : 6

        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter
            width: 96
            height: 96
            radius: 48
            color: "transparent"
            border.width: 2
            border.color: Theme.alpha(Theme.c.primary, 0.6)

            Rectangle {
                anchors.centerIn: parent
                width: 80
                height: 80
                radius: 40
                color: Theme.c.primaryContainer

                Icon {
                    anchors.centerIn: parent
                    name: "person"
                    size: 44
                    fill: 1
                    color: Theme.c.onPrimaryContainer
                }
            }
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Quickshell.env("USER") ?? ""
            font.pixelSize: Theme.font.title
            font.weight: Font.DemiBold
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Local account"
            font.pixelSize: Theme.font.small
            color: Theme.c.onSurfaceVariant
        }

        Item {
            width: 1
            height: 12
        }

        Label {
            text: "Connected"
            font.pixelSize: Theme.font.small + 1
            color: Theme.c.onSurfaceVariant
        }

        Repeater {
            model: [
                {
                    icon: Net.icon,
                    title: Net.wired ? "Ethernet" : "Wi-Fi",
                    detail: Net.label,
                    panel: "wifi"
                },
                {
                    icon: "bluetooth",
                    title: "Bluetooth",
                    detail: !(Bluetooth.defaultAdapter?.enabled ?? false) ? "Off" : Bluetooth.devices.values.filter(d => d.connected).length + " connected",
                    panel: "bluetooth"
                },
                {
                    icon: Audio.icon,
                    title: "Sound",
                    detail: Audio.muted ? "Muted" : Math.round(Audio.volume * 100) + "%",
                    panel: "audio"
                },
                {
                    icon: Power.present ? Power.icon : "bolt",
                    title: Power.present ? "Battery" : "Power mode",
                    detail: Power.present ? Math.round(Power.level * 100) + "%" + (Power.charging ? " · charging" : "") : Power.profile,
                    panel: "battery"
                }
            ]

            Entry {
                required property var modelData

                width: parent.width
                implicitHeight: 48
                icon: modelData.icon
                title: modelData.title
                detail: modelData.detail
                onClicked: Panels.toggle(modelData.panel)
            }
        }

        Item {
            width: 1
            height: 10
        }

        Label {
            text: "Usage"
            font.pixelSize: Theme.font.small + 1
            color: Theme.c.onSurfaceVariant
        }

        Repeater {
            model: [["CPU", Stats.cpu], ["Memory", Stats.memory]]

            Column {
                required property var modelData

                width: parent.width
                spacing: 4
                topPadding: 4

                Item {
                    width: parent.width
                    height: 16

                    Label {
                        text: modelData[0]
                        font.pixelSize: Theme.font.small
                    }

                    Label {
                        anchors.right: parent.right
                        text: Math.round(modelData[1] * 100) + "%"
                        font.pixelSize: Theme.font.small
                        color: Theme.c.onSurfaceVariant
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 4
                    radius: 2
                    color: Theme.alpha(Theme.c.onSurface, 0.12)

                    Rectangle {
                        width: parent.width * Math.min(1, modelData[1])
                        height: parent.height
                        radius: 2
                        color: Theme.c.primary
                    }
                }
            }
        }
    }
}
