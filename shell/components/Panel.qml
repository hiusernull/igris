import QtQuick
import qs.theme

Island {
    property int shadowDepth: 14

    color: Theme.mac ? Theme.macSurface : Theme.acrylic
    radius: Theme.glass ? 23 : Theme.size.overlay
    border.color: Theme.glass ? "#55ffffff" : Theme.mac || Theme.fluent ? Theme.stroke : Theme.alpha(Theme.c.outlineVariant, 0.6)

    Shade {
        visible: Theme.fluent || Theme.mac
        depth: Theme.mac ? parent.shadowDepth : 16
        radius: parent.radius
    }

    MouseArea {
        anchors.fill: parent
        z: -1
    }
}
