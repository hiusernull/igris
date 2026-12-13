import QtQuick
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "weather"
    when: !Theme.fluent

    content: FocusScope {
        focus: true

        Panel {
            x: Math.max(0, Math.min(parent.width - width, Panels.at - Theme.size.gap))
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: 380
            height: column.implicitHeight + Theme.size.pad * 2

            Column {
                id: column

                anchors.fill: parent
                anchors.margins: Theme.size.pad
                spacing: 12

                Label {
                    text: Weather.place || "Weather"
                    font.weight: Font.DemiBold
                    color: Theme.c.onSurfaceVariant
                }

                Row {
                    spacing: 14

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Weather.icon
                        size: 56
                        fill: 1
                        color: Theme.c.tertiary
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter

                        Label {
                            text: Weather.temperature + "°C"
                            font.pixelSize: 38
                            font.weight: Font.DemiBold
                        }

                        Label {
                            text: Weather.condition + " · feels " + Weather.feels + "°"
                            color: Theme.c.onSurfaceVariant
                        }

                        Label {
                            text: "Humidity " + Weather.humidity + "% · wind " + Weather.wind + " km/h"
                            font.pixelSize: Theme.font.small
                            color: Theme.c.onSurfaceVariant
                        }
                    }
                }

                Row {
                    width: parent.width

                    Repeater {
                        model: Weather.hours

                        Column {
                            required property var modelData

                            width: column.width / Math.max(1, Weather.hours.length)
                            spacing: 4

                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Qt.formatTime(new Date(modelData.at), "HH:mm")
                                font.pixelSize: Theme.font.small
                                color: Theme.c.onSurfaceVariant
                            }

                            Icon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: Weather.iconFor(modelData.code, new Date(modelData.at).getHours() < 6 || new Date(modelData.at).getHours() >= 20)
                                size: 22
                                fill: 1
                                color: Theme.c.tertiary
                            }

                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: modelData.temp + "°"
                            }
                        }
                    }
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.c.outlineVariant
                }

                Repeater {
                    model: Weather.days

                    Item {
                        required property var modelData
                        required property int index

                        width: column.width
                        height: 30

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 110
                            text: index === 0 ? "Today" : Qt.formatDate(new Date(modelData.date + "T12:00:00"), "dddd")
                        }

                        Icon {
                            x: 120
                            anchors.verticalCenter: parent.verticalCenter
                            text: Weather.iconFor(modelData.code, false)
                            size: 22
                            fill: 1
                            color: Theme.c.tertiary
                        }

                        Label {
                            x: 160
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.rain > 0 ? "💧 " + modelData.rain + "%" : ""
                            font.pixelSize: Theme.font.small
                            color: Theme.c.onSurfaceVariant
                        }

                        Label {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: modelData.high + "° / " + modelData.low + "°"
                            font.family: Theme.font.mono
                        }
                    }
                }
            }
        }
    }
}
