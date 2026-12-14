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
            anchors.right: parent.right
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: Theme.fluent ? 360 : 380
            spacing: Theme.fluent ? 12 : Theme.size.gap
            Component.onCompleted: Notifs.unread = 0

            Panel {
                width: parent.width
                height: Math.min(460, Math.max(120, 80 + Notifs.history.length * 96))

                History {
                    anchors.fill: parent
                    color: "transparent"
                }
            }

            Panel {
                width: parent.width
                height: Theme.fluent ? 400 : 300

                Calendar {
                    anchors.fill: parent
                    anchors.bottomMargin: Theme.fluent ? 48 : 0
                    color: "transparent"
                }

                Item {
                    visible: Theme.fluent
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 48

                    Rectangle {
                        width: parent.width
                        height: 1
                        color: Theme.alpha(Theme.c.onSurface, 0.08)
                    }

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
}
