import QtQuick
import qs.theme
import "../lib/fluent.js" as Fluent

Text {
    id: root

    property real fill: 0
    property int size: 18
    property string name: ""
    readonly property var face: fill > 0.5 ? Theme.fluentFonts.item?.solid : Theme.fluentFonts.item?.line
    readonly property string glyph: face?.status === FontLoader.Ready ? Fluent.glyph(name, fill > 0.5) : ""

    text: glyph || name
    color: Theme.c.onSurface
    font.family: glyph ? face.name : Theme.font.icon
    font.pixelSize: glyph ? Math.round(size * 0.92) : size
    font.variableAxes: glyph ? ({}) : ({
            "FILL": fill,
            "opsz": size
        })
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    renderType: Text.NativeRendering
}
