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
    readonly property var groups: Panels.minimized.preferences
        ? Luna.groups.concat([{ settings: true, windows: [], name: "Control Panel" }])
        : Luna.groups
    readonly property int room: Math.max(0, width - start.width - deskButton.width - trayWell.width - 16)
    readonly property int each: groups.length ? Math.max(1, Math.min(160, Math.floor(room / groups.length) - 2)) : 0

    function labeled(item) {
        if (item.windows.length !== 1)
            return item.name;
        return item.windows[0].title || item.name;
    }

    function attention(item) {
        return item.windows.some(top => Windows.urgent.includes(top.appId));
    }

    function press(item, button, menu = false) {
        if (item.settings) {
            Panels.toggle("preferences");
            return;
        }
        if (!menu && item.windows.length === 1) {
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
            GradientStop { position: 0; color: "#245cdb" }
            GradientStop { position: 0.04; color: "#4796f6" }
            GradientStop { position: 0.11; color: "#3a80f3" }
            GradientStop { position: 0.21; color: "#225ad9" }
            GradientStop { position: 0.64; color: "#245edb" }
            GradientStop { position: 0.88; color: "#2663e2" }
            GradientStop { position: 1; color: "#1941a5" }
        }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.RightButton
            onClicked: Panels.toggle("taskmgr")
        }

        Rectangle {
            id: start

            readonly property bool down: Panels.open === "launcher" || hit.pressed
            width: 98
            height: parent.height
            topRightRadius: 12
            bottomRightRadius: 12
            gradient: Gradient {
                GradientStop { position: 0; color: start.down ? "#236323" : "#388433" }
                GradientStop { position: 0.08; color: start.down ? "#28742c" : "#89cc82" }
                GradientStop { position: 0.25; color: start.down ? "#338634" : "#4cae4c" }
                GradientStop { position: 0.54; color: start.down ? "#388e39" : "#389538" }
                GradientStop { position: 0.87; color: "#44a438" }
                GradientStop { position: 1; color: "#176421" }
            }

            Rectangle {
                anchors.fill: parent
                topRightRadius: 12
                bottomRightRadius: 12
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: "#32005400" }
                    GradientStop { position: 0.05; color: "transparent" }
                    GradientStop { position: 0.88; color: "transparent" }
                    GradientStop { position: 1; color: "#b0004500" }
                }
            }

            Image {
                x: 8
                y: 4
                width: 22
                height: 22
                source: "flag.svg"
            }

            Text {
                x: 33
                anchors.verticalCenter: parent.verticalCenter
                text: "start"
                color: "#ffffff"
                font.family: Luna.face
                font.pixelSize: 20
                font.italic: true
                font.bold: true
                style: Text.Raised
                styleColor: "#174117"
            }

            Rectangle {
                visible: hit.containsMouse && !start.down
                anchors.fill: parent
                topRightRadius: 12
                bottomRightRadius: 12
                color: "#28ffffaf"
            }

            MouseArea {
                id: hit

                anchors.fill: parent
                hoverEnabled: true
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => Panels.toggle(mouse.button === Qt.RightButton ? "lunapanel" : "launcher")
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
            visible: Settings.lunaQuick
            width: visible ? 24 : 0
            height: 22
            radius: 2
            color: areaDesk.containsMouse ? Luna.taskHot : "transparent"
            border.width: 1
            border.color: areaDesk.containsMouse ? "#a4c9ff" : "transparent"

            LunaIcon {
                anchors.centerIn: parent
                size: 16
                name: "user-desktop"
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
            spacing: 2

            Repeater {
                model: root.groups

                Rectangle {
                    id: task

                    required property var modelData
                    readonly property bool active: modelData.windows.some(top => top.activated)
                    readonly property bool hot: area.containsMouse
                    readonly property bool urgent: root.attention(modelData)

                    width: root.each
                    clip: true
                    height: 24
                    radius: 3
                    gradient: Gradient {
                        GradientStop { position: 0; color: task.active ? "#123684" : "#8ebeff" }
                        GradientStop { position: 0.13; color: task.urgent ? "#ffbe72" : task.active ? Luna.taskDown : task.hot ? Luna.taskHot : Luna.task }
                        GradientStop { position: 0.89; color: task.urgent ? "#fd8529" : task.active ? "#1e52b9" : task.hot ? Luna.taskHot : Luna.task }
                        GradientStop { position: 1; color: "#164ab1" }
                    }
                    border.width: 1
                    border.color: urgent ? "#ffb000" : active ? "#08285c" : "#1a50b8"

                    LunaIcon {
                        id: mark

                        x: 4
                        anchors.verticalCenter: parent.verticalCenter
                        size: 16
                        name: task.modelData.settings ? "preferences-system" : task.modelData.entry?.icon || task.modelData.name
                        app: task.modelData.entry?.id ?? ""
                    }

                    Text {
                        id: count

                        visible: task.modelData.windows.length > 1
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: task.modelData.windows.length + " ▴"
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
                        acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                        onClicked: mouse => {
                            if (mouse.button === Qt.MiddleButton) {
                                if (task.modelData.entry) {
                                    Panels.close();
                                    Search.launch(task.modelData.entry);
                                }
                            } else {
                                root.press(task.modelData, task, mouse.button === Qt.RightButton);
                            }
                        }
                    }

                    Accessible.role: Accessible.Button
                    Accessible.name: root.labeled(task.modelData)
                    Accessible.onPressAction: root.press(task.modelData, task)
                }
            }
        }

        Rectangle {
            id: trayWell

            anchors.right: parent.right
            width: trayRow.implicitWidth + clockWell.width + 14
            height: parent.height
            gradient: Gradient {
                GradientStop { position: 0; color: "#095bc9" }
                GradientStop { position: 0.07; color: "#20c5ff" }
                GradientStop { position: 0.22; color: "#129de9" }
                GradientStop { position: 0.82; color: "#0f91e6" }
                GradientStop { position: 1; color: "#095bc9" }
            }

            Rectangle {
                width: 2
                height: parent.height
                color: "#0c55b5"
            }

            Row {
                id: trayRow

                x: 10
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                Item {
                    id: speaker

                    width: 18
                    height: 18

                    LunaIcon {
                        anchors.centerIn: parent
                        size: 16
                        name: Audio.muted || Audio.volume <= 0 ? "audio-volume-muted" : "audio-volume-high"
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

                    LunaIcon {
                        anchors.centerIn: parent
                        size: 16
                        name: Net.online ? "network-wired" : "network-offline"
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
            visible: Settings.lunaClock
            width: visible ? clockText.implicitWidth + 16 : 0
            height: 22
            color: "transparent"

            SystemClock {
                id: clock

                precision: SystemClock.Minutes
            }

            Text {
                id: clockText

                anchors.centerIn: parent
                text: Qt.formatTime(clock.date, Settings.clock24 ? "HH:mm" : "h:mm AP")
                color: "#ffffff"
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: mouse => Panels.toggle(mouse.button === Qt.RightButton ? "center" : "lunadate")
            }
        }
    }
}
