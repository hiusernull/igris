import QtQuick
import qs.theme

Island {
    color: Theme.mac ? Theme.macSurface : Theme.acrylic
    radius: Theme.glass ? 23 : Theme.size.overlay
    border.color: Theme.glass ? "#55ffffff" : Theme.mac || Theme.fluent ? Theme.stroke : Theme.alpha(Theme.c.outlineVariant, 0.6)

    MouseArea {
        anchors.fill: parent
        z: -1
    }
}
