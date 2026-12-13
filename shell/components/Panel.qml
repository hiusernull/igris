import QtQuick
import qs.theme

Island {
    color: Theme.acrylic
    radius: Theme.size.overlay
    border.color: Theme.fluent ? Theme.stroke : Theme.alpha(Theme.c.outlineVariant, 0.6)

    Shade {
        visible: Theme.fluent
        radius: parent.radius
    }

    MouseArea {
        anchors.fill: parent
        z: -1
    }
}
