import QtQuick
import qs.theme
import qs.components
import qs.services
import qs.modules.dashboard

Overlay {
    name: "center"

    content: FocusScope {
        focus: true

        Column {
            id: widgets

            readonly property bool forecast: Theme.mac && Settings.weather && Weather.ready && parent.height >= 565
            readonly property int calendarHeight: Theme.mac ? 274 : Theme.fluent ? 360 : 300
            readonly property int available: parent.height - calendarHeight - (forecast ? 80 : 0) - 100
            anchors.right: parent.right
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: Theme.style === "macos" ? Math.min(364, parent.width) : 380
            spacing: Theme.size.gap
            Component.onCompleted: {
                Notifs.unread = 0;
                if (Theme.mac && Settings.weather)
                    Weather.refresh();
            }

            Panel {
                width: parent.width
                height: Math.min(Theme.style === "macos" ? Math.max(88, Math.min(460, widgets.available)) : 460, Math.max(120, 80 + Notifs.history.length * 96))

                History {
                    anchors.fill: parent
                    color: "transparent"
                }
            }

            Panel {
                width: parent.width
                height: widgets.calendarHeight

                Calendar {
                    anchors.fill: parent
                    color: "transparent"
                }
            }

            Panel {
                visible: widgets.forecast
                width: parent.width
                height: 72
                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    x: 16
                    size: 34
                    name: Weather.icon
                    color: Theme.macAccent
                }
                Column {
                    x: 64
                    width: parent.width - 170
                    anchors.verticalCenter: parent.verticalCenter
                    Label { width: parent.width; text: Weather.place; font.weight: Font.DemiBold }
                    Label { width: parent.width; text: Weather.condition; color: Theme.c.onSurfaceVariant }
                }
                Label {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    font.pixelSize: 26
                    text: Weather.temperature + "°C"
                }
                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        Panels.at = widgets.x;
                        Panels.toggle("weather");
                    }
                }
            }

            Panel {
                visible: Theme.fluent
                width: parent.width
                height: 64

                Row {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Button {
                        visible: !Focus.running
                        icon: "remove"
                        onClicked: Focus.minutes = Math.max(5, Focus.minutes - 5)
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        width: 70
                        horizontalAlignment: Text.AlignHCenter
                        text: Focus.running ? Focus.shown : Focus.minutes + " mins"
                        font.weight: Font.DemiBold
                        font.pixelSize: Theme.font.body + 1
                    }

                    Button {
                        visible: !Focus.running
                        icon: "add"
                        onClicked: Focus.minutes = Math.min(240, Focus.minutes + 5)
                    }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 6

                    Button {
                        visible: Focus.running
                        icon: Focus.paused ? "play_arrow" : "pause"
                        onClicked: Focus.paused = !Focus.paused
                    }

                    Button {
                        icon: Focus.running ? "stop" : "play_arrow"
                        text: Focus.running ? "End" : "Focus"
                        active: !Focus.running
                        onClicked: Focus.running ? Focus.stop(false) : Focus.start()
                    }
                }
            }
        }
    }
}
