pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool ready: sink?.ready ?? false
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property bool muted: sink?.audio?.muted ?? true
    readonly property bool micMuted: source?.audio?.muted ?? true

    readonly property string icon: muted || volume <= 0 ? "volume_off" : volume < 0.34 ? "volume_mute" : volume < 0.67 ? "volume_down" : "volume_up"

    readonly property bool listening: Pipewire.nodes.values.some(n => n.isStream && !n.isSink && n.audio && !(n.properties["stream.monitor"] === "true"))

    readonly property bool sharing: Pipewire.nodes.values.some(n => n.properties["media.class"] === "Video/Source" && String(n.name).startsWith("xdpw"))

    signal changed
    signal micToggled

    function setVolume(value) {
        if (!ready)
            return;
        sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1.5, value));
        changed();
    }

    function step(delta) {
        setVolume(Math.round((volume + delta) * 20) / 20);
    }

    function toggleMute() {
        if (!ready)
            return;
        sink.audio.muted = !sink.audio.muted;
        changed();
    }

    function toggleMic() {
        if (!source?.ready)
            return;
        source.audio.muted = !source.audio.muted;
        micToggled();
    }

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    IpcHandler {
        target: "audio"

        function up(): void {
            root.step(0.05);
        }

        function down(): void {
            root.step(-0.05);
        }

        function mute(): void {
            root.toggleMute();
        }

        function mic(): void {
            root.toggleMic();
        }
    }
}
