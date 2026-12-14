import QtQuick

Canvas {
    id: root

    required property string kind
    property color ink: "white"
    width: 28
    height: width
    onInkChanged: requestPaint()
    onKindChanged: requestPaint()
    onPaint: {
        const c = getContext("2d");
        c.reset();
        c.scale(width / 28, height / 28);
        c.lineJoin = "round";
        c.lineCap = "round";
        c.lineWidth = 2;
        c.strokeStyle = ink;
        c.fillStyle = ink;
        const box = (x, y, w, h, r, fill) => {
            c.beginPath();
            c.roundedRect(x, y, w, h, r, r);
            if (fill)
                c.fill();
            else
                c.stroke();
        };
        switch (kind) {
        case "spaces":
            for (let y = 5; y <= 19; y += 7)
                box(1, y, 4.5, 4.5, 1, true);
            c.globalAlpha = 0.68;
            box(9, 6, 17, 16, 2, false);
            break;
        case "screens":
            box(8, 9, 17, 14, 2.5, false);
            c.beginPath();
            c.moveTo(20, 8);
            c.lineTo(20, 6);
            c.quadraticCurveTo(20, 3, 17, 3);
            c.lineTo(5, 3);
            c.quadraticCurveTo(2, 3, 2, 6);
            c.lineTo(2, 16);
            c.quadraticCurveTo(2, 19, 5, 19);
            c.lineTo(7, 19);
            c.stroke();
            break;
        case "dock":
            c.globalAlpha = 0.7;
            box(2.5, 5, 23, 18, 2.5, false);
            c.fillRect(3, 8, 22, 1.6);
            c.globalAlpha = 1;
            box(6, 17, 16, 3.8, 1.5, true);
            break;
        case "contrast":
            c.beginPath();
            c.arc(14, 14, 10, 0, 2 * Math.PI);
            c.stroke();
            c.beginPath();
            c.arc(14, 14, 10, -Math.PI / 2, Math.PI / 2);
            c.lineTo(14, 18.5);
            c.arc(14, 14, 4.5, Math.PI / 2, -Math.PI / 2, true);
            c.closePath();
            c.fill();
            c.beginPath();
            c.arc(14, 14, 4.5, Math.PI / 2, 1.5 * Math.PI);
            c.fill();
            break;
        case "nearby":
            c.lineWidth = 1.6;
            for (const r of [4.5, 7.7, 10.9]) {
                c.beginPath();
                c.arc(14, 13.5, r, Math.PI * 0.72, Math.PI * 2.28);
                c.stroke();
            }
            c.beginPath();
            c.arc(14, 13.5, 2.3, 0, 2 * Math.PI);
            c.fill();
            c.beginPath();
            c.moveTo(14, 17);
            c.lineTo(19, 24.5);
            c.lineTo(9, 24.5);
            c.closePath();
            c.fill();
            break;
        }
    }
}
