import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "audio"

    content: FocusScope {
        focus: true

        Panel {
            id: panel

            readonly property var nodes: Pipewire.nodes.values.filter(n => n.audio)
            readonly property var outputs: nodes.filter(n => n.isSink && !n.isStream)
            readonly property var inputs: nodes.filter(n => !n.isSink && !n.isStream)
            readonly property var apps: nodes.filter(n => n.isStream && n.isSink)

            function label(node) {
                return node.description || node.nickname || node.name;
            }

            function app(node) {
                const p = node.properties;
                return p["application.name"] || p["media.name"] || node.name;
            }

            anchors.right: parent.right
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: Theme.fluent ? 360 : Theme.mac ? Math.min(376, parent.width) : 420
            height: Math.min(parent.height - (Theme.mac ? 84 : 0), column.implicitHeight + Theme.size.pad * 2)
            focus: true

            PwObjectTracker {
                objects: panel.apps
            }

            Flickable {
                anchors.fill: parent
                anchors.margins: Theme.size.pad
                contentHeight: column.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: column

                    width: parent.width
                    spacing: 4

                    Header {
                        width: parent.width
                        title: "Sound"
                        back: "dashboard"
                        detail: Audio.sink ? panel.label(Audio.sink) : "No output"

                        Button {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: Audio.ready
                            icon: Audio.icon
                            active: !Audio.muted
                            onClicked: Audio.toggleMute()
                        }
                    }

                    Slider {
                        visible: Audio.ready
                        width: parent.width
                        icon: Audio.icon
                        value: Audio.muted ? 0 : Audio.volume
                        onMoved: v => Audio.setVolume(v)
                    }

                    Label {
                        visible: panel.outputs.length > 0
                        text: "Output"
                        topPadding: 10
                        leftPadding: 6
                        color: Theme.c.primary
                        font.pixelSize: Theme.font.small
                        font.weight: Font.DemiBold
                    }

                    Repeater {
                        model: panel.outputs

                        Entry {
                            required property var modelData

                            width: column.width
                            icon: modelData.properties["device.form-factor"] === "headphone" || modelData.properties["device.form-factor"] === "headset" ? "headphones" : "speaker"
                            title: panel.label(modelData)
                            highlight: modelData === Audio.sink
                            onClicked: Pipewire.preferredDefaultAudioSink = modelData
                        }
                    }

                    Label {
                        visible: Theme.mac || panel.inputs.length > 0
                        text: Theme.mac && !panel.inputs.length ? "No input devices" : "Input"
                        topPadding: 10
                        leftPadding: 6
                        color: Theme.c.primary
                        font.pixelSize: Theme.font.small
                        font.weight: Font.DemiBold
                    }

                    Repeater {
                        model: panel.inputs

                        Entry {
                            required property var modelData

                            width: column.width
                            icon: "mic"
                            title: panel.label(modelData)
                            highlight: modelData === Audio.source
                            onClicked: Pipewire.preferredDefaultAudioSource = modelData
                        }
                    }

                    Label {
                        visible: panel.apps.length > 0
                        text: "Apps"
                        topPadding: 10
                        leftPadding: 6
                        color: Theme.c.primary
                        font.pixelSize: Theme.font.small
                        font.weight: Font.DemiBold
                    }

                    Repeater {
                        model: panel.apps

                        Column {
                            id: stream

                            required property var modelData

                            width: column.width
                            spacing: 4
                            bottomPadding: 6

                            Label {
                                width: parent.width
                                leftPadding: 6
                                text: panel.app(stream.modelData)
                                color: Theme.c.onSurfaceVariant
                                font.pixelSize: Theme.font.small
                            }

                            Slider {
                                width: parent.width
                                icon: stream.modelData.audio?.muted ? "volume_off" : "graphic_eq"
                                value: stream.modelData.audio?.muted ? 0 : stream.modelData.audio?.volume ?? 0
                                onMoved: v => {
                                    if (!stream.modelData.audio)
                                        return;
                                    stream.modelData.audio.muted = false;
                                    stream.modelData.audio.volume = v;
                                }
                            }
                        }
                    }

                    Button {
                        visible: Theme.mac || Theme.fluent
                        text: Theme.mac ? "Sound Settings…" : "More sound settings"
                        onClicked: Panels.settings("sound")
                    }
                }
            }
        }
    }
}
