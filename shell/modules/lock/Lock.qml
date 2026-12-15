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
        answered = false;
        if (!pam.start()) {
            busy = false;
            message = "Authentication unavailable";
        }
    }

    property bool answered: false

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
        onPamMessage: {
            if (!responseRequired)
                return;
            if (root.answered) {
                root.message = message || "Unsupported prompt";
                abort();
                root.busy = false;
                return;
            }
            root.answered = true;
            respond(String(root.input));
            root.input = "";
        }
        onCompleted: result => {
            root.busy = false;
            if (result === PamResult.Success)
                Panels.locked = false;
            else if (result === PamResult.Failed)
                root.message = "Wrong password";
            else if (!root.message)
                root.message = "Authentication error";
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

    // Hold only logind's idle action. Lid switches and explicit sleep still work.
    // Closing the shell's stdin pipe also releases the inhibitor.
    Process {
        running: Settings.lockOnly
        stdinEnabled: true
        command: ["systemd-inhibit", "--what=idle", "--mode=block", "--who=Igris",
            "--why=Lock only while idle and keep background jobs running", "cat"]
    }

    IdleMonitor {
        enabled: !Settings.lockOnly && Settings.lockMinutes > 1 && Brightness.available
        timeout: Settings.lockMinutes * 60 - 30
        respectInhibitors: true
        onIsIdleChanged: Brightness.idle = enabled && isIdle
        onEnabledChanged: if (!enabled) Brightness.idle = false
    }

    // Quickshell may lose idle callbacks when an existing monitor's timeout
    // or inhibitor policy changes, including the initial settings file load.
    Variants {
        model: Settings.lockMinutes > 0 ? [{ seconds: Settings.lockMinutes * 60, respect: !Settings.lockOnly }] : []

        IdleMonitor {
            required property var modelData
            timeout: modelData.seconds
            respectInhibitors: modelData.respect
            onIsIdleChanged: if (isIdle)
                Panels.locked = true
        }
    }

    IdleMonitor {
        enabled: !Settings.lockOnly && Settings.screenOffMinutes > 0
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
        enabled: !Settings.lockOnly && Settings.suspendMinutes > 0 && (!Power.present || !Power.charging)
        timeout: Settings.suspendMinutes * 60
        respectInhibitors: true
        onIsIdleChanged: if (enabled && isIdle) {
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
