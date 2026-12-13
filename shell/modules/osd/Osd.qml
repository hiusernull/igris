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
            screen: Quickshell.screens.find(s => s.name === I3.focusedMonitor?.name) ?? Quickshell.screens[0]
            anchors.bottom: true
            margins.bottom: 64
            implicitWidth: 300
            implicitHeight: 56
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "igris-osd"
            mask: Region {}

            Island {
                anchors.fill: parent
                radius: Theme.size.round
                color: Theme.c.surfaceContainerHigh

                Row {
                    anchors.centerIn: parent
                    spacing: 10
                    visible: root.kind === "mic"

                    Icon {
                        anchors.verticalCenter: parent.verticalCenter
                        text: Audio.micMuted ? "mic_off" : "mic"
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
                    value: root.kind === "audio" ? (Audio.muted ? 0 : Audio.volume) : Brightness.value
                }

                Label {
                    visible: root.kind !== "mic"
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: Math.round((root.kind === "audio" ? Audio.volume : Brightness.value) * 100)
                    font.family: Theme.font.mono
                    font.weight: Font.Medium
                }
            }
        }
    }
}
