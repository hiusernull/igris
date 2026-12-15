import QtQuick
import qs.theme
import qs.services

Rectangle {
    property bool embedded: false
    property bool highlighted: false
    property bool hovered: false
    property bool pressed: false
    readonly property color backdrop: embedded ? "transparent" : Theme.alpha(Theme.c.surfaceContainerLow, Settings.transparency && !Settings.contrast ? Math.max(0.84, Settings.opacity / 100) : 1)

    implicitHeight: Theme.size.bar - (embedded ? 18 : 10)
    radius: height / 2
    color: Qt.tint(backdrop, Theme.alpha(Theme.c.primary, pressed ? 0.32 : highlighted ? 0.22 : hovered ? 0.14 : 0))
    border.width: embedded ? 0 : 1
    border.color: Settings.contrast ? Theme.c.outline : highlighted ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.12)

    Behavior on color {
        ColorAnimation { duration: Theme.anim.fast }
    }
}
