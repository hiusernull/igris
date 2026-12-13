import QtQuick
import qs.theme

Item {
    id: root

    property real radius: Theme.size.overlay
    property int depth: 16

    anchors.fill: parent
    z: -1

    Repeater {
        model: 5

        Rectangle {
            required property int index

            readonly property real spread: (index + 1) * root.depth / 5

            x: -spread
            y: -spread + root.depth / 3
            width: root.width + spread * 2
            height: root.height + spread * 2
            radius: root.radius + spread
            color: "transparent"
            border.width: root.depth / 5
            border.color: Qt.rgba(0, 0, 0, (Theme.mode === "light" ? 0.05 : 0.09) * (5 - index) / 5)
        }
    }
}
