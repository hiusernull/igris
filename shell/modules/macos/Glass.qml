import QtQuick
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: material

    property real tint: 0.88
    property bool floatingDock: false
    readonly property bool liquid: Mac.liquid && Settings.transparency && !Settings.contrast
    readonly property bool dark: Theme.mode === "dark"
    readonly property real opacityLevel: liquid ? 0 : Settings.transparency && !Settings.contrast ? Math.min(0.99, Math.max(0.28, tint + (Settings.opacity - 94) / 100)) : 1
    readonly property color base: Settings.contrast ? Theme.c.surface : dark ? "#24252e" : "#f4f5fb"

    radius: 25
    border.width: liquid ? 0 : 1
    border.color: Qt.rgba(1, 1, 1, dark ? 0.42 : 0.72)
    gradient: Gradient {
        GradientStop { position: 0; color: Theme.alpha(Qt.lighter(material.base, material.dark ? 1.32 : 1.04), material.opacityLevel) }
        GradientStop { position: 1; color: Theme.alpha(material.base, material.opacityLevel) }
    }

    Loader {
        anchors.fill: parent
        active: material.liquid
        sourceComponent: Lens {
            refract: !material.floatingDock
            radius: material.radius
            pale: !material.dark
            tint: material.floatingDock ? 0.28 : material.dark ? 0.61 : 0.78
        }
    }

    Shade {
        depth: 13
        radius: material.radius
    }

    MouseArea {
        anchors.fill: parent
        z: -1
    }
}
