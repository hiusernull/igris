import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "winx"
    when: Theme.fluent

    content: FocusScope {
        id: scope

        property bool power: false

        function run(action) {
            Panels.close();
            action();
        }

        focus: true

        Panel {
            x: Math.max(0, Math.min(parent.width - width, Panels.at > 0 ? Panels.at - (Panels.target === "taskbar" ? 100 : 24) : parent.width / 2 - 300))
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 12
            width: Panels.target === "taskbar" ? 200 : 248
            height: column.implicitHeight + 12

            Column {
                id: column

                x: 4
                y: 6
                width: parent.width - 8

                Repeater {
                    model: Panels.target === "taskbar" ? [["monitoring", "Task Manager", () => Panels.toggle("taskmgr")], ["settings", "Taskbar settings", () => Panels.settings("personalization/Taskbar")]] : []

                    delegate: Entry {
                        required property var modelData

                        width: column.width
                        implicitHeight: 32
                        icon: modelData[0]
                        title: modelData[1]
                        onClicked: scope.run(modelData[2])
                    }
                }

                Repeater {
                    model: Panels.target === "taskbar" ? [] : [["apps", "Installed apps", () => Panels.settings("apps")], ["power_settings_new", "Power Options", () => Panels.settings("power")], ["info", "System", () => Panels.settings("about")], ["wifi", "Network Connections", () => Panels.settings("network")], ["storage", "Disk Management", () => Panels.settings("storage")], null, ["terminal", "Terminal", () => Quickshell.execDetached(["footclient"])], ["monitoring", "Task Manager", () => Panels.toggle("taskmgr")], ["settings", "Settings", () => Panels.settings("home")], ["folder", "File Explorer", () => Quickshell.execDetached(["xdg-open", Quickshell.env("HOME")])], ["search", "Search", () => Panels.toggle("launcher")], ["open_in_new", "Run", () => Panels.search(">")], null]

                    delegate: Item {
                        id: row

                        required property var modelData

                        width: column.width
                        height: modelData ? 32 : 9

                        Rectangle {
                            visible: !row.modelData
                            anchors.centerIn: parent
                            width: parent.width - 8
                            height: 1
                            color: Theme.stroke
                        }

                        Entry {
                            visible: row.modelData !== null
                            anchors.fill: parent
                            icon: row.modelData ? row.modelData[0] : ""
                            title: row.modelData ? row.modelData[1] : ""
                            onClicked: scope.run(row.modelData[2])
                        }
                    }
                }

                Entry {
                    visible: Panels.target !== "taskbar"
                    width: parent.width
                    implicitHeight: 32
                    icon: "logout"
                    title: "Shut down or sign out"
                    onClicked: scope.power = !scope.power

                    Icon {
                        name: scope.power ? "keyboard_arrow_up" : "chevron_right"
                        size: 14
                    }
                }

                Repeater {
                    model: scope.power ? [["logout", "Sign out", () => Panels.toggle("session")], ["bedtime", "Sleep", () => Quickshell.execDetached(["systemctl", "suspend"])], ["power_settings_new", "Shut down", () => Quickshell.execDetached(["systemctl", "poweroff"])], ["restart_alt", "Restart", () => Quickshell.execDetached(["systemctl", "reboot"])]] : []

                    delegate: Entry {
                        required property var modelData

                        width: column.width
                        implicitHeight: 32
                        icon: modelData[0]
                        title: modelData[1]
                        onClicked: scope.run(modelData[2])
                    }
                }

                Entry {
                    visible: Panels.target !== "taskbar"
                    width: parent.width
                    implicitHeight: 32
                    icon: "desktop_windows"
                    title: "Desktop"
                    onClicked: scope.run(() => Quickshell.execDetached(["igris", "desktop", "show"]))
                }
            }
        }

        Keys.onEscapePressed: Panels.close()
    }
}
