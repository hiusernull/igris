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
            width: 380
            spacing: Theme.size.gap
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
                height: Theme.fluent ? 360 : 300

                Calendar {
                    anchors.fill: parent
                    color: "transparent"
                }
            }
        }
    }
}
