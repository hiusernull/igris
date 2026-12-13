pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property bool available: false
    property real value: 0

    signal changed

    function parse(line) {
        const parts = line.trim().split(",");
        if (parts.length < 5)
            return;
        available = true;
        value = parseInt(parts[2]) / Math.max(1, parseInt(parts[4]));
    }

    function step(delta) {
        if (!available)
            return;
        control.command = ["brightnessctl", "-m", "set", Math.abs(Math.round(delta * 100)) + "%" + (delta < 0 ? "-" : "+")];
        control.running = true;
    }

    function set(target) {
        if (!available)
            return;
        value = Math.max(0.01, Math.min(1, target));
        control.command = ["brightnessctl", "-m", "set", Math.round(value * 100) + "%"];
        control.running = true;
    }

    Process {
        id: control

        command: ["brightnessctl", "-m", "info"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                const wasAvailable = root.available;
                root.parse(text);
                if (wasAvailable)
                    root.changed();
            }
        }
    }

    IpcHandler {
        target: "brightness"

        function up(): void {
            root.step(0.05);
        }

        function down(): void {
            root.step(-0.05);
        }
    }
}
