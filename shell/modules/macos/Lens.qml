import QtQuick
import Quickshell.Wayland
import qs.services
import qs.theme

Item {
    id: root

    property real radius: height / 2
    property bool highlighted: false
    property bool refract: true
    property bool pale: false
    property real tint: 0.39
    readonly property bool glass: Settings.transparency && !Settings.contrast
    readonly property bool sample: glass && refract && !!Theme.wallpaper && !ToplevelManager.activeToplevel
    readonly property real density: Math.max(0.26, Math.min(0.88, tint + (Settings.opacity - 94) / 100))

    Rectangle {
        x: -0.5
        y: 0.6
        width: parent.width + 1
        height: parent.height + 0.5
        radius: root.radius + 0.5
        color: root.glass ? "transparent" : "#363538"
        border.color: "#55130800"
        border.width: 1
    }

    Image {
        id: image
        visible: false
        source: root.sample ? "file://" + Theme.wallpaper : ""
        sourceSize.width: 96
        asynchronous: true
        onStatusChanged: surface.requestPaint()
    }

    Canvas {
        id: surface

        anchors.fill: parent
        visible: root.glass
        property bool paleGlass: root.pale
        onPaleGlassChanged: requestPaint()
        property real curvature: root.radius
        property real opacityLevel: root.density
        property real outputWidth: root.Window.width
        property real outputHeight: root.Window.height
        onOutputWidthChanged: requestPaint()
        onOutputHeightChanged: requestPaint()
        onCurvatureChanged: requestPaint()
        onOpacityLevelChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()

        Timer {
            running: surface.visible && root.sample
            interval: Theme.anim.normal + 30
            onTriggered: surface.requestPaint()
        }

        onPaint: {
            const c = getContext("2d");
            c.reset();
            const w = width, h = height;
            const shape = inset => {
                const r = Math.max(0.5, Math.min(curvature, w / 2, h / 2) - inset);
                c.beginPath();
                c.roundedRect(inset, inset, w - inset * 2, h - inset * 2, r, r);
                c.closePath();
            };
            const sampled = image.status === Image.Ready && image.implicitWidth > 0 && image.implicitHeight > 0;
            if (sampled) {
                const middle = root.mapToItem(null, w / 2, h / 2);
                const ratio = Math.max(outputWidth / image.implicitWidth, outputHeight / image.implicitHeight);
                const iw = image.implicitWidth * ratio, ih = image.implicitHeight * ratio;
                const scale = root.mapToItem(null, 1, 0).x - root.mapToItem(null, 0, 0).x;
                const dx = middle.x + (iw - outputWidth) / 2;
                const dy = middle.y + (ih - outputHeight) / 2;
                const paint = (inset, magnification, offsetX, offsetY, alpha) => {
                    const zoom = magnification / Math.max(0.1, scale);
                    const left = w / 2 - dx * zoom + offsetX;
                    const top = h / 2 - dy * zoom + offsetY;
                    c.save();
                    shape(inset);
                    c.clip();
                    c.globalAlpha = alpha;
                    c.drawImage(image, left, top, iw * zoom, ih * zoom);
                    c.restore();
                };
                paint(0, 1.24, 0, 0, 1);
                paint(2, 1.13, 0, 0, 0.63);
                paint(5, 1.07, -4, 2, 0.62);
                paint(5, 1.07, 4, -2, 0.39);
            }
            shape(0);
            const coverage = sampled ? opacityLevel : Math.min(0.9, opacityLevel + 0.15);
            c.fillStyle = paleGlass ? Qt.rgba(0.98, 0.98, 1, coverage) : Qt.rgba(0.13, 0.09, 0.08, coverage);
            c.fill();
            const light = c.createLinearGradient(0, 0, 0, h);
            light.addColorStop(0, "#73ffffff");
            light.addColorStop(0.046, "#37fff7ef");
            light.addColorStop(0.21, "#25ffffff");
            light.addColorStop(0.70, "#23ffffff");
            light.addColorStop(0.92, "#30ffffff");
            light.addColorStop(1, "#58ffffff");
            c.fillStyle = light;
            c.fill();
            const edge = c.createLinearGradient(0, 0, w * 0.11, h);
            edge.addColorStop(0, "#f5ffffff");
            edge.addColorStop(0.14, "#c2fff9f5");
            edge.addColorStop(0.44, "#20ffffff");
            edge.addColorStop(0.75, "#70fff8ef");
            edge.addColorStop(1, "#eafff8f1");
            c.strokeStyle = edge;
            c.lineWidth = 1;
            shape(0.55);
            c.stroke();
            for (let i = 1; i < 6; ++i) {
                shape(i + 0.5);
                c.strokeStyle = Qt.rgba(1, 0.96, 0.9, 0.072 / i);
                c.stroke();
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        radius: root.radius
        color: "#23ffffff"
        visible: root.highlighted
    }
}
