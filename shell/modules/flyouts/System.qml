import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Overlay {
    id: root

    property string kind: "cpu"
    readonly property var info: ({
            cpu: {
                title: "Processor",
                icon: "speed",
                value: Math.round(Stats.cpu * 100) + "%",
                detail: "Usage over the last minute",
                history: Stats.cpuHistory,
            },
            memory: {
                title: "Memory",
                icon: "memory_alt",
                value: Math.round(Stats.memory * 100) + "%",
                detail: (Stats.memoryUsed / 1073741824).toFixed(1) + " of " + (Stats.memoryTotal / 1073741824).toFixed(1) + " GB in use",
                history: Stats.memoryHistory,
            },
            temp: {
                title: "Temperature",
                icon: "thermostat",
                value: Math.round(Stats.temperature) + "°C",
                detail: "Hottest sensors",
                history: Stats.temperatureHistory
            }
        })[kind]
    property var rows: []

    name: kind

    content: FocusScope {
        focus: true
        Component.onCompleted: {
            Stats.watchers++;
            probe.running = true;
        }
        Component.onDestruction: Stats.watchers--

        Timer {
            interval: 3000
            running: true
            repeat: true
            onTriggered: probe.running = true
        }

        Process {
            id: probe

            command: root.kind === "temp" ? ["igris", "sensors"] : ["igris", "top", root.kind]
            stdout: StdioCollector {
                onStreamFinished: root.rows = text.split("\n").filter(l => l.includes("\t")).map(l => l.split("\t"))
            }
        }

        Panel {
            x: Math.max(0, Math.min(parent.width - width, Panels.at - Theme.size.gap))
            anchors.bottom: Settings.bottom ? parent.bottom : undefined
            width: 320
            height: column.implicitHeight + Theme.size.pad * 2

            Column {
                id: column

                anchors.fill: parent
                anchors.margins: Theme.size.pad
                spacing: 10

                Row {
                    spacing: 10

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.info.icon
                        size: 28
                        color: Theme.c.primary
                    }

                    Column {
                        anchors.verticalCenter: parent.verticalCenter

                        Label {
                            text: root.info.title
                            font.weight: Font.DemiBold
                        }

                        Label {
                            text: root.info.detail
                            font.pixelSize: Theme.font.small
                            color: Theme.c.onSurfaceVariant
                        }
                    }
                }

                Label {
                    text: root.info.value
                    font.pixelSize: 34
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    width: parent.width
                    height: 80
                    radius: 8
                    color: Theme.alpha(Theme.c.onSurface, 0.04)
                    clip: true

                    Spark {
                        anchors.fill: parent
                        anchors.topMargin: 6
                        values: root.info.history
                    }
                }

                Label {
                    text: root.kind === "temp" ? "Sensors" : "Top apps"
                    font.weight: Font.DemiBold
                    topPadding: 4
                }

                Repeater {
                    model: root.rows

                    Item {
                        required property var modelData

                        width: column.width
                        height: 24

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 80
                            text: modelData[0]
                            elide: Text.ElideRight
                        }

                        Label {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.kind === "temp" ? modelData[1] + "°C" : root.kind === "cpu" ? modelData[1] + "%" : (Number(modelData[2]) / 1024).toFixed(0) + " MB"
                            font.family: Theme.font.mono
                            color: Theme.c.onSurfaceVariant
                        }
                    }
                }

                Button {
                    text: "Open btop"
                    icon: "monitoring"
                    onClicked: {
                        Quickshell.execDetached(["footclient", "btop"]);
                        Panels.close();
                    }
                }
            }
        }
    }
}
