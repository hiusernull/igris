import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "session"
    dim: !Theme.mac

    content: Item {
        id: root

        property int index: 0
        function selectAction() {
            armed = -1;
            disarm.stop();
            index = Panels.sessionIndex;
            Panels.sessionIndex = 0;
        }
        Component.onCompleted: selectAction()
        Connections {
            target: Panels
            function onOpenChanged() {
                if (Panels.open === "session")
                    root.selectAction();
            }
        }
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

        function finish() {
            Panels.close();
            actions[index].run();
        }

        anchors.fill: parent
        focus: true
        onIndexChanged: if (index !== armed)
            armed = -1
        Keys.onUpPressed: index = (index + actions.length - 1) % actions.length
        Keys.onDownPressed: index = (index + 1) % actions.length
        Keys.onLeftPressed: index = (index + actions.length - 1) % actions.length
        Keys.onRightPressed: index = (index + 1) % actions.length
        Keys.onTabPressed: index = (index + 1) % actions.length
        Keys.onReturnPressed: event => { if (!event.isAutoRepeat) Theme.fluent ? finish() : run(index); }
        Keys.onEnterPressed: event => { if (!event.isAutoRepeat) Theme.fluent ? finish() : run(index); }
        Keys.onPressed: event => {
            const i = actions.findIndex(a => a.key === event.key);
            if (i >= 0) {
                if (!event.isAutoRepeat)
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
            visible: Theme.fluent
            anchors.centerIn: parent
            width: 400
            height: dialog.implicitHeight + 108

            Column {
                id: dialog

                x: 24
                y: 22
                width: parent.width - 48
                spacing: 4

                Label {
                    text: "Shut down"
                    font.pixelSize: 20
                    font.weight: Font.DemiBold
                    bottomPadding: 4
                }

                Label {
                    text: "What do you want the computer to do?"
                    color: Theme.c.onSurfaceVariant
                    bottomPadding: 10
                }

                Repeater {
                    model: root.actions

                    Rectangle {
                        id: choice

                        required property var modelData
                        required property int index

                        width: parent.width
                        height: 40
                        radius: Theme.size.control
                        color: root.index === index ? Theme.alpha(Theme.c.onSurface, 0.08) : hit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"

                        Rectangle {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20
                            height: 20
                            radius: 10
                            color: "transparent"
                            border.width: root.index === choice.index ? 6 : 1
                            border.color: root.index === choice.index ? Theme.c.primary : Theme.c.onSurfaceVariant
                        }

                        Icon {
                            x: 42
                            anchors.verticalCenter: parent.verticalCenter
                            name: choice.modelData.icon
                            size: 18
                        }

                        Label {
                            x: 70
                            anchors.verticalCenter: parent.verticalCenter
                            text: choice.modelData.name === "Suspend" ? "Sleep" : choice.modelData.name === "Log out" ? "Sign out" : choice.modelData.name
                        }

                        MouseArea {
                            id: hit

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.index = choice.index
                            onDoubleClicked: root.finish()
                        }
                    }
                }
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: 1
                height: 64
                color: Theme.alpha(Theme.c.onSurface, 0.04)
                bottomLeftRadius: Theme.size.overlay
                bottomRightRadius: Theme.size.overlay

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.stroke
                }

                Row {
                    anchors.centerIn: parent
                    spacing: 8

                    Button {
                        width: 172
                        implicitHeight: 32
                        text: "OK"
                        active: true
                        onClicked: root.finish()
                    }

                    Button {
                        width: 172
                        implicitHeight: 32
                        text: "Cancel"
                        color: Theme.alpha(Theme.c.onSurface, 0.08)
                        onClicked: Panels.close()
                    }
                }
            }
        }

        Panel {
            visible: !Theme.fluent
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

                        width: Theme.mac ? Math.min(104, (root.width - 60) / 5) : 104
                        height: Theme.mac ? 94 : 112
                        radius: Theme.size.radius
                        color: Theme.mac ? (selected ? (index === 4 ? "#c83234" : Theme.macAccent) : Theme.macCard) : selected ? (index === 4 ? Theme.c.errorContainer : Theme.c.primaryContainer) : Theme.c.surfaceContainerHigh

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
                                name: action.modelData.icon
                                size: 32
                                fill: action.selected ? 1 : 0
                                color: Theme.mac ? (action.selected ? (action.index === 4 ? "white" : Theme.macInk) : Theme.c.onSurface) : action.selected ? (action.index === 4 ? Theme.c.onErrorContainer : Theme.c.onPrimaryContainer) : Theme.c.onSurface
                            }

                            Label {
                                anchors.horizontalCenter: parent.horizontalCenter
                                text: root.armed === action.index ? (Theme.mac ? "Confirm" : "Again") : action.modelData.name
                                color: Theme.mac ? (action.selected ? (action.index === 4 ? "white" : Theme.macInk) : Theme.c.onSurface) : action.selected ? (action.index === 4 ? Theme.c.onErrorContainer : Theme.c.onPrimaryContainer) : Theme.c.onSurfaceVariant
                                font.weight: root.armed === action.index ? Font.DemiBold : Font.Normal
                            }
                        }

                        Label {
                            anchors.top: parent.top
                            anchors.right: parent.right
                            anchors.margins: 8
                            text: String.fromCharCode(action.modelData.key)
                            color: Theme.mac ? (action.selected ? (action.index === 4 ? "white" : Theme.macInk) : Theme.c.onSurface) : action.selected ? (action.index === 4 ? Theme.c.onErrorContainer : Theme.c.onPrimaryContainer) : Theme.c.outline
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
