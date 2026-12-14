import QtQuick
import qs.theme

Text {
    color: Theme.c.onSurface
    font.family: Theme.font.sans
    font.pixelSize: Theme.font.body
    verticalAlignment: Text.AlignVCenter
    elide: Text.ElideRight
    font.hintingPreference: Theme.legacy ? Font.PreferFullHinting : Font.PreferDefaultHinting
    renderType: Text.NativeRendering
}
