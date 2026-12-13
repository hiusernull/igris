import QtQuick
import qs.theme

Island {
    color: Theme.c.surfaceContainerLow
    radius: Theme.size.radius + 6

    MouseArea {
        anchors.fill: parent
        z: -1
    }
}
