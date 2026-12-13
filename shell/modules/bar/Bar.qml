import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services

PanelWindow {
    id: root

    required property ShellScreen modelData

    screen: modelData
    anchors {
        top: !Settings.barBottom
        bottom: Settings.barBottom
        left: true
        right: true
    }
    implicitHeight: Theme.size.bar + Theme.size.gap
    exclusiveZone: Theme.size.bar + Theme.size.gap
    color: "transparent"
    WlrLayershell.namespace: "igris-bar"
    WlrLayershell.layer: WlrLayer.Top

    IdleInhibitor {
        window: root
        enabled: Display.awake && root.modelData === Quickshell.screens[0]
    }

    Component.onCompleted: Keyboard.users++
    Component.onDestruction: Keyboard.users--

    Item {
        anchors.fill: parent
        anchors.topMargin: Settings.barBottom ? 0 : Theme.size.gap
        anchors.bottomMargin: Settings.barBottom ? Theme.size.gap : 0
        anchors.leftMargin: Theme.size.gap
        anchors.rightMargin: Theme.size.gap

        Island {
            anchors.left: parent.left
            height: Theme.size.bar
            width: glance.implicitWidth + 8
            radius: Theme.size.round
            visible: root.width > 900

            Glance {
                id: glance

                anchors.centerIn: parent
            }
        }

        Island {
            anchors.centerIn: parent
            height: Theme.size.bar
            width: center.implicitWidth + 8
            radius: Theme.size.round

            Row {
                id: center

                anchors.centerIn: parent
                spacing: 4

                Button {
                    icon: "apps"
                    iconSize: 22
                    active: Panels.open === "launcher"
                    onClicked: Panels.toggle("launcher")
                    anchors.verticalCenter: parent.verticalCenter
                }

                Workspaces {
                    screen: root.modelData
                    anchors.verticalCenter: parent.verticalCenter
                }

                Rectangle {
                    visible: tasks.implicitWidth > 0
                    width: 1
                    height: 18
                    color: Theme.c.outlineVariant
                    anchors.verticalCenter: parent.verticalCenter
                }

                Tasks {
                    id: tasks

                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Island {
            anchors.right: parent.right
            height: Theme.size.bar
            width: rightRow.implicitWidth + 8
            radius: Theme.size.round

            Row {
                id: rightRow

                anchors.centerIn: parent
                spacing: 2

                Button {
                    visible: Record.active
                    icon: "stop_circle"
                    text: Record.elapsed
                    active: true
                    onClicked: Record.stop()
                    anchors.verticalCenter: parent.verticalCenter
                }

                Button {
                    visible: Media.player !== null && Media.playing
                    icon: "music_note"
                    onClicked: Media.player.togglePlaying()
                    onRightClicked: Panels.toggle("dashboard")
                    onScrolled: delta => delta > 0 ? Media.player.previous() : Media.player.next()
                    anchors.verticalCenter: parent.verticalCenter
                }

                Tray {
                    window: root
                    anchors.verticalCenter: parent.verticalCenter
                }

                Button {
                    icon: "screenshot_region"
                    active: Panels.open === "capture"
                    onClicked: Panels.toggle("capture")
                    onRightClicked: Shot.take("region")
                    anchors.verticalCenter: parent.verticalCenter
                }

                Button {
                    icon: "content_paste"
                    active: Panels.open === "clipboard"
                    onClicked: Panels.toggle("clipboard")
                    anchors.verticalCenter: parent.verticalCenter
                }

                Button {
                    text: Keyboard.short
                    onClicked: Keyboard.next()
                    anchors.verticalCenter: parent.verticalCenter
                }

                Status {
                    anchors.verticalCenter: parent.verticalCenter
                }

                Clock {
                    anchors.verticalCenter: parent.verticalCenter
                }

                Button {
                    icon: "power_settings_new"
                    active: Panels.open === "session"
                    onClicked: Panels.toggle("session")
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}
