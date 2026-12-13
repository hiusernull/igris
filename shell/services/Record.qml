pragma Singleton

import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import qs.services

Singleton {
    id: root

    readonly property bool active: recorder.running
    property bool capturing: false
    property string file: ""
    property int seconds: 0
    readonly property string elapsed: Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0")

    readonly property string script: "mkdir -p \"$(dirname \"$1\")\" || exit 1
case \"$2\" in
region) g=$(slurp -d) || exit 2; echo start; exec wf-recorder -y -g \"$g\" -f \"$1\" ;;
screen) echo start; exec wf-recorder -y -o \"$3\" -f \"$1\" ;;
esac"

    function start(kind) {
        if (active)
            return;
        Panels.close();
        file = Settings.videos + "/record-" + Qt.formatDateTime(new Date(), "yyyyMMdd-HHmmss") + ".mp4";
        seconds = 0;
        capturing = false;
        recorder.command = ["sh", "-c", script, "sh", file, kind, I3.focusedMonitor?.name ?? ""];
        recorder.running = true;
    }

    function stop() {
        if (!active)
            return;
        if (!capturing)
            Quickshell.execDetached(["pkill", "-x", "-P", String(recorder.processId), "slurp"]);
        recorder.signal(2);
    }

    function toggle(kind) {
        active ? stop() : start(kind);
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.capturing
        onTriggered: root.seconds++
    }

    Process {
        id: recorder

        stdout: SplitParser {
            onRead: line => {
                if (line === "start")
                    root.capturing = true;
            }
        }
        onExited: code => {
            const captured = root.capturing;
            root.capturing = false;
            if (code === 2 || !captured && code !== 0 && code !== 1)
                return;
            if (captured && root.seconds > 0)
                Quickshell.execDetached(["notify-send", "-a", "Recorder", "-i", "media-record", "Recording saved", root.file]);
            else
                Quickshell.execDetached(["notify-send", "-a", "Recorder", "-u", "critical", "Recording failed", "wf-recorder exited with code " + code]);
        }
    }

    IpcHandler {
        target: "record"

        function region(): void {
            root.toggle("region");
        }

        function screen(): void {
            root.toggle("screen");
        }

        function stop(): void {
            root.stop();
        }
    }
}
