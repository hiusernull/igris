import QtQuick
import qs.theme

Rectangle {
    property int padding: Theme.size.pad

    color: Theme.c.surfaceContainer
    radius: Theme.size.radius
    border.width: Theme.size.border
    border.color: Theme.alpha(Theme.c.outlineVariant, 0.6)
}
