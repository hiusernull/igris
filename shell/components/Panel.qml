import QtQuick
import qs.theme

Island {
    property bool showShadow: Theme.fluent

    color: Theme.acrylic
    radius: Theme.size.overlay
    border.color: Theme.fluent ? Theme.stroke : Theme.alpha(Theme.c.outlineVariant, 0.6)

    Shade {
        visible: parent.showShadow
        radius: parent.radius
    }

    MouseArea {
        anchors.fill: parent
        z: -1
    }
}
