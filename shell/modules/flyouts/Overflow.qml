import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "tray"

    content: FocusScope {
        id: scope

        focus: true

        Panel {
            x: Panels.at > 0 ? Math.max(0, Math.min(parent.width - width, Panels.at - width / 2)) : parent.width - width - 160
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: Math.max(grid.width, empty.visible ? empty.implicitWidth + 16 : 0) + 16
            height: Math.max(grid.height, empty.visible ? 32 : 0) + 16

            Label {
                id: empty
                anchors.centerIn: parent
                visible: SystemTray.items.values.length === 0
                text: "No hidden icons"
                color: Theme.c.onSurfaceVariant
            }

            Grid {
                id: grid

                x: 8
                y: 8
                columns: Math.min(5, Math.max(1, SystemTray.items.values.length))
                spacing: 4

                Repeater {
                    model: SystemTray.items

                    TrayTile {
                        host: scope.QsWindow.window
                        large: true
                    }
                }
            }
        }
    }
}
