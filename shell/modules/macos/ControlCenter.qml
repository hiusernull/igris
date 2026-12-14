import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.components
import qs.services
import qs.theme

Overlay {
    name: "dashboard"
    when: !Mac.liquid

    content: FocusScope {
        focus: true

        Glass {
            id: center

            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property real half: (stack.width - stack.spacing) / 2
            readonly property color tile: dark ? "#80ffffff" : "#b9ffffff"
            readonly property color ink: Theme.c.onSurface
            anchors.right: parent.right
            anchors.rightMargin: 5
            width: Math.min(parent.width - 5, 342)
            height: Math.min(parent.height, stack.implicitHeight + 24)
            tint: dark ? 0.91 : 0.9
            radius: 35

            component Card: Rectangle {
                radius: 24
                color: center.dark ? "#26ffffff" : "#aaffffff"
                border.color: center.dark ? "#26ffffff" : "#80ffffff"
            }

            component Toggle: Item {
                id: toggle

                required property string glyph
                required property string label
                required property bool selected
                property string detail: ""
                property string panel: ""
                property bool available: true
                property color accent: "#0088ff"
                signal change()

                width: parent.width
                height: 45

                MouseArea {
                    anchors.fill: parent
                    onClicked: {
                        if (toggle.panel)
                            Panels.toggle(toggle.panel);
                        else if (toggle.available)
                            toggle.change();
                    }
                }

                Rectangle {
                    x: 9
                    anchors.verticalCenter: parent.verticalCenter
                    width: 34
                    height: 34
                    radius: width / 2
                    color: toggle.selected ? toggle.accent : Theme.alpha(center.ink, hit.containsMouse ? 0.18 : 0.095)

                    Icon {
                        anchors.centerIn: parent
                        name: toggle.glyph
                        size: 20
                        fill: 1
                        color: toggle.selected ? "white" : center.ink
                    }

                    MouseArea {
                        id: hit
                        anchors.fill: parent
                        enabled: toggle.available
                        hoverEnabled: true
                        onClicked: toggle.change()
                    }
                }

                Column {
                    x: 50
                    width: parent.width - x - 5
                    anchors.verticalCenter: parent.verticalCenter
                    Label {
                        text: toggle.label
                        font.weight: Font.DemiBold
                        width: parent.width
                    }
                    Label {
                        text: toggle.detail
                        visible: !!text
                        textFormat: Text.PlainText
                        width: parent.width
                        font.pixelSize: Theme.font.small
                        opacity: 0.67
                    }
                }
            }

            component Level: Card {
                id: level

                required property bool audio
                readonly property bool ready: audio ? Audio.ready : Brightness.available
                readonly property real value: audio ? Audio.muted ? 0 : Math.min(1, Audio.volume) : Brightness.value

                function adjust(percent) {
                    const n = Math.max(0, Math.min(1, percent));
                    if (audio)
                        Audio.setVolume(n);
                    else
                        Brightness.set(n);
                }

                width: stack.width
                height: 75
                Label {
                    x: 16
                    y: 9
                    text: level.audio ? "Sound" : "Display"
                    font.weight: Font.DemiBold
                }

                Button {
                    anchors.right: parent.right
                    anchors.rightMargin: 7
                    icon: "chevron_right"
                    onClicked: level.audio ? Panels.toggle("audio") : Panels.settings("display")
                }

                Rectangle {
                    id: rail
                    x: 12
                    y: 33
                    width: parent.width - 24
                    height: 30
                    radius: 15
                    color: center.dark ? "#66000000" : "#230f1931"

                    Rectangle {
                        visible: level.ready
                        height: parent.height
                        width: height + (parent.width - height) * level.value
                        radius: height / 2
                        color: "#ffffff"

                        Rectangle {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.height
                            height: width
                            radius: width / 2
                            color: "white"
                            border.color: "#22000000"
                        }
                    }

                    Icon {
                        x: 7
                        anchors.verticalCenter: parent.verticalCenter
                        name: level.audio ? Audio.icon : "light_mode"
                        size: 17
                        fill: 1
                        color: level.ready ? "#646673" : center.ink
                    }

                    Label {
                        visible: !level.ready
                        anchors.centerIn: parent
                        text: level.audio ? "No output device" : "Brightness unavailable"
                        font.pixelSize: Theme.font.small
                        opacity: 0.76
                    }

                    MouseArea {
                        anchors.fill: parent
                        enabled: level.ready
                        onPressed: mouse => level.adjust((mouse.x - 15) / Math.max(1, width - 30))
                        onPositionChanged: mouse => {
                            if (pressed)
                                level.adjust((mouse.x - 15) / Math.max(1, width - 30));
                        }
                        onWheel: event => level.adjust(level.value + Math.sign(event.angleDelta.y) * 0.05)
                    }
                }
            }

            Flickable {
                anchors.fill: parent
                anchors.margins: 12
                clip: true
                contentHeight: stack.implicitHeight
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: stack
                    width: center.width - 24
                    spacing: 9

                    Row {
                        spacing: stack.spacing
                        Card {
                            width: center.half
                            height: 153
                            Column {
                                y: 9
                                width: parent.width
                                Toggle {
                                    glyph: "wifi"
                                    label: "Wi-Fi"
                                    selected: Networking.wifiEnabled
                                    available: !!Net.wifi
                                    detail: available ? Net.label : "Unavailable"
                                    panel: "wifi"
                                    onChange: Net.toggleWifi()
                                }
                                Toggle {
                                    glyph: "bluetooth"
                                    label: "Bluetooth"
                                    available: !!center.adapter
                                    selected: center.adapter?.enabled ?? false
                                    detail: !available ? "Unavailable" : selected ? "On" : "Off"
                                    panel: "bluetooth"
                                    onChange: center.adapter.enabled = !selected
                                }
                                Toggle {
                                    glyph: "wb_twilight"
                                    label: "Night Light"
                                    selected: Settings.night
                                    detail: selected ? "On" : "Off"
                                    accent: "#fc8b19"
                                    onChange: Settings.night = !selected
                                }
                            }
                        }

                        Card {
                            width: center.half
                            height: 153
                            Rectangle {
                                x: 14
                                y: 13
                                width: 46
                                height: 46
                                radius: 11
                                gradient: Gradient {
                                    GradientStop { position: 0; color: "#ff6586" }
                                    GradientStop { position: 1; color: "#e91340" }
                                }
                                Icon {
                                    anchors.centerIn: parent
                                    name: "music_note"
                                    color: "white"
                                    fill: 1
                                    size: 35
                                }
                                Image {
                                    anchors.fill: parent
                                    source: Media.art
                                    sourceSize: Qt.size(92, 92)
                                    asynchronous: true
                                    fillMode: Image.PreserveAspectCrop
                                }
                            }
                            Button {
                                anchors.right: parent.right
                                anchors.rightMargin: 10
                                y: 12
                                icon: "speaker_group"
                                onClicked: Panels.toggle("audio")
                            }
                            Column {
                                x: 15
                                y: 69
                                width: parent.width - 26
                                Label {
                                    text: Media.player ? Media.title : "Not Playing"
                                    textFormat: Text.PlainText
                                    font.weight: Font.DemiBold
                                    width: parent.width
                                }
                                Label {
                                    text: Media.artist
                                    textFormat: Text.PlainText
                                    font.pixelSize: Theme.font.small
                                    opacity: 0.7
                                    width: parent.width
                                }
                            }
                            Row {
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 10
                                enabled: !!Media.player
                                opacity: enabled ? 1 : 0.52
                                spacing: 9
                                Button { icon: "skip_previous"; iconSize: 23; onClicked: Media.player?.previous() }
                                Button { icon: Media.live ? "pause" : "play_arrow"; iconSize: 28; onClicked: Media.player?.togglePlaying() }
                                Button { icon: "skip_next"; iconSize: 23; onClicked: Media.player?.next() }
                            }
                        }
                    }

                    Row {
                        spacing: stack.spacing
                        Card {
                            width: center.half
                            height: 57
                            radius: height / 2
                            Toggle {
                                anchors.verticalCenter: parent.verticalCenter
                                glyph: "bedtime"
                                label: "Focus"
                                detail: selected ? "Do Not Disturb" : ""
                                selected: Settings.dnd
                                accent: "#7254f9"
                                onChange: Settings.dnd = !selected
                            }
                        }
                        Repeater {
                            model: ["contrast", "coffee"]
                            Card {
                                id: circle
                                required property int index
                                required property string modelData
                                readonly property bool checked: index ? Display.awake : center.dark
                                width: (center.half - stack.spacing) / 2
                                height: 57
                                radius: height / 2
                                color: checked ? "#0879ee" : center.dark ? "#26ffffff" : center.tile
                                Icon {
                                    anchors.centerIn: parent
                                    name: circle.modelData
                                    color: circle.checked ? "white" : center.ink
                                    size: 25
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: {
                                        if (circle.index)
                                            Display.awake = !Display.awake;
                                        else
                                            Quickshell.execDetached(["igris", "mode"]);
                                    }
                                }
                            }
                        }
                    }

                    Level { audio: false }
                    Level { audio: true }

                    Item {
                        width: parent.width
                        height: 33
                        Button {
                            icon: "settings"
                            text: "System Settings…"
                            onClicked: Panels.toggle("preferences")
                        }
                        Row {
                            anchors.right: parent.right
                            anchors.rightMargin: 5
                            Button { icon: "lock"; onClicked: Panels.locked = true }
                            Button { icon: "power_settings_new"; onClicked: Panels.toggle("session") }
                        }
                    }
                }
            }
        }
    }
}
