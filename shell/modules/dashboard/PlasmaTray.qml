import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "dashboard"

    content: FocusScope {
        id: root
        focus: true

        Panel {
            id: tray
            anchors.right: parent.right
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: Math.min(406, parent.width)
            height: Math.min(parent.height, content.implicitHeight + 24)
            color: Theme.alpha(Theme.c.surfaceContainerLow, Settings.transparency ? 0.98 : 1)
            border.color: Theme.c.outlineVariant
            focus: true

            Flickable {
                id: scroll
                anchors.fill: parent
                anchors.margins: 12
                contentHeight: content.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                Column {
                    id: content
                    width: parent.width
                    spacing: 10

                    Item {
                        width: parent.width
                        height: 34

                        Label {
                            x: 6
                            width: parent.width - 90
                            height: parent.height
                            text: "Status and Notifications"
                            font.pixelSize: Theme.font.title
                            font.weight: Font.DemiBold
                        }
                        Row {
                            anchors.right: parent.right
                            Button {
                                icon: "tune"
                                Accessible.name: "Configure Panel"
                                onClicked: Panels.toggle("plasmaPanelMenu")
                            }
                            Button {
                                icon: "settings"
                                Accessible.name: "System Settings"
                                onClicked: Panels.toggle("preferences")
                            }
                        }
                    }

                    Rectangle { width: parent.width; height: 1; color: Theme.c.outlineVariant }

                    Grid {
                        id: grid
                        width: parent.width
                        columns: width < 312 ? 2 : 3
                        spacing: 4
                        Repeater {
                            id: items
                            model: [
                                ["Audio Volume", Audio.icon, "audio", Audio.ready ? Audio.muted ? "Muted" : Math.round(100 * Audio.volume) + "%" : "No output"],
                                ["Networks", Net.icon, "wifi", Net.label],
                                ["Bluetooth", "bluetooth", "bluetooth", !Bluetooth.defaultAdapter ? "Unavailable" : Bluetooth.defaultAdapter.enabled ? "On" : "Off"],
                                ["Power", Power.present ? Power.icon : "power", "battery", Power.present ? Math.round(Power.level * 100) + "%" : "AC power"],
                                ["Clipboard", "content_paste", "clipboard", ""],
                                ["Notifications", Settings.dnd ? "notifications_off" : "notifications", "center", Notifs.unread ? Notifs.unread + " unread" : ""],
                                ["Keyboard", "keyboard", "layouts", ""],
                                ["Night Light", "nightlight", "night", Settings.night ? "On" : "Off"],
                                ["System Monitor", "monitor_heart", "taskmgr", ""]
                            ]

                            Rectangle {
                                id: cell
                                required property var modelData
                                required property int index

                                function open() {
                                    if (modelData[2] === "night")
                                        Settings.night = !Settings.night;
                                    else
                                        Panels.toggle(modelData[2]);
                                }

                                width: (grid.width - (grid.columns - 1) * grid.spacing) / grid.columns
                                height: Math.max(94, 60 + Theme.font.body * 2)
                                color: area.containsMouse || activeFocus ? Theme.c.secondaryContainer : "transparent"
                                border.width: area.containsMouse || activeFocus ? 1 : 0
                                border.color: Theme.c.primary
                                radius: 5
                                activeFocusOnTab: true
                                Accessible.role: Accessible.Button
                                Accessible.name: modelData[0]
                                Accessible.onPressAction: open()
                                onActiveFocusChanged: if (activeFocus) {
                                    const top = grid.y + y;
                                    scroll.contentY = Math.max(0, Math.min(top, Math.max(scroll.contentY, top + height - scroll.height)));
                                }
                                Keys.onPressed: event => {
                                    const steps = { [Qt.Key_Right]: 1, [Qt.Key_Left]: -1, [Qt.Key_Up]: -grid.columns, [Qt.Key_Down]: grid.columns };
                                    if (steps[event.key]) {
                                        items.itemAt((index + steps[event.key] + items.count) % items.count).forceActiveFocus();
                                        event.accepted = true;
                                    } else if ([Qt.Key_Enter, Qt.Key_Return, Qt.Key_Space].includes(event.key)) {
                                        if (!event.isAutoRepeat)
                                            open();
                                        event.accepted = true;
                                    }
                                }

                                Column {
                                    width: parent.width
                                    anchors.verticalCenter: parent.verticalCenter
                                    spacing: 3
                                    Icon {
                                        name: cell.modelData[1]
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        size: 30
                                        color: cell.modelData[2] === "night" && Settings.night ? "#de822b" : Theme.c.onSurface
                                    }
                                    Label {
                                        width: parent.width
                                        text: cell.modelData[0]
                                        horizontalAlignment: Text.AlignHCenter
                                        wrapMode: Text.WordWrap
                                        maximumLineCount: 2
                                    }
                                    Label {
                                        visible: text !== ""
                                        width: parent.width
                                        text: cell.modelData[3]
                                        horizontalAlignment: Text.AlignHCenter
                                        font.pixelSize: Theme.font.small
                                        color: Theme.c.onSurfaceVariant
                                    }
                                }
                                MouseArea {
                                    id: area
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: cell.open()
                                }
                            }
                        }
                    }

                    Slider {
                        visible: Brightness.available
                        width: parent.width
                        icon: "brightness_6"
                        Accessible.name: "Brightness"
                        value: Brightness.value
                        onMoved: v => Brightness.set(v)
                    }
                    Rectangle { width: parent.width; height: 1; color: Theme.c.outlineVariant }

                    Entry {
                        width: parent.width
                        icon: "do_not_disturb_on"
                        title: "Do Not Disturb"
                        onClicked: Settings.dnd = !Settings.dnd
                        Switch {
                            checked: Settings.dnd
                            onToggled: v => Settings.dnd = v
                        }
                    }
                    Entry {
                        width: parent.width
                        icon: "dark_mode"
                        title: "Dark Theme"
                        onClicked: Quickshell.execDetached(["igris", "mode"])
                        Switch {
                            checked: Theme.mode === "dark"
                            onToggled: Quickshell.execDetached(["igris", "mode"])
                        }
                    }
                }
            }
        }
    }
}
