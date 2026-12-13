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
        top: true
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

    Item {
        anchors.fill: parent
        anchors.topMargin: Theme.size.gap
        anchors.leftMargin: Theme.size.gap
        anchors.rightMargin: Theme.size.gap

        Island {
            id: left

            anchors.left: parent.left
            height: Theme.size.bar
            width: leftRow.implicitWidth + 8
            radius: Theme.size.round

            Row {
                id: leftRow

                anchors.centerIn: parent
                spacing: 4

                Button {
                    icon: "blur_on"
                    iconSize: 20
                    active: Panels.open === "launcher"
                    onClicked: Panels.toggle("launcher")
                    anchors.verticalCenter: parent.verticalCenter
                }

                Workspaces {
                    screen: root.modelData
                    anchors.verticalCenter: parent.verticalCenter
                }

                Title {
                    allowed: Settings.windowTitle && root.width > 1200
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Island {
            anchors.centerIn: parent
            height: Theme.size.bar
            width: center.implicitWidth + 8
            radius: Theme.size.round

            Clock {
                id: center

                anchors.centerIn: parent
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

                Tray {
                    window: root
                    anchors.verticalCenter: parent.verticalCenter
                }

                Status {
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
