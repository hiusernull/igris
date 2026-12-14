import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Bluetooth
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    signal go(string path)
    readonly property bool wide: width >= 720

    spacing: 18

    FileView {
        id: host

        path: "/etc/hostname"
        printErrors: false
    }

    Item {
        width: parent.width
        height: 94

        Rectangle {
            id: monitor

            visible: root.width > 440
            width: 124
            height: 79
            radius: 5
            anchors.verticalCenter: parent.verticalCenter
            color: "#25262a"

            Rectangle {
                anchors.fill: parent
                anchors.margins: 4
                gradient: Gradient {
                    GradientStop { position: 0; color: "#93d9ff" }
                    GradientStop { position: 1; color: "#1456b6" }
                }

                Image {
                    anchors.fill: parent
                    source: Theme.wallpaper ? "file://" + Theme.wallpaper : ""
                    sourceSize: Qt.size(248, 158)
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }

                Icon {
                    anchors.centerIn: parent
                    visible: !Theme.wallpaper
                    name: "cloud"
                    color: "#ffffff"
                    size: 30
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Panels.toggle("walls")
            }
        }

        Column {
            anchors.left: monitor.visible ? monitor.right : parent.left
            anchors.leftMargin: monitor.visible ? 16 : 0
            anchors.right: links.left
            anchors.rightMargin: 8
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Label {
                width: parent.width
                text: host.text().trim() || "This device"
                font.pixelSize: Theme.font.title + 2
                font.weight: Font.DemiBold
            }

            Label {
                width: parent.width
                text: "Igris on Sway"
                color: Theme.c.onSurfaceVariant
            }

            Label {
                text: "Device information"
                color: Theme.c.primary
                MouseArea {
                    anchors.fill: parent
                    onClicked: root.go("about")
                }
            }
        }

        Row {
            id: links

            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10

            Entry {
                visible: root.width > 525
                width: 178
                icon: Net.icon
                title: Net.wired ? "Ethernet" : "Wi-Fi"
                detail: Net.online ? Net.label : "Not connected"
                onClicked: root.go("network")
            }

            Entry {
                visible: root.wide
                width: 180
                icon: "autorenew"
                title: "System update"
                detail: "Check for updates"
                onClicked: root.go("update")
            }
        }
    }

    component Group: Rectangle {
        id: group

        required property string title
        required property var items

        width: root.wide ? Math.floor((root.width - 12) / 2) : root.width
        height: rows.implicitHeight + 16
        radius: 8
        color: Theme.alpha("#ffffff", Theme.mode === "light" && !Settings.contrast ? 0.72 : 0.055)
        border.color: Theme.stroke

        Column {
            id: rows

            x: 8
            y: 8
            width: parent.width - 16

            Label {
                text: group.title
                width: parent.width
                height: 44
                leftPadding: 12
                font.pixelSize: Theme.font.title
                font.weight: Font.DemiBold
            }

            Repeater {
                model: group.items

                Entry {
                    required property var modelData

                    width: rows.width
                    implicitHeight: 61
                    icon: modelData[0]
                    title: modelData[1]
                    detail: modelData[2]
                    onClicked: root.go(modelData[3])

                    Icon {
                        name: "chevron_right"
                        size: 16
                        color: Theme.c.onSurfaceVariant
                    }
                }
            }
        }
    }

    Grid {
        width: parent.width
        columns: root.wide ? 2 : 1
        spacing: 12

        Group {
            title: "Recommended settings"
            items: [
                ["desktop_windows", "Display", "Brightness, resolution and scale", "display"],
                ["volume_up", "Sound", Audio.ready ? Audio.muted ? "Muted" : Math.round(Audio.volume * 100) + "% volume" : "No audio output", "sound"],
                ["notifications", "Notifications", Settings.dnd ? "Do not disturb is on" : "Alerts and notification preferences", "notifications"]
            ]
        }

        Group {
            title: "Personalize your device"
            items: [
                ["style", "Themes", "Choose your desktop design", "themes"],
                ["palette", "Colors", Theme.mode === "light" ? "Light mode" : "Dark mode", "personalization/Colors"],
                ["vertical_align_bottom", "Taskbar", Settings.taskbarLeft ? "Aligned to the left" : "Centered", "personalization/Taskbar"]
            ]
        }

        Group {
            title: "Bluetooth & devices"
            items: [
                ["bluetooth", "Bluetooth", Bluetooth.defaultAdapter ? Bluetooth.defaultAdapter.enabled ? "On" : "Off" : "No adapter detected", "bluetooth"],
                ["mouse", "Mouse", "Pointer speed and scrolling", "bluetooth/Mouse"],
                ["print", "Printers & scanners", "Manage your printers", "bluetooth/Printers & scanners"]
            ]
        }

        Group {
            title: "Your account"
            items: [
                ["person", Quickshell.env("USER") || "Local account", "Manage your account", "accounts"],
                ["lock", "Lock screen", "Background and status", "personalization/Lock screen"],
                ["schedule", "Time & language", "Clock and keyboard layouts", "time"]
            ]
        }
    }
}
