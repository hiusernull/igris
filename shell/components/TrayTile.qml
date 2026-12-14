import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.theme
import qs.services

Rectangle {
    id: slot

    required property SystemTrayItem modelData
    required property var host
    property bool large: false

    width: large ? 32 : 28
    height: large ? 32 : 28
    radius: Theme.fluent ? Theme.size.control : Theme.size.round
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
                if (slot.modelData.hasMenu && Theme.fluent) {
                    Panels.target = slot.modelData;
                    Panels.at = slot.mapToItem(null, slot.width / 2, 0).x;
                    Panels.open = "traymenu";
                } else if (slot.modelData.hasMenu) {
                    const pos = slot.host.contentItem.mapFromItem(slot, 0, slot.height);
                    slot.modelData.display(slot.host, pos.x, pos.y + 6);
                }
            } else {
                slot.modelData.activate();
            }
        }
        onWheel: wheel => slot.modelData.scroll(wheel.angleDelta.y, false)
    }
}
