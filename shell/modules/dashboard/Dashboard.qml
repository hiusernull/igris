import QtQuick
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "dashboard"

    content: FocusScope {
        focus: true

        Panel {
            anchors.horizontalCenter: Settings.barBottom ? undefined : parent.horizontalCenter
            anchors.left: Settings.barBottom ? parent.left : undefined
            anchors.bottom: Settings.barBottom ? parent.bottom : undefined
            width: 760
            height: layout.implicitHeight + Theme.size.pad * 2
            Component.onCompleted: {
                Stats.users++;
                Stats.watchers++;
                Notifs.unread = 0;
            }
            Component.onDestruction: {
                Stats.users--;
                Stats.watchers--;
            }

            Column {
                id: layout

                anchors.fill: parent
                anchors.margins: Theme.size.pad
                spacing: Theme.size.gap

                Controls {
                    width: parent.width
                }

                Row {
                    width: parent.width
                    height: 220
                    spacing: Theme.size.gap

                    Calendar {
                        width: 240
                        height: parent.height
                    }

                    Player {
                        width: parent.width - 240 - 200 - Theme.size.gap * 2
                        height: parent.height
                    }

                    Resources {
                        width: 200
                        height: parent.height
                    }
                }

                History {
                    width: parent.width
                    height: 260
                }
            }
        }
    }
}
