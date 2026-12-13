import QtQuick
import qs.theme

Canvas {
    id: root

    property var values: []
    property color tint: Theme.c.primary

    height: 72
    onValuesChanged: requestPaint()
    onTintChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.reset();
        const n = values.length;
        if (n < 2)
            return;
        const step = width / 39;
        const x0 = width - (n - 1) * step;
        const y = v => height - 2 - Math.max(0, Math.min(1, v)) * (height - 4);
        ctx.beginPath();
        ctx.moveTo(x0, height);
        for (let i = 0; i < n; i++)
            ctx.lineTo(x0 + i * step, y(values[i]));
        ctx.lineTo(width, height);
        ctx.closePath();
        ctx.fillStyle = Qt.rgba(tint.r, tint.g, tint.b, 0.18);
        ctx.fill();
        ctx.beginPath();
        for (let i = 0; i < n; i++)
            i === 0 ? ctx.moveTo(x0, y(values[0])) : ctx.lineTo(x0 + i * step, y(values[i]));
        ctx.strokeStyle = tint;
        ctx.lineWidth = 2;
        ctx.stroke();
    }
}
