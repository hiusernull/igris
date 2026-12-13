import QtQuick
import qs.theme

Rectangle {
    id: root

    property var values: []
    property bool grid: false

    color: "transparent"
    border.width: 1
    border.color: Theme.alpha(Theme.c.primary, 0.6)

    onValuesChanged: canvas.requestPaint()

    Canvas {
        id: canvas

        anchors.fill: parent
        anchors.margins: 1
        onPaint: {
            const ctx = getContext("2d");
            ctx.reset();
            const w = width, h = height;
            if (root.grid) {
                ctx.strokeStyle = Theme.alpha(Theme.c.primary, 0.15);
                ctx.lineWidth = 1;
                for (let i = 1; i < 10; i++) {
                    ctx.beginPath();
                    ctx.moveTo(0, Math.round(h * i / 10) + 0.5);
                    ctx.lineTo(w, Math.round(h * i / 10) + 0.5);
                    ctx.stroke();
                }
                for (let i = 1; i < 20; i++) {
                    ctx.beginPath();
                    ctx.moveTo(Math.round(w * i / 20) + 0.5, 0);
                    ctx.lineTo(Math.round(w * i / 20) + 0.5, h);
                    ctx.stroke();
                }
            }
            const list = root.values;
            if (list.length < 2)
                return;
            const step = w / 59;
            const start = w - (list.length - 1) * step;
            ctx.beginPath();
            ctx.moveTo(start, h);
            for (let i = 0; i < list.length; i++)
                ctx.lineTo(start + i * step, h - Math.max(0, Math.min(1, list[i])) * h);
            ctx.lineTo(w, h);
            ctx.closePath();
            ctx.fillStyle = Theme.alpha(Theme.c.primary, 0.18);
            ctx.fill();
            ctx.beginPath();
            for (let i = 0; i < list.length; i++)
                ctx.lineTo(start + i * step, h - Math.max(0, Math.min(1, list[i])) * h);
            ctx.strokeStyle = Theme.c.primary;
            ctx.lineWidth = 1.5;
            ctx.stroke();
        }
    }
}
