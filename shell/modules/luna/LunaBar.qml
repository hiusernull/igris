import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import Quickshell.I3
import qs.services

PanelWindow {
    id: root

    required property ShellScreen modelData
    readonly property int windows: ToplevelManager.toplevels.values.length
    readonly property var groups: {
        const count = windows;
        return count >= 0 ? Luna.tasks() : [];
    }
    readonly property int room: Math.max(0, width - start.width - deskButton.width - trayWell.width - clockWell.width - 28)
    readonly property int each: groups.length === 0 || room === 0 ? 0 : Math.min(168, Math.floor(room / groups.length))

    function labeled(item) {
        if (item.windows.length !== 1)
            return item.name;
        return item.windows[0].title || item.name;
    }

    function attention(item) {
        return item.windows.some(top => Windows.urgent.includes(top.appId));
    }

    function press(item, button) {
        if (item.windows.length === 1) {
            const top = item.windows[0];
            if (top.activated)
                I3.dispatch("move scratchpad");
            else
                Windows.raise(top);
            Panels.close();
            return;
        }
        const same = Panels.open === "group" && Luna.key === item.key;
        Luna.key = item.key;
        Luna.title = item.name;
        Panels.at = button.mapToItem(null, button.width / 2, 0).x;
        Panels.open = same ? "" : "group";
    }

    screen: modelData
    anchors.bottom: true
    anchors.left: true
    anchors.right: true
    implicitHeight: 30
    exclusiveZone: 30
    color: "transparent"
    WlrLayershell.namespace: "igris-luna"
    WlrLayershell.layer: WlrLayer.Top

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0; color: Luna.blueTop }
            GradientStop { position: 0.12; color: Luna.blue }
            GradientStop { position: 1; color: Luna.blueBottom }
        }

        Rectangle {
            anchors.top: parent.top
            width: parent.width
            height: 1
            color: "#9ec7ff"
        }

        Rectangle {
            id: start

            anchors.left: parent.left
            anchors.leftMargin: 2
            anchors.verticalCenter: parent.verticalCenter
            width: 78
            height: 24
            radius: 11
            border.width: 1
            border.color: Panels.open === "launcher" ? "#144c10" : Luna.greenEdge
            gradient: Gradient {
                GradientStop { position: 0; color: Panels.open === "launcher" ? Luna.greenBottom : Luna.greenTop }
                GradientStop { position: 0.48; color: Luna.green }
                GradientStop { position: 1; color: Panels.open === "launcher" ? "#1d6818" : Luna.greenBottom }
            }

            Text {
                anchors.centerIn: parent
                text: "launcher"
                color: "#ffffff"
                font.family: Luna.face
                font.pixelSize: Luna.text + 2
                font.italic: true
                font.bold: true
                font.capitalization: Font.MixedCase
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Panels.toggle("launcher")
            }

            Accessible.role: Accessible.Button
            Accessible.name: "Start"
            Accessible.onPressAction: Panels.toggle("launcher")
        }

        Rectangle {
            id: deskButton

            anchors.left: start.right
            anchors.leftMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            width: 24
            height: 22
            radius: 2
            color: areaDesk.containsMouse ? Luna.taskHot : Luna.task
            border.width: 1
            border.color: "#d7e9ff"

            IconImage {
                anchors.centerIn: parent
                implicitSize: 16
                source: Quickshell.iconPath("user-desktop", "computer")
            }

            MouseArea {
                id: areaDesk

                anchors.fill: parent
                hoverEnabled: true
                onClicked: Luna.showDesktop()
            }

            Accessible.role: Accessible.Button
            Accessible.name: "Show desktop"
            Accessible.onPressAction: Luna.showDesktop()
        }

        Row {
            id: tasks

            anchors.left: deskButton.right
            anchors.leftMargin: 6
            anchors.verticalCenter: parent.verticalCenter
            spacing: 4

            Repeater {
                model: root.groups

                Rectangle {
                    id: task

                    required property var modelData
                    readonly property bool active: modelData.windows.some(top => top.activated)
                    readonly property bool hot: area.containsMouse
                    readonly property bool urgent: root.attention(modelData)

                    width: root.each
                    height: 24
                    radius: 3
                    color: active ? Luna.taskDown : hot ? Luna.taskHot : Luna.task
                    border.width: 1
                    border.color: urgent ? "#ffb000" : active ? "#08285c" : "#d7e9ff"

                    IconImage {
                        id: mark

                        x: 4
                        anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 16
                        source: Quickshell.iconPath(task.modelData.entry ? task.modelData.entry.icon : task.modelData.name, "application-x-executable")
                        asynchronous: true
                    }

                    Text {
                        id: count

                        visible: task.modelData.windows.length > 1
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: task.modelData.windows.length
                        color: "#ffffff"
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                        font.bold: true
                    }

                    Text {
                        anchors.left: mark.right
                        anchors.leftMargin: 4
                        anchors.right: count.visible ? count.left : parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: root.labeled(task.modelData)
                        color: "#ffffff"
                        elide: Text.ElideRight
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                    }

                    MouseArea {
                        id: area

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.press(task.modelData, task)
                    }

                    Accessible.role: Accessible.Button
                    Accessible.name: root.labeled(task.modelData)
                    Accessible.onPressAction: root.press(task.modelData, task)
                }
            }
        }

        Rectangle {
            id: trayWell

            anchors.right: clockWell.left
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(8, trayRow.implicitWidth + 8)
            height: 22
            radius: 2
            color: Luna.well
            border.width: 1
            border.color: "#041e45"

            Row {
                id: trayRow

                anchors.centerIn: parent
                spacing: 2

                Item {
                    id: speaker

                    width: 18
                    height: 18

                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: 16
                        source: Quickshell.iconPath(Audio.muted || Audio.volume <= 0 ? "audio-volume-muted" : "audio-volume-high", "audio-volume-high")
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            Panels.at = speaker.mapToItem(null, speaker.width / 2, 0).x;
                            Panels.toggle("lunasound");
                        }
                    }
                }

                Item {
                    id: link

                    width: 18
                    height: 18

                    IconImage {
                        anchors.centerIn: parent
                        implicitSize: 16
                        source: Quickshell.iconPath(Net.wired ? "network-wired" : Net.online ? "network-wireless" : "network-offline", "network-wired")
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            Panels.at = link.mapToItem(null, link.width / 2, 0).x;
                            Panels.toggle("lunanet");
                        }
                    }
                }

                Repeater {
                    model: SystemTray.items

                    Item {
                        id: slot

                        required property SystemTrayItem modelData
                        width: 18
                        height: 18

                        IconImage {
                            anchors.centerIn: parent
                            implicitSize: 16
                            source: slot.modelData.icon
                            asynchronous: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                            onClicked: mouse => {
                                if (mouse.button === Qt.MiddleButton)
                                    slot.modelData.secondaryActivate();
                                else if (mouse.button === Qt.RightButton && slot.modelData.hasMenu)
                                    slot.modelData.display(root, slot.mapToItem(root.contentItem, 0, slot.height).x, slot.mapToItem(root.contentItem, 0, slot.height).y);
                                else
                                    slot.modelData.activate();
                            }
                            onWheel: wheel => slot.modelData.scroll(wheel.angleDelta.y, false)
                        }
                    }
                }
            }
        }

        Rectangle {
            id: clockWell

            anchors.right: parent.right
            anchors.rightMargin: 4
            anchors.verticalCenter: parent.verticalCenter
            width: clockText.implicitWidth + 16
            height: 22
            radius: 2
            color: Luna.well
            border.width: 1
            border.color: "#041e45"

            SystemClock {
                id: clock

                precision: SystemClock.Minutes
            }

            Text {
                id: clockText

                anchors.centerIn: parent
                text: Qt.formatTime(clock.date, "h:mm AP")
                color: "#ffffff"
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            MouseArea {
                anchors.fill: parent
                onClicked: Panels.toggle("lunadate")
            }
        }
    }
}
