import QtQuick
import Quickshell.Services.UPower
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "battery"

    content: FocusScope {
        focus: true

        Panel {
            anchors.right: parent.right
            anchors.bottom: Settings.barBottom ? parent.bottom : undefined
            width: 360
            height: column.implicitHeight + Theme.size.pad * 2

            Column {
                id: column

                anchors.fill: parent
                anchors.margins: Theme.size.pad + 4
                spacing: 16

                Row {
                    spacing: 14

                    Icon {
                        text: Power.present ? Power.icon : "power"
                        size: 44
                        fill: 1
                        rotation: Power.present ? 90 : 0
                        color: Power.low ? Theme.c.error : Theme.c.primary
                        anchors.verticalCenter: parent.verticalCenter
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter

                        Label {
                            text: Power.present ? Math.round(Power.level * 100) + "%" : "On AC power"
                            font.pixelSize: Theme.font.display - 14
                            font.weight: Font.DemiBold
                        }

                        Label {
                            text: {
                                if (!Power.present)
                                    return "No battery";
                                if (Power.device?.state === UPowerDeviceState.FullyCharged)
                                    return "Fully charged";
                                const secs = Power.charging ? Power.device?.timeToFull ?? 0 : Power.device?.timeToEmpty ?? 0;
                                const time = secs > 0 ? Math.floor(secs / 3600) + " h " + Math.round(secs % 3600 / 60) + " min" : "";
                                return Power.charging ? (time ? time + " until full" : "Charging") : (time ? time + " left" : "On battery");
                            }
                            color: Theme.c.onSurfaceVariant
                        }
                    }
                }

                Column {
                    width: parent.width
                    spacing: 8

                    Label {
                        text: "Power mode"
                        font.weight: Font.Medium
                    }

                    Row {
                        width: parent.width
                        spacing: 4

                        Repeater {
                            model: [
                                {
                                    name: "Saver",
                                    icon: "energy_savings_leaf",
                                    value: PowerProfile.PowerSaver
                                },
                                {
                                    name: "Balanced",
                                    icon: "balance",
                                    value: PowerProfile.Balanced
                                },
                                {
                                    name: "Performance",
                                    icon: "bolt",
                                    value: PowerProfile.Performance
                                }
                            ].filter(p => p.value !== PowerProfile.Performance || PowerProfiles.hasPerformanceProfile)

                            Rectangle {
                                id: mode

                                required property var modelData
                                readonly property bool chosen: PowerProfiles.profile === modelData.value

                                width: (parent.width - 8) / (PowerProfiles.hasPerformanceProfile ? 3 : 2)
                                height: 64
                                radius: Theme.size.radius - 4
                                color: chosen ? Theme.c.primary : modeArea.containsMouse ? Theme.c.surfaceContainerHighest : Theme.c.surfaceContainerHigh

                                Column {
                                    anchors.centerIn: parent
                                    spacing: 4

                                    Icon {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: mode.modelData.icon
                                        fill: mode.chosen ? 1 : 0
                                        color: mode.chosen ? Theme.c.onPrimary : Theme.c.onSurface
                                    }

                                    Label {
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        text: mode.modelData.name
                                        font.pixelSize: Theme.font.small
                                        color: mode.chosen ? Theme.c.onPrimary : Theme.c.onSurface
                                    }
                                }

                                MouseArea {
                                    id: modeArea

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: PowerProfiles.profile = mode.modelData.value
                                }
                            }
                        }
                    }
                }

                Column {
                    visible: Brightness.available
                    width: parent.width
                    spacing: 8

                    Label {
                        text: "Brightness"
                        font.weight: Font.Medium
                    }

                    Slider {
                        width: parent.width
                        icon: "light_mode"
                        value: Brightness.value
                        onMoved: v => Brightness.set(v)
                    }
                }

                Button {
                    anchors.right: parent.right
                    icon: "settings"
                    text: "Power settings"
                    onClicked: Panels.toggle("preferences")
                }
            }
        }
    }
}
