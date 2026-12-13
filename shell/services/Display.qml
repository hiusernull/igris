pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services

Singleton {
    id: root

    property bool awake: false

    property bool pause: false

    Process {
        running: Settings.night && !root.pause
        command: Settings.nightScheduled ? ["wlsunset", "-t", String(Settings.nightTemperature), "-T", "6500", "-S", "07:00", "-s", "19:30", "-d", "1800"] : ["wlsunset", "-t", String(Settings.nightTemperature), "-T", String(Settings.nightTemperature + 1), "-S", "23:58", "-s", "23:59", "-d", "1"]
        onCommandChanged: if (Settings.night) {
            root.pause = true;
            resume.interval = 150;
            resume.restart();
        }
        onExited: if (Settings.night && !root.pause) {
            root.pause = true;
            resume.interval = 10000;
            resume.restart();
        }
    }

    Timer {
        id: resume

        interval: 150
        onTriggered: root.pause = false
    }

    Timer {
        interval: Math.max(1, Settings.wallpaperMinutes) * 60000
        repeat: true
        running: Settings.wallpaperMinutes > 0 && !Panels.locked
        onTriggered: Quickshell.execDetached(["igris", "wall", "random"])
    }

    IpcHandler {
        target: "display"

        function awake(): void {
            root.awake = !root.awake;
        }

        function night(): void {
            Settings.night = !Settings.night;
        }
    }
}
