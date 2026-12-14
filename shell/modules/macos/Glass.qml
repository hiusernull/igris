import QtQuick
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: glass

    property real tint: 0.88
    readonly property bool dark: Theme.mode === "dark"
    readonly property real opacityLevel: Settings.transparency && !Settings.contrast ? Math.min(0.99, Math.max(0.28, tint + (Settings.opacity - 94) / 100)) : 1
    readonly property color base: Settings.contrast ? Theme.c.surface : dark ? "#24252e" : "#f4f5fb"

    radius: 25
    border.width: 1
    border.color: Qt.rgba(1, 1, 1, dark ? 0.42 : 0.72)
    gradient: Gradient {
        GradientStop { position: 0; color: Theme.alpha(Qt.lighter(glass.base, glass.dark ? 1.32 : 1.04), glass.opacityLevel) }
        GradientStop { position: 1; color: Theme.alpha(glass.base, glass.opacityLevel) }
    }

    Shade {
        depth: 13
        radius: glass.radius
    }

    MouseArea {
        anchors.fill: parent
        z: -1
    }
}
