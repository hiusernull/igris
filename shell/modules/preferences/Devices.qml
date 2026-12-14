import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property string sub: ""
    property var mouse: ({
            left: false,
            speed: 0,
            scroll: 1,
            pad: true,
            tap: true,
            natural: true,
            padspeed: 0,
            dwt: true,
            touchpad: false
        })
    property var pending: ({})
    property var printers: []

    signal opened(string name)

    spacing: Theme.fluent ? 3 : 6

    function set(key, value) {
        const next = Object.assign({}, mouse);
        next[key] = value;
        mouse = next;
        const queue = Object.assign({}, pending);
        queue[key] = typeof value === "boolean" ? (value ? "on" : "off") : value.toFixed(2);
        pending = queue;
        commit.restart();
    }

    Component.onCompleted: if (Theme.mac && visible) {
        read.running = true;
        printing.running = true;
    }
    onVisibleChanged: if (visible) {
        read.running = true;
        printing.running = true;
    }

    Process {
        id: printing

        command: ["igris", "printers"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.printers = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Process {
        id: printer

        onExited: printing.running = true
    }

    function act(...args) {
        printer.command = ["igris", "printers"].concat(args);
        printer.running = true;
    }

    Process {
        id: read

        command: ["igris", "mouse"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.mouse = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Timer {
        id: commit

        interval: 250
        onTriggered: {
            const keys = Object.keys(root.pending);
            if (keys.length === 0 || apply.running) {
                if (keys.length > 0)
                    restart();
                return;
            }
            const key = keys[0];
            apply.command = ["igris", "mouse", "set", key, String(root.pending[key])];
            const rest = Object.assign({}, root.pending);
            delete rest[key];
            root.pending = rest;
            apply.running = true;
        }
    }

    Process {
        id: apply

        onExited: if (Object.keys(root.pending).length > 0)
            commit.restart()
    }

    component Pick: Entry {
        property string name: ""
        property string summary: ""

        width: root.width
        card: true
        title: name
        detail: summary
        onClicked: root.opened(name)

        Icon {
            name: "chevron_right"
            size: 16
        }
    }

    component Toggle: Entry {
        id: toggle

        property string key: ""

        width: root.width
        card: true
        interactive: false

        Switch {
            checked: root.mouse[toggle.key] ?? false
            onToggled: value => root.set(toggle.key, value)
        }
    }

    component Level: Entry {
        id: level

        property string key: ""
        property real low: -1
        property real high: 1

        width: root.width
        card: true
        interactive: false

        Slider {
            width: 220
            value: ((root.mouse[level.key] ?? 0) - level.low) / (level.high - level.low)
            onMoved: v => root.set(level.key, Math.round((level.low + v * (level.high - level.low)) * 20) / 20)
        }
    }

    Column {
        width: root.width
        spacing: Theme.fluent ? 3 : 6
        visible: root.sub === ""

        Label {
            topPadding: 14
            bottomPadding: 4
            text: "Device settings"
            font.weight: Font.DemiBold
        }

        Pick {
            icon: "mouse"
            name: "Mouse"
            summary: "Buttons, mouse pointer speed, scrolling"
        }

        Pick {
            visible: root.mouse.touchpad
            icon: "touch_app"
            name: "Touchpad"
            summary: "Taps, gestures, scrolling, zooming"
        }

        Pick {
            icon: "print"
            name: "Printers & scanners"
            summary: root.printers.length > 0 ? root.printers.length + (root.printers.length === 1 ? " printer" : " printers") : "Preferences, troubleshoot"
        }

        Entry {
            width: root.width
            card: true
            icon: "keyboard"
            title: "Keyboard"
            detail: "Layouts, typing language"
            onClicked: Panels.settings("time")

            Icon {
                name: "chevron_right"
                size: 16
            }
        }
    }

    Column {
        width: root.width
        spacing: Theme.fluent ? 3 : 6
        visible: root.sub === "Mouse"

        Entry {
            width: root.width
            card: true
            icon: "mouse"
            title: "Primary mouse button"
            interactive: false

            Choice {
                options: ["Left", "Right"]
                current: root.mouse.left ? 1 : 0
                onPicked: index => root.set("left", index === 1)
            }
        }

        Level {
            icon: "speed"
            title: "Mouse pointer speed"
            key: "speed"
        }

        Label {
            topPadding: 14
            bottomPadding: 4
            text: "Scrolling"
            font.weight: Font.DemiBold
        }

        Level {
            icon: "swap_vert"
            title: "Scroll speed"
            detail: "How far each turn of the wheel scrolls"
            key: "scroll"
            low: 0.25
            high: 4
        }

        Entry {
            width: root.width
            card: true
            icon: "near_me"
            title: "Mouse pointer"
            detail: "Size of the pointer"
            onClicked: Panels.settings("access")

            Icon {
                name: "chevron_right"
                size: 16
            }
        }
    }

    Entry {
        visible: Theme.mac && root.sub === "Touchpad" && !root.mouse.touchpad
        width: root.width
        card: true
        icon: "touch_app"
        title: "No touchpad detected"
        interactive: false
        Button { text: "Refresh"; onClicked: read.running = true }
    }

    Column {
        width: root.width
        spacing: Theme.fluent ? 3 : 6
        visible: root.sub === "Touchpad" && (!Theme.mac || root.mouse.touchpad)

        Toggle {
            icon: "touch_app"
            title: "Touchpad"
            key: "pad"
        }

        Level {
            icon: "speed"
            title: "Cursor speed"
            key: "padspeed"
        }

        Label {
            topPadding: 14
            bottomPadding: 4
            text: "Gestures & interaction"
            font.weight: Font.DemiBold
        }

        Toggle {
            icon: "ads_click"
            title: "Tap with a single finger to single-click"
            key: "tap"
        }

        Toggle {
            icon: "swap_vert"
            title: "Natural scrolling"
            detail: "Content moves with your fingers, like on a phone"
            key: "natural"
        }

        Toggle {
            icon: "keyboard"
            title: "Ignore the touchpad while typing"
            key: "dwt"
        }

        Entry {
            width: root.width
            card: true
            icon: "swipe"
            title: "Three- and four-finger gestures"
            detail: Theme.mac ? "Swipe sideways with three fingers to switch spaces, up for Control Center or down to close. Swipe up with four fingers for Spotlight." : "Swipe left or right to switch desktops, up for widgets, four fingers up for Start"
            interactive: false
        }
    }

    Column {
        width: root.width
        spacing: Theme.fluent ? 3 : 6
        visible: root.sub === "Printers & scanners"

        Entry {
            width: root.width
            card: true
            icon: "print"
            title: "Add a printer or scanner"
            interactive: false

            Button {
                text: "Add device"
                active: true
                onClicked: root.act("add")
            }
        }

        Label {
            visible: root.printers.length === 0
            leftPadding: 4
            topPadding: 6
            text: "No printers have been added"
            color: Theme.c.onSurfaceVariant
        }

        Repeater {
            model: root.printers

            Entry {
                id: device

                required property var modelData

                width: root.width
                card: true
                icon: "print"
                title: modelData.name
                detail: (modelData.default ? "Default, " : "") + modelData.state + (modelData.jobs > 0 ? ", " + modelData.jobs + " in queue" : "")
                interactive: false

                Row {
                    spacing: 4

                    Button {
                        visible: !device.modelData.default
                        text: "Set as default"
                        onClicked: root.act("default", device.modelData.name)
                    }

                    Button {
                        text: "Print test page"
                        onClicked: root.act("test", device.modelData.name)
                    }

                    Button {
                        visible: device.modelData.jobs > 0
                        text: "Cancel all"
                        onClicked: root.act("cancel", device.modelData.name)
                    }
                }
            }
        }

        Label {
            topPadding: 14
            bottomPadding: 4
            text: "Related settings"
            font.weight: Font.DemiBold
        }

        Entry {
            width: root.width
            card: true
            icon: "settings"
            title: "Print server properties"
            onClicked: root.act("add")

            Icon {
                name: "open_in_new"
                size: 16
            }
        }
    }
}
