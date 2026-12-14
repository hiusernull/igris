import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.components
import qs.services
import qs.theme

Overlay {
    name: "dashboard"

    content: FocusScope {
        focus: true

        Glass {
            id: center

            readonly property var adapter: Bluetooth.defaultAdapter
            readonly property real half: (width - 36) / 2
            readonly property color tile: dark ? "#27ffffff" : "#baffffff"

            anchors.right: parent.right
            width: Math.min(parent.width, 364)
            height: Math.min(parent.height, stack.implicitHeight + 26)
            tint: 0.82

            component Toggle: Rectangle {
                id: control
                required property string glyph
                required property string label
                required property bool selected
                property string detail: ""
                property string panel: ""
                property bool available: true
                signal toggle()

                width: center.half
                height: 58
                radius: 24
                color: action.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.15) : center.tile
                MouseArea {
                    id: action
                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: {
                        if (control.panel)
                            Panels.toggle(control.panel);
                        else if (control.available)
                            control.toggle();
                    }
                }

                Rectangle {
                    x: 10
                    y: 10
                    width: 38
                    height: 38
                    radius: 19
                    color: control.selected ? "#0879ed" : Theme.alpha(Theme.c.onSurface, 0.1)
                    Icon {
                        anchors.centerIn: parent
                        name: control.glyph
                        size: 21
                        fill: 1
                        color: control.selected ? "white" : Theme.c.onSurface
                    }
                    MouseArea {
                        anchors.fill: parent
                        enabled: control.available
                        onClicked: control.toggle()
                    }
                }

                Column {
                    x: 56
                    width: parent.width - x - (control.panel ? 20 : 6)
                    anchors.verticalCenter: parent.verticalCenter
                    Label {
                        text: control.label
                        width: parent.width
                        font.weight: Font.DemiBold
                    }
                    Label {
                        text: control.detail
                        textFormat: Text.PlainText
                        visible: !!text
                        width: parent.width
                        font.pixelSize: Theme.font.small
                        color: Theme.c.onSurfaceVariant
                    }
                }

                Icon {
                    anchors.right: parent.right
                    anchors.rightMargin: 4
                    anchors.verticalCenter: parent.verticalCenter
                    visible: !!control.panel
                    name: "chevron_right"
                    size: 17
                }
            }

            component Level: Rectangle {
                id: level
                required property bool audio
                readonly property bool ready: audio ? Audio.ready : Brightness.available
                width: stack.width
                height: 76
                color: center.tile
                radius: 24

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
                Slider {
                    x: 12
                    y: 33
                    width: parent.width - 24
                    height: 31
                    visible: level.ready
                    enabled: level.ready
                    icon: level.audio ? Audio.icon : "brightness_6"
                    value: level.audio ? (Audio.muted ? 0 : Audio.volume) : Brightness.value
                    onMoved: v => level.audio ? Audio.setVolume(v) : Brightness.set(v)
                }
                Label {
                    x: 16
                    y: 39
                    visible: !level.ready
                    text: level.audio ? "No audio output" : "Brightness unavailable"
                    color: Theme.c.onSurfaceVariant
                }
            }

            Flickable {
                anchors.fill: parent
                anchors.margins: 13
                clip: true
                contentHeight: stack.implicitHeight
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: stack
                    width: center.width - 26
                    spacing: 10

                    Grid {
                        columns: 2
                        spacing: 10
                        Toggle {
                            glyph: "wifi"
                            label: "Wi-Fi"
                            selected: Networking.wifiEnabled
                            available: !!Net.wifi
                            detail: available ? Net.label : "Unavailable"
                            panel: "wifi"
                            onToggle: Net.toggleWifi()
                        }
                        Toggle {
                            glyph: "bluetooth"
                            label: "Bluetooth"
                            available: !!center.adapter
                            selected: center.adapter?.enabled ?? false
                            detail: !available ? "Unavailable" : selected ? "On" : "Off"
                            panel: "bluetooth"
                            onToggle: center.adapter.enabled = !selected
                        }
                        Toggle {
                            glyph: "bedtime"
                            label: "Focus"
                            detail: selected ? "Do Not Disturb" : "Off"
                            selected: Settings.dnd
                            onToggle: Settings.dnd = !selected
                        }
                        Toggle {
                            glyph: "contrast"
                            label: "Dark Mode"
                            selected: Theme.mode === "dark"
                            onToggle: Quickshell.execDetached(["igris", "mode"])
                        }
                        Toggle {
                            glyph: "nightlight"
                            label: "Night Light"
                            selected: Settings.night
                            onToggle: Settings.night = !selected
                        }
                        Toggle {
                            glyph: "coffee"
                            label: "Stay Awake"
                            selected: Display.awake
                            onToggle: Display.awake = !selected
                        }
                    }

                    Level { audio: false }
                    Level { audio: true }

                    Rectangle {
                        width: stack.width
                        height: 60
                        radius: 24
                        color: center.tile
                        Icon {
                            x: 15
                            anchors.verticalCenter: parent.verticalCenter
                            name: "music_note"
                            size: 26
                        }
                        Column {
                            x: 50
                            width: parent.width - 164
                            anchors.verticalCenter: parent.verticalCenter
                            Label {
                                text: Media.title
                                width: parent.width
                                textFormat: Text.PlainText
                                font.weight: Font.DemiBold
                            }
                            Label {
                                text: Media.artist
                                width: parent.width
                                visible: !!text
                                textFormat: Text.PlainText
                                font.pixelSize: Theme.font.small
                            }
                        }
                        Row {
                            anchors.right: parent.right
                            anchors.rightMargin: 9
                            anchors.verticalCenter: parent.verticalCenter
                            enabled: !!Media.player
                            opacity: enabled ? 1 : 0.44
                            Button { icon: "skip_previous"; onClicked: Media.player?.previous() }
                            Button { icon: Media.live ? "pause" : "play_arrow"; onClicked: Media.player?.togglePlaying() }
                            Button { icon: "skip_next"; onClicked: Media.player?.next() }
                        }
                    }

                    Row {
                        width: parent.width
                        Button {
                            id: settingsButton
                            icon: "settings"
                            text: "System Settings"
                            onClicked: Panels.toggle("preferences")
                        }
                        Item { width: stack.width - settingsButton.width - 72; height: 32 }
                        Button { icon: "lock"; onClicked: Panels.locked = true }
                        Button { icon: "power_settings_new"; onClicked: Panels.toggle("session") }
                    }
                }
            }
        }
    }
}
