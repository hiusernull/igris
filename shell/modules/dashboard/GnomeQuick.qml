import QtQuick
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "dashboard"

    content: FocusScope {
        id: root

        readonly property var adapter: Bluetooth.defaultAdapter
        readonly property bool dark: Theme.mode === "dark"
        readonly property color surface: Settings.contrast ? Theme.c.surface : dark ? "#303034" : "#fafafb"
        readonly property color chip: Settings.contrast ? Theme.c.surfaceContainerHigh : dark ? "#49494e" : "#e6e6ea"
        focus: true

        component RoundAction: Button {
            required property string hint

            Accessible.name: hint
            implicitWidth: text ? Math.max(78, implicitHeight + 42) : implicitHeight
            implicitHeight: 36
            radius: 18
            color: hovered ? Qt.tint(root.chip, Theme.alpha(Theme.c.onSurface, 0.09)) : root.chip
        }

        component Control: Rectangle {
            id: control

            required property string title
            required property string icon
            required property bool checked
            property string detail: ""
            property string more: ""
            readonly property color ink: checked ? Theme.c.onPrimary : Theme.c.onSurface
            signal toggle()

            width: grid.cell
            height: Math.max(56, Theme.font.body + Theme.font.small + 22)
            radius: height / 2
            color: checked ? Theme.c.primary : root.chip
            border.width: activeFocus ? 2 : 0
            border.color: Theme.c.onSurface
            activeFocusOnTab: true
            Accessible.role: Accessible.CheckBox
            Accessible.name: title
            Accessible.checked: checked
            Accessible.onToggleAction: toggle()
            Keys.onPressed: event => {
                if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(event.key)) {
                    if (!event.isAutoRepeat)
                        toggle();
                    event.accepted = true;
                }
            }

            Rectangle {
                anchors.fill: parent
                radius: parent.radius
                color: Theme.alpha(control.ink, hit.pressed ? 0.15 : hit.containsMouse ? 0.07 : 0)
            }

            Icon {
                x: 15
                anchors.verticalCenter: parent.verticalCenter
                name: control.icon
                size: 20
                fill: 1
                color: control.ink
            }

            Column {
                x: 43
                width: parent.width - x - (control.more ? 39 : 12)
                anchors.verticalCenter: parent.verticalCenter

                Label {
                    width: parent.width
                    text: control.title
                    font.weight: Font.Bold
                    color: control.ink
                }
                Label {
                    width: parent.width
                    text: control.detail
                    visible: text !== ""
                    font.pixelSize: Theme.font.small
                    color: control.ink
                    opacity: 0.85
                }
            }

            MouseArea {
                id: hit
                anchors.fill: parent
                anchors.rightMargin: control.more ? 37 : 0
                hoverEnabled: true
                onClicked: control.toggle()
            }

            Rectangle {
                visible: control.more !== ""
                x: parent.width - 37
                anchors.verticalCenter: parent.verticalCenter
                width: 1
                height: 22
                color: Theme.alpha(control.ink, 0.22)
            }

            Button {
                visible: control.more !== ""
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: 36
                implicitHeight: 36
                Accessible.name: control.title + " details"
                onClicked: Panels.toggle(control.more)

                Icon {
                    anchors.centerIn: parent
                    name: "chevron_right"
                    color: control.ink
                }
            }
        }

        Panel {
            anchors.right: parent.right
            width: Math.min(422, parent.width)
            height: Math.min(parent.height, controls.implicitHeight + 36)
            color: root.surface
            radius: 27
            border.color: Theme.stroke

            Flickable {
                anchors.fill: parent
                anchors.margins: 18
                contentHeight: controls.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Column {
                    id: controls

                    width: parent.width
                    spacing: 12

                    Item {
                        width: parent.width
                        height: 40

                        RoundAction {
                            anchors.verticalCenter: parent.verticalCenter
                            hint: "Power and battery"
                            icon: Power.present ? Power.icon : "power"
                            text: Power.present ? Math.round(Power.level * 100) + "%" : ""
                            visible: parent.width > 275 || !Power.present
                            onClicked: Panels.settings("power")
                        }

                        Row {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 9
                            RoundAction { hint: "Screenshot"; icon: "screenshot_region"; onClicked: Panels.toggle("capture") }
                            RoundAction { hint: "Settings"; icon: "settings"; onClicked: Panels.toggle("preferences") }
                            RoundAction { hint: "Lock"; icon: "lock"; onClicked: { Panels.close(); Panels.locked = true; } }
                            RoundAction { hint: "Power off or log out"; icon: "power_settings_new"; onClicked: Panels.toggle("session") }
                        }
                    }

                    Row {
                        width: parent.width
                        spacing: 5
                        Button {
                            icon: Audio.icon
                            implicitHeight: 36
                            implicitWidth: 34
                            enabled: Audio.ready
                            Accessible.name: "Mute output"
                            onClicked: Audio.toggleMute()
                        }
                        Slider {
                            width: parent.width - 78
                            value: Audio.muted ? 0 : Audio.volume
                            enabled: Audio.ready
                            visible: enabled
                            onMoved: v => Audio.setVolume(v)
                        }
                        Label {
                            width: parent.width - 78
                            height: 36
                            visible: !Audio.ready
                            text: "No audio output"
                            color: Theme.c.onSurfaceVariant
                        }
                        Button {
                            implicitWidth: 34
                            implicitHeight: 36
                            icon: "chevron_right"
                            Accessible.name: "Audio devices"
                            onClicked: Panels.toggle("audio")
                        }
                    }

                    Slider {
                        visible: Brightness.available
                        width: parent.width
                        icon: "brightness_6"
                        value: Brightness.value
                        onMoved: v => Brightness.set(v)
                    }

                    Grid {
                        id: grid

                        readonly property real cell: (width - (columns - 1) * spacing) / columns
                        columns: width < 322 ? 1 : 2
                        width: parent.width
                        spacing: 10

                        Control {
                            title: Net.wired ? "Wired" : "Wi-Fi"
                            detail: Net.online ? Net.label : Net.wifi ? Networking.wifiEnabled ? "Not connected" : "Off" : "Unavailable"
                            icon: Net.icon
                            checked: !!Net.wired || (!!Net.wifi && Networking.wifiEnabled)
                            more: "wifi"
                            onToggle: Net.wifi && !Net.wired ? Net.toggleWifi() : Panels.settings("network")
                        }
                        Control {
                            title: "Bluetooth"
                            detail: !root.adapter ? "Unavailable" : root.adapter.enabled ? "On" : "Off"
                            icon: "bluetooth"
                            checked: root.adapter?.enabled ?? false
                            more: "bluetooth"
                            onToggle: {
                                if (root.adapter)
                                    root.adapter.enabled = !root.adapter.enabled;
                                else
                                    Panels.settings("bluetooth");
                            }
                        }
                        Control {
                            title: Power.present ? Power.profile : "Power"
                            icon: "speed"
                            checked: Power.present && Power.profile !== "Balanced"
                            more: "battery"
                            onToggle: Power.present ? Power.cycleProfile() : Panels.settings("power")
                        }
                        Control {
                            title: "Dark Style"
                            icon: "dark_mode"
                            checked: root.dark
                            onToggle: Quickshell.execDetached(["igris", "mode"])
                        }
                        Control {
                            title: "Night Light"
                            icon: "nightlight"
                            checked: Settings.night
                            onToggle: Settings.night = !Settings.night
                        }
                        Control {
                            title: "Do Not Disturb"
                            icon: "do_not_disturb_on"
                            checked: Settings.dnd
                            onToggle: Settings.dnd = !Settings.dnd
                        }
                    }
                }
            }
        }
    }
}
