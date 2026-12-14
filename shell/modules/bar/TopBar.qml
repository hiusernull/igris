import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import qs.theme
import qs.components
import qs.services

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property var spaces: I3.workspaces.values.filter(w => w.monitor?.name === modelData?.name).sort((a, b) => a.number - b.number)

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
        color: "#000000"
    }

    component Pill: Rectangle {
        id: pill

        default property alias content: holder.data
        property bool open: false

        signal clicked

        anchors.verticalCenter: parent.verticalCenter
        implicitWidth: holder.childrenRect.width + 24
        implicitHeight: root.implicitHeight - 8
        radius: height / 2
        color: open ? Qt.rgba(1, 1, 1, 0.22) : hover.containsMouse ? Qt.rgba(1, 1, 1, 0.12) : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: Theme.anim.fast
            }
        }

        Item {
            id: holder

            x: 12
            width: childrenRect.width
            height: parent.height
        }

        MouseArea {
            id: hover

            anchors.fill: parent
            hoverEnabled: true
            onClicked: pill.clicked()
        }
    }

    Pill {
        x: 6
        open: ["launcher", "apps"].includes(Panels.open)
        onClicked: Panels.open === "apps" ? Panels.close() : Panels.toggle("launcher")

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 5

            Repeater {
                model: root.spaces.slice(0, Math.max(1, Math.floor((root.width / 3 - 80) / 13)))

                Rectangle {
                    required property var modelData

                    anchors.verticalCenter: parent.verticalCenter
                    width: modelData.active || modelData.focused ? 26 : 8
                    height: 8
                    radius: 4
                    color: "#ffffff"
                    opacity: modelData.active || modelData.focused ? 1 : 0.5

                    Behavior on width {
                        NumberAnimation {
                            duration: Theme.anim.normal
                            easing.type: Easing.OutCubic
                        }
                    }
                }
            }
        }
    }

    Pill {
        anchors.horizontalCenter: parent.horizontalCenter
        open: Panels.open === "center"
        onClicked: Panels.toggle("center")

        Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Text {
                anchors.verticalCenter: parent.verticalCenter
                text: Qt.formatDateTime(clock.date, (Settings.showDate ? "MMM d  " : "") + (Settings.clock24 ? "HH:mm" : "h:mm AP"))
                color: "#ffffff"
                font.family: Theme.font.sans
                font.pixelSize: Theme.font.body
                font.weight: Font.Bold
            }

            Rectangle {
                visible: Notifs.unread > 0 && !Settings.dnd
                anchors.verticalCenter: parent.verticalCenter
                width: 6
                height: 6
                radius: 3
                color: "#ffffff"
            }
        }
    }

    Row {
        anchors.right: parent.right
        anchors.rightMargin: 6
        anchors.verticalCenter: parent.verticalCenter
        spacing: 4

        Tray {
            anchors.verticalCenter: parent.verticalCenter
            window: root
        }

        Pill {
            visible: Record.active
            onClicked: Record.stop()

            Icon {
                anchors.verticalCenter: parent.verticalCenter
                name: "stop_circle"
                size: 18
                fill: 1
                color: Theme.c.error
            }
        }

        Pill {
            open: Panels.open === "dashboard"
            onClicked: Panels.toggle("dashboard")

            Row {
                anchors.verticalCenter: parent.verticalCenter
                spacing: 10

                Repeater {
                    model: [Net.icon, Audio.icon, Power.present ? Power.icon : "power_settings_new"]

                    Icon {
                        required property string modelData
                        required property int index

                        anchors.verticalCenter: parent.verticalCenter
                        name: modelData
                        size: 17
                        fill: 1
                        rotation: index === 2 && Power.present ? 90 : 0
                        color: "#ffffff"
                    }
                }
            }
        }
    }
}
