import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services

Scope {
    id: root

    property string kind: "audio"
    property bool shown: false

    function show(type) {
        kind = type;
        shown = true;
        hide.restart();
    }

    Connections {
        target: Audio

        function onChanged() {
            root.show("audio");
        }

        function onMicToggled() {
            root.show("mic");
        }
    }

    Connections {
        target: Brightness

        function onChanged() {
            root.show("brightness");
        }
    }

    Timer {
        id: hide

        interval: 1400
        onTriggered: root.shown = false
    }

    LazyLoader {
        active: root.shown

        PanelWindow {
            screen: Quickshell.screens.find(s => s.name === (root.kind === "brightness" ? Brightness.last : I3.focusedMonitor?.name)) ?? Quickshell.screens[0]
            anchors.bottom: true
            margins.bottom: Theme.fluent ? (Theme.bottom ? Theme.size.bar + 16 : 24) : 64
            implicitWidth: Theme.fluent ? 216 : 300
            implicitHeight: Theme.fluent ? 64 : 56
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "igris-osd"
            mask: Region {}

            Rectangle {
                visible: Theme.fluent
                anchors.fill: parent
                anchors.margins: 8
                radius: Theme.size.overlay
                color: Theme.acrylic
                border.width: 1
                border.color: Theme.stroke

                Shade {
                    radius: parent.radius
                    depth: 8
                }

                Icon {
                    id: glyph

                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    name: root.kind === "mic" ? (Audio.micMuted ? "mic_off" : "mic") : root.kind === "audio" ? Audio.icon : "brightness_6"
                    size: 18
                }

                Rectangle {
                    id: track

                    readonly property real level: root.kind === "mic" ? (Audio.micMuted ? 0 : 1) : root.kind === "audio" ? (Audio.muted ? 0 : Audio.volume) : Brightness.level(Brightness.last)

                    anchors.left: glyph.right
                    anchors.leftMargin: 14
                    anchors.right: number.left
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    height: 4
                    radius: 2
                    color: Theme.alpha(Theme.c.onSurface, 0.3)

                    Rectangle {
                        width: parent.width * Math.max(0, Math.min(1, track.level))
                        height: parent.height
                        radius: 2
                        color: Theme.c.primary

                        Behavior on width {
                            NumberAnimation {
                                duration: 90
                            }
                        }
                    }
                }

                Label {
                    id: number

                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    width: 24
                    horizontalAlignment: Text.AlignRight
                    text: root.kind === "mic" ? "" : Math.round((root.kind === "audio" ? Audio.volume : Brightness.level(Brightness.last)) * 100)
                }
            }

            Island {
                visible: !Theme.fluent
                anchors.fill: parent
                radius: Theme.size.round
                color: Theme.c.surfaceContainerHigh

                Row {
                    anchors.centerIn: parent
                    spacing: 10
                    visible: root.kind === "mic"

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        name: Audio.micMuted ? "mic_off" : "mic"
                        size: 22
                        fill: 1
                        color: Audio.micMuted ? Theme.c.error : Theme.c.primary
                    }

                    Label {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Audio.micMuted ? "Microphone muted" : "Microphone on"
                        font.weight: Font.Medium
                    }
                }

                Slider {
                    visible: root.kind !== "mic"
                    anchors.fill: parent
                    anchors.margins: 10
                    anchors.rightMargin: 56
                    icon: root.kind === "audio" ? Audio.icon : "brightness_6"
                    value: root.kind === "audio" ? (Audio.muted ? 0 : Audio.volume) : Brightness.level(Brightness.last)
                }

                Label {
                    visible: root.kind !== "mic"
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round((root.kind === "audio" ? Audio.volume : Brightness.level(Brightness.last)) * 100)
                    font.family: Theme.font.mono
                    font.weight: Font.Medium
                }
            }
        }
    }
}
