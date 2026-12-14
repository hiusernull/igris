import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components

Column {
    id: root

    property var state: ({
            checked: 0,
            list: []
        })
    property bool busy: false
    property string error: ""
    readonly property bool fresh: state.checked > 0 && Date.now() / 1000 - state.checked < 21600

    function check() {
        busy = true;
        error = "";
        look.running = true;
    }

    function when(seconds) {
        if (!seconds)
            return "never";
        const d = new Date(seconds * 1000);
        const today = new Date().toDateString() === d.toDateString();
        return (today ? "today, " : Qt.formatDate(d, "MMMM d, ") ) + Qt.formatTime(d, "HH:mm");
    }

    spacing: Theme.fluent ? 3 : 6
    Component.onCompleted: saved.running = true

    Process {
        id: saved

        command: ["igris", "updates"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.state = JSON.parse(text);
                } catch (e) {}
                if (!Theme.mac && !root.fresh)
                    root.check();
            }
        }
    }

    Process {
        id: look

        command: ["igris", "updates", "check"]
        stdout: StdioCollector { id: output }
        stderr: StdioCollector { id: problem }
        onExited: code => {
            root.busy = false;
            if (code !== 0) {
                root.error = problem.text.trim() || "Unable to check for updates";
                return;
            }
            try {
                const result = JSON.parse(output.text);
                if (result.checked && Array.isArray(result.list))
                    root.state = result;
                else
                    root.error = "No update information available";
            } catch (e) {
                root.error = "Invalid update information";
            }
        }
    }

    Rectangle {
        width: root.width
        height: 104
        radius: Theme.size.radius
        color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
        border.width: 1
        border.color: Theme.stroke

        Icon {
            id: badge

            x: 24
            anchors.verticalCenter: parent.verticalCenter
            name: !root.busy && (root.error || !root.state.checked) ? "system_update" : root.busy ? "autorenew" : root.state.list.length > 0 ? "update" : "check_circle"
            size: 44
            color: root.error ? Theme.c.error : !root.state.checked ? (Theme.mac ? Theme.macAccent : Theme.c.primary) : root.state.list.length > 0 || root.busy ? Theme.c.primary : "#6ccb5f"

            RotationAnimation on rotation {
                running: root.busy
                from: 0
                to: 360
                duration: 1200
                loops: Animation.Infinite
                onStopped: badge.rotation = 0
            }
        }

        Column {
            anchors.left: badge.right
            anchors.leftMargin: 20
            anchors.right: action.left
            anchors.rightMargin: 16
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2

            Label {
                width: parent.width
                wrapMode: Text.Wrap
                maximumLineCount: 2
                text: !root.busy && root.error ? "Check failed" : !root.busy && !root.state.checked ? "Check for updates" : root.busy ? "Checking for updates..." : root.state.list.length > 0 ? "Updates available" : "You're up to date"
                font.pixelSize: Theme.font.title + (Theme.mac ? 1 : 4)
                font.weight: Font.DemiBold
            }

            Label {
                width: parent.width
                elide: Text.ElideRight
                text: root.error || "Last checked: " + root.when(root.state.checked)
                color: root.error ? Theme.c.error : Theme.c.onSurfaceVariant
            }
        }

        Button {
            id: action

            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            active: true
            enabled: !root.busy
            opacity: enabled ? 1 : 0.5
            text: Theme.mac && !root.state.checked ? "Check Now" : !root.error && root.state.list.length > 0 && !root.busy ? "Download & install all" : "Check for updates"
            onClicked: !root.error && root.state.list.length > 0 && !root.busy ? Quickshell.execDetached(["igris", "updates", "install"]) : root.check()
        }
    }

    Label {
        visible: root.state.list.length > 0
        topPadding: 8
        bottomPadding: 4
        text: root.state.list.length + (root.state.list.length === 1 ? " update" : " updates")
        font.weight: Font.DemiBold
    }

    Repeater {
        model: root.state.list

        Entry {
            required property var modelData

            width: root.width
            card: true
            interactive: false
            icon: "inventory"
            title: modelData.name
            detail: modelData.from + "  →  " + modelData.to

            Label {
                text: "Pending install"
                color: Theme.c.onSurfaceVariant
            }
        }
    }

    Label {
        topPadding: 8
        bottomPadding: 4
        text: "More options"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        icon: "history"
        title: "Update history"
        detail: "Opens the package log in a terminal"
        onClicked: Quickshell.execDetached(["igris", "term", "less", "+G", "/var/log/pacman.log"])

        Icon {
            name: "open_in_new"
            size: 16
        }
    }
}
