import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Bluetooth
import Quickshell.I3
import qs.theme
import qs.components
import qs.services

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property bool dock: Theme.layout === "dock"
    readonly property int size: Theme.fluent ? Theme.size.bar : dock ? Theme.size.bar + 4 : Theme.size.bar + Theme.size.gap

    function toggle(name) {
        Panels.toggle(name);
    }

    function toggleAt(name, item) {
        Panels.at = item.mapToItem(null, 0, 0).x;
        Panels.toggle(name);
    }

    screen: modelData
    anchors {
        top: !Theme.bottom
        bottom: Theme.bottom
        left: true
        right: true
    }
    readonly property bool tucked: Settings.taskbarHide && Theme.fluent && !hover.hovered && Panels.open === "" && !linger.running
    implicitHeight: size
    exclusiveZone: size
    exclusionMode: Settings.taskbarHide && Theme.fluent ? ExclusionMode.Ignore : ExclusionMode.Normal
    mask: Region {
        item: body
    }
    color: "transparent"
    WlrLayershell.namespace: "igris-bar"
    WlrLayershell.layer: WlrLayer.Top

    IdleInhibitor {
        window: root
        enabled: Display.awake && root.modelData === Quickshell.screens[0]
    }

    Component.onCompleted: Keyboard.users++
    Component.onDestruction: Keyboard.users--

    HoverHandler {
        id: hover

        onHoveredChanged: if (!hovered)
            linger.restart()
    }

    Timer {
        id: linger

        interval: 600
    }

    Connections {
        target: Panels

        function onOpenChanged() {
            if (Panels.open === "")
                linger.restart();
        }
    }

    Item {
        id: body

        width: parent.width
        height: parent.height
        y: root.tucked ? (Theme.bottom ? root.size - 2 : 2 - root.size) : 0

        Behavior on y {
            NumberAnimation {
                duration: 160
                easing.type: Easing.OutCubic
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Settings.accentBars && Theme.fluent ? Theme.alpha(Theme.tinted, 0.96) : Theme.fluent ? Theme.alpha(Theme.c.surface, Settings.transparency ? 0.89 : 1) : Theme.alpha(Theme.c.surfaceContainer, 0.96)

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: Theme.bottom ? parent.top : undefined
                anchors.bottom: Theme.bottom ? undefined : parent.bottom
                height: 1
                color: Theme.alpha(Theme.c.outlineVariant, Theme.fluent ? 0.35 : 0.7)
            }
        }

        Row {
            id: left

            readonly property bool monitoring: visible && Settings.meters
            property bool subscribed: false

            function sync() {
                if (monitoring !== subscribed) {
                    subscribed = monitoring;
                    Stats.users += subscribed ? 1 : -1;
                }
            }

            x: main.start ? main.x + main.width + 8 : 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4
            visible: !root.dock && x + implicitWidth + 8 <= (main.start ? status.x : main.x)
            onMonitoringChanged: sync()
            Component.onCompleted: {
                sync();
                Weather.refresh();
            }
            Component.onDestruction: if (subscribed)
                Stats.users--

            Slot {
                id: weatherSlot

                boxed: !Theme.fluent
                visible: Settings.weather && (Weather.ready || Theme.fluent)
                open: Panels.open === "weather"
                onClicked: root.toggleAt("weather", weatherSlot)

                Row {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: Weather.ready ? Weather.icon : "widgets"
                        size: Theme.fluent ? 24 : 26
                        fill: 1
                        color: Weather.ready ? Theme.c.tertiary : Theme.c.primary
                    }

                    Column {
                        visible: Weather.ready && !Settings.taskbarLeft && root.width > 960
                        anchors.verticalCenter: parent.verticalCenter

                        Label {
                            text: Weather.temperature + "°C"
                            font.weight: Theme.fluent ? Font.Normal : Font.DemiBold
                            font.pixelSize: Theme.fluent ? 12 : Theme.font.body
                        }

                        Label {
                            width: Math.min(implicitWidth, 124)
                            elide: Text.ElideRight
                            text: Weather.condition
                            font.pixelSize: Theme.fluent ? 12 : Theme.font.small
                            color: Theme.c.onSurfaceVariant
                        }
                    }
                }
            }

            Repeater {
                model: [
                    {
                        kind: "cpu",
                        icon: "speed",
                        name: "CPU"
                    },
                    {
                        kind: "memory",
                        icon: "memory_alt",
                        name: "RAM"
                    },
                    {
                        kind: "temp",
                        icon: "thermostat",
                        name: "TEMP"
                    }
                ]

                Slot {
                    id: meterSlot

                    required property var modelData

                    boxed: !Theme.fluent
                    visible: Settings.meters && (modelData.kind !== "temp" || Stats.temperature > 0)
                    open: Panels.open === modelData.kind
                    onClicked: root.toggleAt(modelData.kind, meterSlot)

                    Meter {
                        icon: meterSlot.modelData.icon
                        name: meterSlot.modelData.name
                        value: meterSlot.modelData.kind === "cpu" ? Stats.cpu : meterSlot.modelData.kind === "memory" ? Stats.memory : Stats.temperature / 100
                        reading: meterSlot.modelData.kind === "temp" ? Math.round(Stats.temperature) + "°" : Math.round(value * 100) + "%"
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            z: -1
            acceptedButtons: Qt.RightButton
            onClicked: mouse => {
                Panels.target = "taskbar";
                Panels.at = mouse.x;
                Panels.toggle("winx");
            }
        }

        Row {
            id: main

            readonly property bool start: root.dock || Settings.taskbarLeft
            readonly property int room: Math.max(0, status.x - 16)

            x: start ? 6 : Math.max(6, Math.min(Math.round((parent.width - width) / 2), status.x - width - 8))
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Slot {
                anchors.verticalCenter: parent.verticalCenter
                open: Panels.open === "launcher" && !Panels.searchActive
                marked: !Theme.fluent
                onClicked: Panels.start()
                onRightClicked: {
                    Panels.target = null;
                    Panels.at = mapToItem(null, 0, 0).x;
                    Panels.toggle("winx");
                }

                Icon {
                    visible: !Theme.fluent
                    anchors.verticalCenter: parent.verticalCenter
                    name: "cloud"
                    size: 26
                    fill: 1
                    color: Theme.c.primary
                }

                Grid {
                    visible: Theme.fluent
                    anchors.verticalCenter: parent.verticalCenter
                    columns: 2
                    spacing: 1

                    Repeater {
                        model: 4

                        Rectangle {
                            required property int index

                            width: 11
                            height: 11
                            radius: 0.7
                            color: Qt.lighter(Theme.mode === "dark" ? "#35a8f0" : "#0a7cd6", 1 + (index % 2) * 0.12 - Math.floor(index / 2) * 0.06)
                        }
                    }
                }
            }

            Slot {
                visible: !root.dock && Settings.taskbarSearch > 0
                onClicked: Theme.fluent ? Panels.seek() : Panels.search("")
                id: searchSlot
                anchors.verticalCenter: parent.verticalCenter

                open: Panels.open === "launcher" && Panels.searchActive
                marked: false

                readonly property bool pill: Theme.fluent && Settings.taskbarSearch === 2 && main.room > tasks.implicitWidth + 440

                pad: Settings.taskbarSearch === 2 ? 12 : 10
                color: pill ? "transparent" : open ? Theme.alpha(Theme.c.onSurface, 0.12) : hovered ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

                Rectangle {
                    visible: searchSlot.pill
                    x: -8
                    anchors.verticalCenter: parent.verticalCenter
                    width: searchRow.width + 16
                    height: Settings.taskbarSmall ? 26 : 32
                    radius: height / 2
                    color: Theme.mode === "dark" ? Theme.alpha(Theme.c.onSurface, searchSlot.hovered ? 0.12 : 0.08) : Theme.alpha("#ffffff", searchSlot.hovered ? 0.95 : 0.75)
                    border.width: 1
                    border.color: Theme.alpha(Theme.c.onSurface, 0.1)
                }

                Row {
                    id: searchRow

                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: "search"
                        size: searchSlot.pill ? 17 : 21
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: Theme.fluent ? searchSlot.pill : root.width > 1300 && Settings.taskbarSearch === 2
                        text: "Search"
                        color: Theme.c.onSurfaceVariant
                        rightPadding: searchSlot.pill ? 114 : 40
                    }
                }
            }

            Slot {
                id: viewSlot
                anchors.verticalCenter: parent.verticalCenter

                visible: Settings.taskbarView
                pad: 10
                open: Panels.open === "taskview"
                onClicked: root.toggle("taskview")

                Item {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 22
                    height: 20

                    Rectangle {
                        x: 0
                        y: 5
                        width: 15
                        height: 15
                        radius: 3
                        color: Theme.mode === "light" ? "#484b50" : "#f4f4f5"
                    }

                    Rectangle {
                        x: 6
                        y: 0
                        width: 15
                        height: 15
                        radius: 3
                        color: Theme.mode === "light" ? "#f9fafb" : "#73777f"
                        border.width: 1
                        border.color: Theme.stroke
                    }
                }

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => I3.dispatch(event.angleDelta.y > 0 ? "workspace prev_on_output" : "workspace next_on_output")
                }
            }

            Repeater {
                model: Theme.fluent ? Object.keys(Panels.minimized) : []

                Slot {
                    required property string modelData

                    anchors.verticalCenter: parent.verticalCenter
                    onClicked: Panels.toggle(modelData)

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: modelData === "preferences" ? "settings" : "monitoring"
                        size: 22
                        color: Theme.c.primary
                    }

                    Rectangle {
                        x: 8
                        y: parent.height - 4
                        width: 6
                        height: 3
                        radius: 2
                        color: Theme.alpha(Theme.c.onSurface, 0.5)
                    }
                }
            }

            Flickable {
                visible: !root.dock && tasks.implicitWidth > 0
                anchors.verticalCenter: parent.verticalCenter
                width: Math.max(0, Math.min(tasks.implicitWidth, main.room - x))
                height: root.size
                contentWidth: tasks.implicitWidth
                contentHeight: height
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                flickableDirection: Flickable.HorizontalFlick

                Taskbar {
                    id: tasks

                    anchors.verticalCenter: parent.verticalCenter
                    window: root
                }

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: event => parent.contentX = Math.max(0, Math.min(parent.contentWidth - parent.width, parent.contentX - Math.sign(event.angleDelta.y) * 44))
                }
            }
        }

        Rectangle {
            id: desktop

            anchors.right: parent.right
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: Settings.taskbarCorner ? 8 : 0
            visible: Settings.taskbarCorner
            color: peekDesk.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

            Rectangle {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: parent.height * 0.4
                color: Theme.stroke
            }

            MouseArea {
                id: peekDesk

                property string back: ""

                anchors.fill: parent
                hoverEnabled: true
                onClicked: {
                    if (back !== "" && I3.focusedWorkspace?.name === "desktop") {
                        I3.dispatch(`workspace ${back}`);
                        back = "";
                    } else {
                        back = I3.focusedWorkspace?.name ?? "";
                        I3.dispatch("workspace desktop");
                    }
                }
            }
        }

        Status {
            id: status

            anchors.right: desktop.left
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            spacing: 2
            window: root
        }
    }
}
