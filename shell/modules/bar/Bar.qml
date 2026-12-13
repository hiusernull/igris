import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Bluetooth
import qs.theme
import qs.components
import qs.services

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property bool dock: Theme.layout === "dock"
    readonly property int size: dock ? Theme.size.bar + 4 : Theme.size.bar + Theme.size.gap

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
    implicitHeight: size
    exclusiveZone: size
    color: "transparent"
    WlrLayershell.namespace: "igris-bar"
    WlrLayershell.layer: WlrLayer.Top

    IdleInhibitor {
        window: root
        enabled: Display.awake && root.modelData === Quickshell.screens[0]
    }

    Component.onCompleted: Keyboard.users++
    Component.onDestruction: Keyboard.users--

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.c.surfaceContainer, 0.96)

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: Theme.bottom ? parent.top : undefined
            anchors.bottom: Theme.bottom ? undefined : parent.bottom
            height: 1
            color: Theme.alpha(Theme.c.outlineVariant, 0.7)
        }
    }

    Row {
        id: left

        anchors.left: parent.left
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        visible: root.width > 1000 && !root.dock
        Component.onCompleted: {
            Stats.users++;
            Weather.refresh();
        }
        Component.onDestruction: Stats.users--

        Slot {
            id: weatherSlot

            boxed: true
            visible: Settings.weather && Weather.ready
            open: Panels.open === "weather"
            onClicked: root.toggleAt("weather", weatherSlot)

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: Weather.icon
                    size: 26
                    fill: 1
                    color: Theme.c.tertiary
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter

                    Label {
                        text: Weather.temperature + "°C"
                        font.weight: Font.DemiBold
                    }

                    Label {
                        text: Weather.condition
                        font.pixelSize: Theme.font.small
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

                boxed: true
                visible: modelData.kind !== "temp" || Stats.temperature > 0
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

    Row {
        anchors.centerIn: root.dock ? undefined : parent
        anchors.left: root.dock ? parent.left : undefined
        anchors.leftMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Slot {
            open: Panels.open === "launcher"
            onClicked: root.toggle("launcher")

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                text: "cloud"
                size: 26
                fill: 1
                color: Theme.c.primary
            }
        }

        Slot {
            visible: !root.dock
            onClicked: Panels.search("")
            pad: 12

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 8

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "search"
                    size: 20
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    visible: root.width > 1300
                    text: "Search"
                    color: Theme.c.onSurfaceVariant
                    rightPadding: 40
                }
            }
        }

        Slot {
            pad: 8

            Workspaces {
                anchors.verticalCenter: parent.verticalCenter
                screen: root.modelData
            }
        }

        Tasks {
            visible: !root.dock
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Status {
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2
        window: root
    }
}
