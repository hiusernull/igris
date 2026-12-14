import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "center"

    content: FocusScope {
        id: root
        focus: true
        Component.onCompleted: Notifs.unread = 0
        Keys.onLeftPressed: calendar.select(-1)
        Keys.onRightPressed: calendar.select(1)
        Keys.onUpPressed: calendar.select(-7)
        Keys.onDownPressed: calendar.select(7)
        Keys.onPressed: event => {
            if (event.key === Qt.Key_Home)
                calendar.reset();
            else if (event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown)
                calendar.shift += event.key === Qt.Key_PageUp ? -1 : 1;
            else
                return;
            event.accepted = true;
        }

        Panel {
            id: panel

            readonly property bool compact: width < 608
            readonly property int pad: Theme.gnome ? 20 : 13
            anchors.right: Theme.plasma ? parent.right : undefined
            anchors.horizontalCenter: Theme.gnome ? parent.horizontalCenter : undefined
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: Math.min(parent.width, Theme.gnome ? 738 : 680)
            height: Math.min(parent.height, (compact ? 620 : 430) + (Theme.font.body - 13) * 4)
            color: Theme.c.surfaceContainerLow
            border.color: Theme.gnome ? Theme.stroke : Theme.c.outlineVariant

            Flickable {
                anchors.fill: parent
                anchors.margins: panel.pad
                clip: true
                contentHeight: Math.max(height, panel.compact ? 580 : 372)
                boundsBehavior: Flickable.StopAtBounds

                Item {
                    id: body
                    width: parent.width
                    height: parent.contentHeight

                    Rectangle {
                        visible: !panel.compact
                        x: notices.width + panel.pad
                        width: 1
                        height: parent.height
                        color: Theme.c.outlineVariant
                    }

                    Item {
                        id: notices
                        width: panel.compact ? parent.width : parent.width - dates.width - 2 * panel.pad
                        height: panel.compact ? parent.height - 388 : parent.height
                        y: panel.compact ? 388 : 0

                        History {
                            anchors.fill: parent
                            anchors.bottomMargin: 49
                            color: "transparent"
                            border.width: 0
                        }

                        Column {
                            visible: Notifs.history.length === 0
                            width: parent.width
                            anchors.centerIn: parent
                            spacing: 12
                            Icon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                size: panel.compact ? 36 : 66
                                color: Theme.alpha(Theme.c.onSurface, 0.3)
                                name: Settings.dnd ? "notifications_off" : "notifications"
                            }
                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: "No Notifications"
                                color: Theme.c.onSurfaceVariant
                                font.weight: Font.DemiBold
                            }
                        }

                        Row {
                            anchors.bottom: parent.bottom
                            width: parent.width
                            height: 36
                            spacing: 10
                            Switch {
                                id: quiet
                                anchors.verticalCenter: parent.verticalCenter
                                checked: Settings.dnd
                                onToggled: value => Settings.dnd = value
                            }
                            Label {
                                height: parent.height
                                width: Math.max(0, parent.width - quiet.width - 56)
                                text: "Do Not Disturb"
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: Settings.dnd = !Settings.dnd
                                }
                            }
                            Button {
                                icon: "settings"
                                Accessible.name: "Notification settings"
                                onClicked: Panels.settings("notifications")
                            }
                        }
                    }

                    Column {
                        id: dates
                        anchors.right: parent.right
                        width: panel.compact ? parent.width : Math.min(322, parent.width * 0.48)
                        spacing: 10

                        Item {
                            width: parent.width
                            height: 56

                            Column {
                                x: 10
                                width: parent.width - 54
                                anchors.verticalCenter: parent.verticalCenter
                                Label {
                                    width: parent.width
                                    text: Qt.formatDate(calendar.selected, "dddd")
                                    color: Theme.c.onSurfaceVariant
                                }
                                Label {
                                    width: parent.width
                                    text: Qt.formatDate(calendar.selected, "MMMM d, yyyy")
                                    font.weight: Font.Bold
                                    font.pixelSize: 22
                                }
                            }
                            Button {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                icon: "today"
                                Accessible.name: "Go to today"
                                onClicked: calendar.reset()
                            }
                        }

                        Calendar {
                            id: calendar
                            width: parent.width
                            height: 274
                            border.color: Theme.stroke
                            radius: Theme.gnome ? 17 : 5
                        }

                        Button {
                            width: parent.width
                            icon: "schedule"
                            text: "Date & Time Settings"
                            outlined: true
                            onClicked: Panels.settings("time")
                        }
                    }
                }
            }
        }
    }
}
