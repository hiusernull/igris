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
                key: Qt.Key_L,
                run: () => Panels.locked = true
            },
            {
                icon: "bedtime",
                name: "Suspend",
                key: Qt.Key_S,
                run: () => {
                    Panels.locked = true;
                    Quickshell.execDetached(["systemctl", "suspend"]);
                }
            },
            {
                icon: "logout",
                name: "Log out",
                key: Qt.Key_E,
                confirm: true,
                run: () => Quickshell.execDetached(["swaymsg", "exit"])
            },
            {
                icon: "restart_alt",
                name: "Restart",
                key: Qt.Key_R,
                confirm: true,
                run: () => Quickshell.execDetached(["systemctl", "reboot"])
            },
            {
                icon: "power_settings_new",
                name: "Shut down",
                key: Qt.Key_P,
                confirm: true,
                run: () => Quickshell.execDetached(["systemctl", "poweroff"])
            }
        ]

        property int armed: -1

        function run(i) {
            index = i;
            if (actions[i].confirm && armed !== i) {
                armed = i;
                disarm.restart();
                return;
            }
            Panels.close();
            actions[i].run();
        }

        anchors.fill: parent
        focus: true
        onIndexChanged: if (index !== armed)
            armed = -1
        Keys.onLeftPressed: index = (index + actions.length - 1) % actions.length
        Keys.onRightPressed: index = (index + 1) % actions.length
        Keys.onTabPressed: index = (index + 1) % actions.length
        Keys.onReturnPressed: run(index)
        Keys.onEnterPressed: run(index)
        Keys.onPressed: event => {
            const i = actions.findIndex(a => a.key === event.key);
            if (i >= 0) {
                run(i);
                event.accepted = true;
            }
        }

        Timer {
            id: disarm

            interval: 3000
            onTriggered: root.armed = -1
        }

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
                                text: root.armed === action.index ? "Again" : action.modelData.name
                                color: action.selected ? (action.index === 4 ? Theme.c.onErrorContainer : Theme.c.onPrimaryContainer) : Theme.c.onSurfaceVariant
                                font.weight: root.armed === action.index ? Font.DemiBold : Font.Normal
                            }
                        }

                        Label {
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: 8
                            text: String.fromCharCode(action.modelData.key)
                            color: action.selected ? (action.index === 4 ? Theme.c.onErrorContainer : Theme.c.onPrimaryContainer) : Theme.c.outline
                            font.pixelSize: Theme.font.small - 1
                            font.family: Theme.font.mono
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
