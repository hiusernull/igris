import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property var clock: ({
            zone: "",
            sync: true
        })
    readonly property bool clockKnown: !!clock.zone && typeof clock.sync === "boolean"
    property var zones: []
    property var layouts: ({
            active: "",
            all: []
        })
    readonly property var active: layouts.active ? layouts.active.split(",") : []
    readonly property var spare: layouts.all.filter(l => !active.includes(l[0]))

    property date now: new Date()

    function name(code) {
        return layouts.all.find(l => l[0] === code)?.[1] ?? code;
    }

    function run(command) {
        write.command = command;
        write.running = true;
    }

    spacing: Theme.fluent ? 3 : 6
    Component.onCompleted: {
        readClock.running = true;
        readZones.running = true;
        readLayouts.running = true;
    }

    Timer {
        running: root.visible
        repeat: true
        interval: 1000
        onTriggered: root.now = new Date()
    }

    Process {
        id: readClock

        command: ["igris", "clock"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.clock = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Process {
        id: readZones

        command: ["igris", "clock", "zones"]
        stdout: StdioCollector {
            onStreamFinished: root.zones = text.split("\n").filter(z => z)
        }
    }

    Process {
        id: readLayouts

        command: ["igris", "layouts"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.layouts = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Process {
        id: write

        onExited: {
            readClock.running = true;
            readLayouts.running = true;
            Keyboard.refresh();
        }
    }

    Rectangle {
        width: root.width
        height: 96
        radius: Theme.size.radius
        color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
        border.width: 1
        border.color: Theme.stroke

        Column {
            x: 20
            anchors.verticalCenter: parent.verticalCenter

            Label {
                text: Qt.formatTime(root.now, Settings.clock24 ? "HH:mm" : "h:mm AP")
                font.pixelSize: 34
                font.weight: Font.DemiBold
            }

            Label {
                width: Theme.mac ? root.width - 40 : implicitWidth
                text: Qt.formatDate(root.now, "dddd, MMMM d, yyyy") + (Theme.mac && !root.clock.zone ? "" : "  ·  " + root.clock.zone)
                color: Theme.c.onSurfaceVariant
            }
        }
    }

    Label {
        topPadding: 8
        bottomPadding: 4
        text: "Date & time"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        interactive: !Theme.mac && syncTime.visible && syncTime.enabled
        icon: "autorenew"
        title: "Set time automatically"
        detail: root.clockKnown ? "" : "Internet time unavailable"
        onClicked: syncTime.toggled(!syncTime.checked)

        Switch {
            id: syncTime
            enabled: root.clockKnown && !write.running
            opacity: enabled ? 1 : 0.5
            checked: root.clockKnown && root.clock.sync
            onToggled: value => root.run(["igris", "clock", "sync", value ? "on" : "off"])
        }
    }

    Entry {
        width: root.width
        card: true
        interactive: !Theme.mac && zoneMenu.visible && zoneMenu.enabled
        icon: "public"
        title: "Time zone"
        onClicked: zoneMenu.showMenu()

        Choice {
            id: zoneMenu
            implicitWidth: 260
            options: root.zones
            current: root.zones.indexOf(root.clock.zone)
            placeholder: root.clock.zone || "Choose a time zone"
            onPicked: index => root.run(["igris", "clock", "zone", root.zones[index]])
        }
    }

    Label {
        topPadding: 8
        bottomPadding: 4
        text: "Keyboard"
        font.weight: Font.DemiBold
    }

    Repeater {
        model: root.active

        Entry {
            id: board

            required property string modelData
            required property int index

            width: root.width
            card: true
            interactive: false
            icon: "keyboard"
            title: root.name(modelData)
            detail: board.index === 0 ? "Default input · " + modelData.toUpperCase() : modelData.toUpperCase()

            Button {
                visible: board.index > 0
                text: "Make default"
                onClicked: {
                    const list = root.active.filter(c => c !== board.modelData);
                    root.run(["igris", "layouts", "set", [board.modelData].concat(list).join(",")]);
                }
            }

            Button {
                visible: root.active.length > 1
                text: "Remove"
                onClicked: root.run(["igris", "layouts", "set", root.active.filter(c => c !== board.modelData).join(",")])
            }
        }
    }

    Entry {
        width: root.width
        card: true
        interactive: !Theme.mac && keyboardMenu.visible && keyboardMenu.enabled
        icon: "add"
        title: "Add a keyboard"
        detail: Theme.mac ? "Use the input menu in the menu bar to switch keyboards." : "Switch between keyboards with the language button on the taskbar"
        onClicked: keyboardMenu.showMenu()

        Choice {
            id: keyboardMenu
            implicitWidth: 260
            options: root.spare.map(l => l[1])
            current: -1
            placeholder: "Choose a keyboard"
            onPicked: index => root.run(["igris", "layouts", "set", root.active.concat([root.spare[index][0]]).join(",")])
        }
    }

    Label {
        topPadding: 8
        bottomPadding: 4
        visible: !Theme.mac
        text: "Clock"
        font.weight: Font.DemiBold
    }
}
