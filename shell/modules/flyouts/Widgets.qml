import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services
import qs.modules.dashboard

Overlay {
    name: "weather"
    when: Theme.fluent

    content: FocusScope {
        focus: true

        Panel {
            id: board

            readonly property color card: Theme.alpha(Theme.c.onSurface, 0.05)
            readonly property real half: (width - 48 - 12) / 2

            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Math.min(660, parent.width)
            Component.onCompleted: {
                Stats.users++;
                Stats.watchers++;
                Recent.refresh();
            }
            Component.onDestruction: {
                Stats.users--;
                Stats.watchers--;
            }

            SystemClock {
                id: clock

                precision: SystemClock.Minutes
            }

            component Card: Rectangle {
                default property alias body: inner.data
                property string title: ""
                property string glyph: ""

                width: board.half
                radius: Theme.size.overlay
                color: board.card
                border.width: 1
                border.color: Theme.stroke
                clip: true

                Row {
                    x: 14
                    y: 12
                    spacing: 6
                    visible: parent.title !== ""

                    Icon {
                        name: parent.parent.glyph
                        size: 16
                        color: Theme.c.primary
                    }

                    Label {
                        text: parent.parent.title
                        font.pixelSize: Theme.font.small + 1
                        font.weight: Font.DemiBold
                    }
                }

                Item {
                    id: inner

                    anchors.fill: parent
                    anchors.topMargin: parent.title !== "" ? 36 : 0
                }
            }

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 20
                text: Qt.formatDateTime(clock.date, Settings.clock24 ? "HH:mm" : "h:mm AP")
                font.pixelSize: 26
                font.weight: Font.DemiBold
            }

            Flickable {
                anchors.fill: parent
                anchors.topMargin: 72
                anchors.leftMargin: 24
                anchors.rightMargin: 24
                contentHeight: Math.max(left.implicitHeight, right.implicitHeight) + 24
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: left

                    spacing: 12

                    Card {
                        title: "Weather"
                        glyph: "partly_cloudy_day"
                        height: Settings.weather && Weather.ready ? 236 : 88

                        Label {
                            visible: !Settings.weather || !Weather.ready
                            x: 14
                            text: Settings.weather ? "Weather unavailable" : "Weather is turned off"
                            color: Theme.c.onSurfaceVariant
                        }

                        Column {
                            visible: Settings.weather && Weather.ready
                            x: 14
                            width: parent.width - 28
                            spacing: 10

                            Label {
                                text: Weather.place
                                font.pixelSize: Theme.font.small
                                color: Theme.c.onSurfaceVariant
                            }

                            Row {
                                spacing: 12

                                Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: Weather.icon
                                    size: 48
                                    fill: 1
                                    color: Theme.c.tertiary
                                }

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: Weather.temperature + "°"
                                    font.pixelSize: 36
                                    font.weight: Font.DemiBold
                                }

                                Column {
                                    anchors.verticalCenter: parent.verticalCenter

                                    Label {
                                        text: Weather.condition
                                    }

                                    Label {
                                        text: "Feels " + Weather.feels + "° · " + Weather.humidity + "%"
                                        font.pixelSize: Theme.font.small
                                        color: Theme.c.onSurfaceVariant
                                    }
                                }
                            }

                            Row {
                                width: parent.width

                                Repeater {
                                    model: Weather.hours.slice(0, 5)

                                    Column {
                                        required property var modelData

                                        width: parent.width / 5
                                        spacing: 2

                                        Label {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: Qt.formatTime(new Date(modelData.at), "HH:mm")
                                            font.pixelSize: Theme.font.small - 1
                                            color: Theme.c.onSurfaceVariant
                                        }

                                        Icon {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            name: Weather.iconFor(modelData.code, new Date(modelData.at).getHours() < 6 || new Date(modelData.at).getHours() >= 20)
                                            size: 20
                                            fill: 1
                                            color: Theme.c.tertiary
                                        }

                                        Label {
                                            anchors.horizontalCenter: parent.horizontalCenter
                                            text: modelData.temp + "°"
                                            font.pixelSize: Theme.font.small
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Card {
                        title: "System"
                        glyph: "monitor_heart"
                        height: 210

                        Resources {
                            anchors.fill: parent
                            color: "transparent"
                            border.width: 0
                        }
                    }

                    Card {
                        title: "Recent files"
                        glyph: "history"
                        height: 44 + Math.max(1, Math.min(5, Recent.files.length)) * 40

                        Column {
                            x: 6
                            width: parent.width - 12

                            Label {
                                visible: Recent.files.length === 0
                                x: 8
                                text: "Nothing yet"
                                color: Theme.c.onSurfaceVariant
                            }

                            Repeater {
                                model: Recent.files.slice(0, 5)

                                Entry {
                                    required property var modelData

                                    width: parent.width
                                    implicitHeight: 40
                                    icon: /\.(png|jpe?g|webp|gif)$/i.test(modelData.name) ? "image" : /\.(mp4|mkv|webm)$/i.test(modelData.name) ? "movie" : "description"
                                    title: modelData.name
                                    detail: Recent.ago(modelData.at)
                                    onClicked: {
                                        Qt.openUrlExternally("file://" + modelData.path);
                                        Panels.close();
                                    }
                                }
                            }
                        }
                    }
                }

                Column {
                    id: right

                    x: board.half + 12
                    spacing: 12

                    Card {
                        title: "Calendar"
                        glyph: "calendar_month"
                        height: 392

                        Calendar {
                            anchors.fill: parent
                            color: "transparent"
                            border.width: 0
                        }
                    }

                    Card {
                        visible: Media.player !== null
                        title: "Now playing"
                        glyph: "music_note"
                        height: 250

                        Player {
                            anchors.fill: parent
                            color: "transparent"
                            border.width: 0
                        }
                    }

                    Card {
                        visible: Settings.weather && Weather.ready && Weather.days.length > 0
                        title: "This week"
                        glyph: "date_range"
                        height: 44 + Weather.days.length * 32

                        Column {
                            x: 14
                            width: parent.width - 28

                            Repeater {
                                model: Weather.days

                                Item {
                                    required property var modelData
                                    required property int index

                                    width: parent.width
                                    height: 32

                                    Label {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: index === 0 ? "Today" : Qt.formatDate(new Date(modelData.date + "T12:00:00"), "dddd")
                                    }

                                    Icon {
                                        x: parent.width * 0.5
                                        anchors.verticalCenter: parent.verticalCenter
                                        name: Weather.iconFor(modelData.code, false)
                                        size: 20
                                        fill: 1
                                        color: Theme.c.tertiary
                                    }

                                    Label {
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: modelData.high + "° / " + modelData.low + "°"
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
