import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pam
import qs.theme
import qs.services

Scope {
    id: root

    property string input: ""
    property string message: ""
    property bool busy: false

    function submit() {
        if (busy || input === "")
            return;
        busy = true;
        message = "";
        pam.start();
    }

    Connections {
        target: Panels

        function onLockedChanged() {
            marker.setText(Panels.locked ? "1" : "0");
            if (Panels.locked) {
                root.input = "";
                root.message = "";
                Panels.close();
            }
        }
    }

    FileView {
        id: marker

        path: Theme.state + "/igris/locked"
        blockLoading: true
        printErrors: false
        atomicWrites: true
        Component.onCompleted: {
            if (text().trim() === "1")
                Panels.locked = true;
        }
    }

    PamContext {
        id: pam

        config: "login"
        onResponseRequiredChanged: {
            if (responseRequired) {
                respond(String(root.input));
                root.input = "";
            }
        }
        onCompleted: result => {
            root.busy = false;
            if (result === PamResult.Success) {
                Panels.locked = false;
            } else {
                root.message = "Wrong password";
            }
        }
        onError: () => {
            root.busy = false;
            root.message = "Authentication error";
        }
    }

    WlSessionLock {
        locked: Panels.locked

        LockSurface {
            lock: root
        }
    }

    IdleMonitor {
        enabled: Settings.lockMinutes > 1 && Brightness.available
        timeout: Settings.lockMinutes * 60 - 30
        respectInhibitors: true
        onIsIdleChanged: Quickshell.execDetached(isIdle ? ["brightnessctl", "-q", "-s", "set", "10%"] : ["brightnessctl", "-q", "-r"])
    }

    IdleMonitor {
        enabled: Settings.lockMinutes > 0
        timeout: Settings.lockMinutes * 60
        respectInhibitors: true
        onIsIdleChanged: if (isIdle)
            Panels.locked = true
    }

    IdleMonitor {
        enabled: Settings.screenOffMinutes > 0
        timeout: Settings.screenOffMinutes * 60
        respectInhibitors: true
        onIsIdleChanged: Quickshell.execDetached(["swaymsg", "output * power " + (isIdle ? "off" : "on")])
    }

    Process {
        id: sleep

        running: true
        command: ["gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1", "--object-path", "/org/freedesktop/login1"]
        stdout: SplitParser {
            onRead: line => {
                if (Settings.lockOnSleep && line.includes("PrepareForSleep (true"))
                    Panels.locked = true;
            }
        }
        onExited: retry.start()
    }

    Timer {
        id: retry

        interval: 5000
        onTriggered: sleep.running = true
    }

    IdleMonitor {
        enabled: Settings.suspendMinutes > 0 && (!Power.present || !Power.charging)
        timeout: Settings.suspendMinutes * 60
        respectInhibitors: true
        onIsIdleChanged: if (isIdle) {
            Panels.locked = true;
            Quickshell.execDetached(["systemctl", "suspend"]);
        }
    }

    IpcHandler {
        target: "lock"

        function lock(): void {
            Panels.locked = true;
        }
    }
}
