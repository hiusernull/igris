import QtQuick
import qs.theme

Item {
    id: root

    property real radius: Theme.size.overlay
    property int depth: 16
    readonly property real corner: Math.max(0, Math.min(radius, width / 2, height / 2))
    readonly property real strength: Theme.mode === "light" ? 0.09 : 0.14

    anchors.fill: parent
    z: -1

    component Fade: Canvas {
        id: tile

        property bool curved: false
        property real inset: curved ? root.corner : 0
        readonly property real reach: Math.max(0, root.depth)
        readonly property real strength: root.strength

        width: inset + reach
        height: curved ? width : 1
        smooth: true
        onInsetChanged: requestPaint()
        onStrengthChanged: requestPaint()
        onReachChanged: requestPaint()

        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            if (reach <= 0)
                return;
            const fade = curved ? ctx.createRadialGradient(0, 0, 0, 0, 0, width) : ctx.createLinearGradient(0, 0, width, 0);
            for (let i = 0; i <= 16; ++i) {
                const t = i / 16;
                const alpha = strength * (1 - t) ** 3;
                fade.addColorStop((inset + reach * t) / width, Qt.rgba(0, 0, 0, alpha));
            }
            ctx.fillStyle = fade;
            ctx.fillRect(0, 0, width, height);
            if (inset > 0) {
                ctx.globalCompositeOperation = "destination-out";
                ctx.beginPath();
                ctx.arc(0, 0, inset, 0, 2 * Math.PI);
                ctx.fillStyle = "black";
                ctx.fill();
            }
        }
    }

    Repeater {
        model: root.visible && root.depth > 0 ? 4 : 0

        Item {
            id: quadrant

            required property int index
            readonly property bool horizontal: index % 2 === 0
            readonly property real length: (horizontal ? root.width : root.height) - 2 * root.corner

            x: index === 0 || index === 3 ? root.corner : root.width - root.corner
            y: index < 2 ? root.corner : root.height - root.corner
            rotation: index * 90
            transformOrigin: Item.TopLeft

            Fade {
                curved: true
                rotation: 180
                transformOrigin: Item.TopLeft
            }

            Fade {
                y: -root.corner
                rotation: -90
                transformOrigin: Item.TopLeft
                transform: Scale { xScale: quadrant.length }
            }
        }
    }
}
