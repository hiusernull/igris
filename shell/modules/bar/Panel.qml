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
        top: !Theme.bottom
        bottom: Theme.bottom
        left: true
        right: true
    }
    implicitHeight: Theme.size.bar
    exclusiveZone: Theme.size.bar
    color: "transparent"
    WlrLayershell.namespace: "igris-bar"
    WlrLayershell.layer: WlrLayer.Top

    IdleInhibitor {
        window: root
        enabled: Display.awake && root.modelData === Quickshell.screens[0]
    }

    Component.onCompleted: Keyboard.users++
    Component.onDestruction: Keyboard.users--

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.c.surfaceContainer, 0.97)

        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: Theme.bottom ? parent.top : undefined
            anchors.bottom: Theme.bottom ? undefined : parent.bottom
            height: 1
            color: Theme.alpha(Theme.c.outlineVariant, 0.9)
        }
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Slot {
            pad: 8
            open: Panels.open === "launcher"
            onClicked: Panels.toggle("launcher")

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "cloud"
                size: 26
                fill: 1
                color: Theme.c.primary
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: pager.width + 8
            height: root.implicitHeight - 12
            radius: 3
            color: Theme.alpha(Theme.c.onSurface, 0.05)
            border.width: 1
            border.color: Theme.alpha(Theme.c.outlineVariant, 0.6)

            Workspaces {
                id: pager

                anchors.centerIn: parent
                screen: root.modelData
            }
        }

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 1
            height: root.implicitHeight - 14
            color: Theme.alpha(Theme.c.outlineVariant, 0.8)
        }

        Tasks {
            anchors.verticalCenter: parent.verticalCenter
            labels: true
        }
    }

    Status {
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        window: root
    }
}
