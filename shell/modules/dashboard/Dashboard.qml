import QtQuick
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "dashboard"
    when: !Theme.fluent && Theme.style !== "macos"

    content: FocusScope {
        focus: true

        Panel {
            anchors.horizontalCenter: Theme.bottom ? undefined : parent.horizontalCenter
            anchors.left: Theme.bottom ? parent.left : undefined
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: Math.min(760, parent.width)
            height: Math.min(parent.height, layout.implicitHeight + Theme.size.pad * 2)
            Component.onCompleted: {
                Stats.users++;
                Stats.watchers++;
                Notifs.unread = 0;
            }
            Component.onDestruction: {
                Stats.users--;
                Stats.watchers--;
            }

            Flickable {
                anchors.fill: parent
                anchors.margins: Theme.size.pad
                contentHeight: layout.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: layout

                    width: parent.width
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
}
