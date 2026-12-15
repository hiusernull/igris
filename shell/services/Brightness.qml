pragma Singleton

import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import qs.services

Singleton {
    id: root

    property var outputs: []
    property var requested: ({})
    property var writing: null
    property bool dirty: true
    property bool idle: false
    property string failure: ""
    property string last: ""
    readonly property string topology: Quickshell.screens.map(s => s.name).join(",")
    readonly property string focused: I3.focusedMonitor?.name || Quickshell.screens[0]?.name || ""
    readonly property bool available: !!device(focused)
    readonly property real value: level(focused)
    readonly property bool linked: Settings.syncBrightness && outputs.length > 1
    signal changed

    function device(name) {
        return outputs.find(o => o.name === name);
    }

    function level(name) {
        if (!name)
            return 1;
        return (requested[name] ?? (writing?.name === name ? writing.level : device(name)?.level) ?? 100) / 100;
    }

    function shade(name) {
        const screen = device(name);
        return idle ? 0.85 : screen?.kind === "software" ? 1 - level(name) : 0;
    }

    function refresh() {
        dirty = true;
        pump.restart();
    }

    function step(delta) {
        set(value + delta);
    }

    function set(target) {
        adjust(focused, target);
    }

    function adjust(name, target) {
        if (!device(name) || !Number.isFinite(target))
            return;
        last = name;
        failure = "";
        const next = Object.assign({}, requested);
        outputs = outputs.map(o => {
            if (!linked && o.name !== name)
                return o;
            const percent = Math.min(100, Math.max(o.kind === "software" ? 20 : 1, Math.round(target * 100)));
            if (o.kind === "software")
                return Object.assign({}, o, {level: percent});
            next[o.name] = percent;
            return o;
        });
        requested = next;
        if (!pump.running)
            pump.start();
        changed();
    }

    function schedule() {
        if (writing || query.running || control.running)
            return;
        const keys = Object.keys(requested);
        if (keys.length) {
            const name = keys[0];
            writing = { name, level: requested[name] };
            const next = Object.assign({}, requested);
            delete next[name];
            requested = next;
            control.command = ["igris", "brightness", "set", name, String(writing.level)];
            control.running = true;
        } else if (dirty) {
            dirty = false;
            query.running = true;
        }
    }

    onTopologyChanged: refresh()
    Component.onCompleted: refresh()

    Timer {
        id: pump
        interval: 65
        onTriggered: root.schedule()
    }

    Process {
        id: query
        command: ["igris", "brightness", "list"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.outputs = JSON.parse(text).map(o => {
                        const old = root.device(o.name);
                        return o.kind === "software" && old?.kind === "software" ? old : o;
                    });
                    root.failure = "";
                } catch (error) {
                    root.outputs = [];
                    root.failure = "Could not read brightness";
                }
                pump.restart();
            }
        }
    }

    Process {
        id: control
        stdout: StdioCollector {
            onStreamFinished: {
                const job = root.writing;
                try {
                    const updated = JSON.parse(text)[0];
                    if (updated.name !== job.name || !Number.isFinite(updated.level))
                        throw new Error("Missing display level");
                    root.outputs = root.outputs.map(o => o.name === job.name ? updated : o);
                } catch (error) {
                    root.failure = "Brightness change failed on " + job.name;
                }
                root.writing = null;
                pump.restart();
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

        function status(): string {
            return JSON.stringify(root.outputs.map(o => ({name: o.name, kind: o.kind, level: Math.round(root.level(o.name) * 100)})));
        }
    }
}
