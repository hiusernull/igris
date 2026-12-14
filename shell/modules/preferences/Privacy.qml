import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property var usage: ({
            camera: [],
            microphone: []
        })

    spacing: Theme.fluent ? 3 : 6

    Timer {
        running: root.visible
        repeat: true
        triggeredOnStart: true
        interval: 3000
        onTriggered: read.running = true
    }

    Process {
        id: read

        command: ["igris", "privacy"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.usage = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Label {
        bottomPadding: 4
        text: "App permissions"
        font.weight: Font.DemiBold
    }

    Repeater {
        model: [["camera", "Camera", "videocam"], ["microphone", "Microphone", "mic"]]

        Column {
            id: group

            required property var modelData
            readonly property var apps: root.usage[modelData[0]] ?? []

            width: root.width
            spacing: 2

            Entry {
                width: parent.width
                card: true
                interactive: !Theme.mac && mic.visible && mic.enabled
                icon: group.modelData[2]
                title: group.modelData[1]
                detail: group.apps.length > 0 ? "In use by " + group.apps.join(", ") : "Not in use right now"
                onClicked: mic.toggled(!mic.checked)

                Switch {
                    id: mic
                    visible: group.modelData[0] === "microphone"
                    enabled: !!Audio.source?.ready
                    opacity: enabled ? 1 : 0.4
                    checked: !Audio.micMuted
                    onToggled: Audio.toggleMic()
                }
            }

            Repeater {
                model: group.apps

                Rectangle {
                    required property string modelData

                    width: group.width
                    height: 44
                    radius: Theme.size.control
                    color: Theme.alpha(Theme.c.onSurface, 0.03)

                    Rectangle {
                        id: dot

                        x: 56
                        anchors.verticalCenter: parent.verticalCenter
                        width: 8
                        height: 8
                        radius: 4
                        color: "#f7630c"
                    }

                    Label {
                        anchors.left: dot.right
                        anchors.leftMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: parent.modelData
                    }

                    Label {
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Currently in use"
                        color: Theme.c.onSurfaceVariant
                    }
                }
            }
        }
    }

    Entry {
        width: root.width
        card: true
        interactive: false
        icon: "location_on"
        title: "Location"
        detail: "No location service is installed"
    }

    Label {
        topPadding: 8
        bottomPadding: 4
        text: "Security"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        icon: "lock"
        title: "Lock screen"
        detail: "Lock after " + Settings.lockMinutes + " minutes and when the device sleeps"
        onClicked: Panels.settings("power")

        Icon {
            name: "chevron_right"
            size: 16
        }
    }

    Entry {
        width: root.width
        card: true
        interactive: false
        icon: "content_paste"
        title: "Clipboard history"
        detail: "Clear everything copied so far"

        Button {
            text: "Clear"
            onClicked: Clips.wipe()
        }
    }
}
