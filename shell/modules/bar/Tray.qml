import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.theme

Row {
    id: root

    required property var window

    spacing: 2
    visible: SystemTray.items.values.length > 0

    Repeater {
        model: SystemTray.items

        Rectangle {
            id: slot

            required property SystemTrayItem modelData

            width: 28
            height: 28
            radius: Theme.size.round
            color: area.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

            IconImage {
                anchors.centerIn: parent
                implicitSize: 16
                source: slot.modelData.icon
                asynchronous: true
            }

            MouseArea {
                id: area

                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onClicked: mouse => {
                    if (mouse.button === Qt.MiddleButton) {
                        slot.modelData.secondaryActivate();
                    } else if (mouse.button === Qt.RightButton || slot.modelData.onlyMenu) {
                        if (slot.modelData.hasMenu) {
                            const pos = root.window.mapFromItem(slot, 0, slot.height);
                            slot.modelData.display(root.window, pos.x, pos.y + 6);
                        }
                    } else {
                        slot.modelData.activate();
                    }
                }
                onWheel: wheel => slot.modelData.scroll(wheel.angleDelta.y, false)
            }
        }
    }
}
