import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components

Column {
    id: root

    property var info: null
    property string armed: ""
    readonly property real scale: info ? Math.max(info.used, info.parts.reduce((a, p) => a + p.bytes, 0)) : 1
    readonly property var icons: ({
            "Apps & features": "apps",
            "Documents": "description",
            "Pictures": "image",
            "Videos": "movie",
            "Music": "music_note",
            "Downloads": "download",
            "Desktop": "desktop_windows",
            "Temporary files": "delete_sweep",
            "Recycle Bin": "delete",
            "Package cache": "inventory_2",
            "Other": "folder"
        })
    readonly property var places: ({
            "Documents": "documents",
            "Pictures": "pictures",
            "Videos": "videos",
            "Music": "music",
            "Downloads": "downloads"
        })

    spacing: Theme.fluent ? 3 : 6

    function bytes(n) {
        const units = ["B", "KB", "MB", "GB", "TB"];
        let i = 0;
        while (n >= 1024 && i < units.length - 1) {
            n /= 1024;
            i++;
        }
        return (i > 2 ? n.toFixed(1) : Math.round(n)) + " " + units[i];
    }

    function clean(what) {
        if (armed !== what) {
            armed = what;
            disarm.restart();
            return;
        }
        armed = "";
        sweep.command = ["igris", "storage", "clean", what];
        sweep.running = true;
    }

    Component.onCompleted: if (Theme.mac && visible) read.running = true
    onVisibleChanged: if (visible)
        read.running = true

    Timer {
        id: disarm

        interval: 3000
        onTriggered: root.armed = ""
    }

    Process {
        id: read

        command: ["igris", "storage"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.info = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Process {
        id: sweep

        onExited: read.running = true
    }

    Rectangle {
        width: root.width
        height: 96
        radius: Theme.size.radius
        color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
        border.width: 1
        border.color: Theme.stroke

        Label {
            x: 18
            y: 16
            text: "Local disk"
            font.weight: Font.DemiBold
        }

        Label {
            anchors.right: parent.right
            anchors.rightMargin: 18
            y: 16
            text: root.info ? root.bytes(root.info.used) + " used of " + root.bytes(root.info.total) : "Calculating…"
            color: Theme.c.onSurfaceVariant
        }

        Rectangle {
            x: 18
            y: 46
            width: parent.width - 36
            height: 8
            radius: 4
            color: Theme.alpha(Theme.c.onSurface, 0.1)

            Rectangle {
                width: root.info ? parent.width * root.info.used / Math.max(1, root.info.total) : 0
                height: parent.height
                radius: 4
                color: Theme.mac ? Theme.macAccent : Theme.c.primary
            }
        }

        Label {
            x: 18
            y: 64
            text: root.info ? root.bytes(root.info.free) + " free" : ""
            font.pixelSize: Theme.font.small
            color: Theme.c.onSurfaceVariant
        }
    }

    Repeater {
        model: root.info ? root.info.parts.filter(p => p.bytes > 0) : []

        Entry {
            required property var modelData

            readonly property string place: root.places[modelData.name] ?? ""

            width: root.width
            card: true
            icon: root.icons[modelData.name] ?? "folder"
            title: Theme.mac && modelData.name === "Recycle Bin" ? "Trash" : modelData.name
            detail: root.bytes(modelData.bytes)
            interactive: place !== ""
            onClicked: Quickshell.execDetached(["xdg-open", Quickshell.env("HOME") + "/" + modelData.name])

            Rectangle {
                anchors.verticalCenter: parent.verticalCenter
                width: 160
                height: 4
                radius: 2
                color: Theme.alpha(Theme.c.onSurface, 0.1)

                Rectangle {
                    width: parent.width * Math.min(1, modelData.bytes / root.scale)
                    height: parent.height
                    radius: 2
                    color: Theme.mac ? Theme.macAccent : Theme.c.primary
                }
            }
        }
    }

    Label {
        topPadding: 14
        bottomPadding: 4
        text: "Cleanup recommendations"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        icon: "image"
        title: "Thumbnails"
        detail: "Previews of pictures and videos; they are made again when needed"
        interactive: false

        Button {
            text: root.armed === "temp" ? "Clear?" : "Clear"
            active: root.armed === "temp"
            onClicked: root.clean("temp")
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "delete"
        title: Theme.mac ? "Trash" : "Recycle Bin"
        detail: "Deleted files are removed for good"
        interactive: false

        Button {
            text: root.armed === "trash" ? "Empty for good?" : "Empty"
            active: root.armed === "trash"
            onClicked: root.clean("trash")
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "inventory_2"
        title: "Package cache"
        detail: "Old package downloads; asks for your password in a terminal"
        interactive: false

        Button {
            text: "Clean up"
            onClicked: root.clean("packages")
        }
    }
}
