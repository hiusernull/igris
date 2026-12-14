import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import qs.theme
import qs.components
import qs.services

Row {
    id: root

    required property var window
    readonly property bool hidden: Theme.fluent

    spacing: 2
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: root.hidden ? [] : SystemTray.items

        TrayTile {
            host: root.window
        }
    }

    Rectangle {
        id: chevron

        visible: root.hidden
        width: 28
        height: 32
        radius: Theme.size.control
        color: Panels.open === "tray" || hit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

        Icon {
            anchors.centerIn: parent
            name: Theme.bottom ? "keyboard_arrow_up" : "keyboard_arrow_down"
            size: Theme.fluent ? 14 : 18
        }

        MouseArea {
            id: hit

            anchors.fill: parent
            hoverEnabled: true
            onClicked: {
                Panels.at = chevron.mapToItem(null, chevron.width / 2, 0).x;
                Panels.toggle("tray");
            }
        }
    }
}
