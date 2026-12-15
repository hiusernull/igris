import QtQuick
import qs.theme
import qs.services

// The shell's own panels are centered layer surfaces, not Sway toplevels.
// Resize both sides together and persist the final size once per drag.
MouseArea {
    id: grip

    required property string panelKey
    required property real initialWidth
    required property real initialHeight
    readonly property string key: Theme.style + "/" + panelKey
    readonly property var saved: Settings.panelSizes[key]
    readonly property real preferredWidth: resizing ? dragWidth : saved?.width ?? initialWidth
    readonly property real preferredHeight: resizing ? dragHeight : saved?.height ?? initialHeight
    property bool resizing: false
    property real dragWidth: initialWidth
    property real dragHeight: initialHeight
    property point origin
    property size start

    anchors.right: parent.right
    anchors.bottom: parent.bottom
    width: 20
    height: 20
    z: 100
    hoverEnabled: true
    preventStealing: true
    cursorShape: Qt.SizeFDiagCursor

    function save(value) {
        const sizes = Object.assign({}, Settings.panelSizes);
        if (value)
            sizes[key] = value;
        else
            delete sizes[key];
        Settings.panelSizes = sizes;
    }

    onPressed: mouse => {
        origin = mapToItem(null, mouse.x, mouse.y);
        start = Qt.size(parent.width, parent.height);
        dragWidth = start.width;
        dragHeight = start.height;
        resizing = true;
    }
    onPositionChanged: mouse => {
        if (!pressed)
            return;
        const point = mapToItem(null, mouse.x, mouse.y);
        dragWidth = Math.min(parent.parent.width, Math.max(720, start.width + 2 * (point.x - origin.x)));
        dragHeight = Math.min(parent.parent.height, Math.max(440, start.height + 2 * (point.y - origin.y)));
    }
    onReleased: {
        if (dragWidth !== start.width || dragHeight !== start.height)
            save({width: Math.round(dragWidth), height: Math.round(dragHeight)});
        resizing = false;
    }
    onCanceled: resizing = false
    onDoubleClicked: save(null)

    Repeater {
        model: 3
        Rectangle {
            required property int index
            x: 5 + index * 3
            y: 11 + index * 2
            width: 13 - index * 4
            height: 1
            rotation: -45
            antialiasing: true
            color: grip.containsMouse ? Theme.c.primary : Theme.c.onSurfaceVariant
        }
    }
}
