import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property var active: ToplevelManager.activeToplevel
    readonly property string app: active ? (DesktopEntries.heuristicLookup(active.appId)?.name ?? active.appId) : "Finder"

    screen: modelData
    anchors {
        top: true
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

    SystemClock {
        id: clock

        precision: SystemClock.Minutes
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.alpha(Theme.c.surfaceContainer, 0.72)
    }

    Row {
        anchors.left: parent.left
        anchors.leftMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 2

        Slot {
            pad: 10
            open: Panels.open === "session"
            onClicked: Panels.toggle("session")

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "cloud"
                size: 18
                fill: 1
            }
        }

        Slot {
            pad: 10
            open: Panels.open === "launcher"
            onClicked: Panels.toggle("launcher")

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: root.app
                font.weight: Font.Bold
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 8
        anchors.verticalCenter: parent.verticalCenter
        spacing: 0

        Status {
            anchors.verticalCenter: parent.verticalCenter
            window: root
            compact: true
            clock: false
        }

        Slot {
            pad: 10
            open: Panels.open === "dashboard"
            onClicked: Panels.toggle("dashboard")

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "toggle_on"
                size: 20
            }
        }

        Slot {
            pad: 10
            open: Panels.open === "center"
            onClicked: Panels.toggle("center")

            Label {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatDateTime(clock.date, Settings.clock24 ? "ddd d MMM  HH:mm" : "ddd d MMM  h:mm AP")
                font.weight: Font.Medium
            }
        }
    }
}
