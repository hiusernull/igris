import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "session"
    dim: true

    content: Item {
        id: root

        property int index: 0
        readonly property var actions: [
            {
                icon: "lock",
                name: "Lock",
                run: () => Panels.locked = true
            },
            {
                icon: "bedtime",
                name: "Suspend",
                run: () => {
                    Panels.locked = true;
                    Quickshell.execDetached(["systemctl", "suspend"]);
                }
            },
            {
                icon: "logout",
                name: "Log out",
                run: () => Quickshell.execDetached(["swaymsg", "exit"])
            },
            {
                icon: "restart_alt",
                name: "Restart",
                run: () => Quickshell.execDetached(["systemctl", "reboot"])
            },
            {
                icon: "power_settings_new",
                name: "Shut down",
                run: () => Quickshell.execDetached(["systemctl", "poweroff"])
            }
        ]

        function run(i) {
            Panels.close();
            actions[i].run();
        }

        anchors.fill: parent
        focus: true
        Keys.onLeftPressed: index = (index + actions.length - 1) % actions.length
        Keys.onRightPressed: index = (index + 1) % actions.length
        Keys.onReturnPressed: run(index)

        Panel {
            anchors.centerIn: parent
            anchors.verticalCenterOffset: -Theme.size.bar
            width: row.implicitWidth + Theme.size.pad * 2
            height: row.implicitHeight + Theme.size.pad * 2

            Row {
                id: row

                anchors.centerIn: parent
                spacing: Theme.size.gap

                Repeater {
                    model: root.actions

                    Rectangle {
                        id: action

                        required property var modelData
                        required property int index
                        readonly property bool selected: root.index === index

                        width: 104
                        height: 112
                        radius: Theme.size.radius
                        color: selected ? (index === 4 ? Theme.c.errorContainer : Theme.c.primaryContainer) : Theme.c.surfaceContainerHigh

                        Behavior on color {
                            ColorAnimation {
                                duration: Theme.anim.fast
                            }
                        }

                        Column {
                            anchors.centerIn: parent
                            spacing: 10

                            Icon {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: action.modelData.icon
                                size: 32
                                fill: action.selected ? 1 : 0
                                color: action.selected ? (action.index === 4 ? Theme.c.onErrorContainer : Theme.c.onPrimaryContainer) : Theme.c.onSurface
                            }

                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: action.modelData.name
                                color: action.selected ? (action.index === 4 ? Theme.c.onErrorContainer : Theme.c.onPrimaryContainer) : Theme.c.onSurfaceVariant
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onEntered: root.index = action.index
                            onClicked: root.run(action.index)
                        }
                    }
                }
            }
        }
    }
}
