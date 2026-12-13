import QtQuick
import qs.theme

Text {
    property real fill: 0
    property int size: 18

    color: Theme.c.onSurface
    font.family: Theme.font.icon
    font.pixelSize: size
    font.variableAxes: ({
            "FILL": fill,
            "opsz": size
        })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    renderType: Text.NativeRendering
}
