pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    property int minutes: 30
    property int left: 0
    property bool paused: false
    property bool quiet: false
    readonly property bool running: left > 0
    readonly property string shown: Math.floor(left / 60) + ":" + String(left % 60).padStart(2, "0")

    function start() {
        quiet = Settings.dnd;
        Settings.dnd = true;
        paused = false;
        left = minutes * 60;
    }

    function stop(done) {
        left = 0;
        paused = false;
        Settings.dnd = quiet;
        if (done)
            Quickshell.execDetached(["notify-send", "-a", "Clock", "-i", "alarm", "Focus session complete", "Time for a break."]);
    }

    Timer {
        interval: 1000
        repeat: true
        running: root.running && !root.paused
        onTriggered: {
            root.left -= 1;
            if (root.left <= 0)
                root.stop(true);
        }
    }
}
