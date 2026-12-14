import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services
import "../../lib/xp.js" as Xp

Overlay {
    name: "session"
    when: Theme.style === "xp"
    dim: true

    content: FocusScope {
        id: root

        readonly property var pal: Xp.palette(Theme.mode, Settings.contrast, Theme.c)
        property int selected: Panels.target === "logoff" ? 3 : 1
        property int armed: -1

        readonly property var primaryActions: [
            {
                name: "Stand By",
                icon: "bedtime",
                topColor: "#f3c146",
                lowColor: "#d9920d",
                key: Qt.Key_S,
                confirm: false,
                run: () => {
                    Panels.locked = true;
                    Quickshell.execDetached(["systemctl", "suspend"]);
                }
            },
            {
                name: "Turn Off",
                icon: "power_settings_new",
                topColor: "#ee6b52",
                lowColor: "#c93118",
                key: Qt.Key_U,
                confirm: true,
                run: () => Quickshell.execDetached(["systemctl", "poweroff"])
            },
            {
                name: "Restart",
                icon: "restart_alt",
                topColor: "#63c464",
                lowColor: "#2f8f31",
                key: Qt.Key_R,
                confirm: true,
                run: () => Quickshell.execDetached(["systemctl", "reboot"])
            }
        ]

        readonly property var secondaryActions: [
            {
                name: "Log Off",
                icon: "logout",
                topColor: "#f0b438",
                lowColor: "#cc840e",
                key: Qt.Key_L,
                confirm: true,
                run: () => Quickshell.execDetached(["swaymsg", "exit"])
            },
            {
                name: "Lock",
                icon: "lock",
                topColor: "#5b9bf8",
                lowColor: "#2560d4",
                key: Qt.Key_K,
                confirm: false,
                run: () => Panels.locked = true
            }
        ]

        readonly property var allActions: primaryActions.concat(secondaryActions)

        function trigger(idx) {
            selected = idx;
            const act = allActions[idx];
            if (!act)
                return;
            if (act.confirm && armed !== idx) {
                armed = idx;
                disarm.restart();
                return;
            }
            Panels.target = null;
            Panels.close();
            act.run();
        }

        focus: true
        onSelectedChanged: if (selected !== armed)
            armed = -1
        Keys.onEscapePressed: {
            Panels.target = null;
            Panels.close();
        }
        Keys.onLeftPressed: selected = (selected + allActions.length - 1) % allActions.length
        Keys.onRightPressed: selected = (selected + 1) % allActions.length
        Keys.onTabPressed: selected = (selected + 1) % allActions.length
        Keys.onReturnPressed: trigger(selected)
        Keys.onEnterPressed: trigger(selected)
        Keys.onPressed: event => {
            const idx = allActions.findIndex(a => a.key === event.key);
            if (idx >= 0) {
                trigger(idx);
                event.accepted = true;
            }
        }

        Timer {
            id: disarm

            interval: 4000
            onTriggered: root.armed = -1
        }

        Rectangle {
            id: dialog

            anchors.centerIn: parent
            width: Math.min(parent.width - 24, 360)
            height: 252
            radius: 4
            color: root.pal.sessionBand
            border.width: 2
            border.color: "#001f66"
            clip: true

            MouseArea {
                anchors.fill: parent
            }

            Rectangle {
                id: topBand

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 44
                color: root.pal.sessionBand

                Text {
                    x: 16
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Turn off computer"
                    color: root.pal.sessionText
                    font.family: Theme.font.sans
                    font.pixelSize: Math.round(17 * Theme.font.zoom)
                    font.bold: true
                }

                Grid {
                    anchors.right: parent.right
                    anchors.rightMargin: 16
                    anchors.verticalCenter: parent.verticalCenter
                    columns: 2
                    spacing: 2

                    Rectangle { width: 8; height: 8; radius: 1; color: "#f35325" }
                    Rectangle { width: 8; height: 8; radius: 1; color: "#81bc06" }
                    Rectangle { width: 8; height: 8; radius: 1; color: "#05a6f0" }
                    Rectangle { width: 8; height: 8; radius: 1; color: "#ffba08" }
                }
            }

            Rectangle {
                id: topRule

                anchors.top: topBand.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 2
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: "#5c88e0" }
                    GradientStop { position: 0.5; color: "#ffffff" }
                    GradientStop { position: 1.0; color: "#5c88e0" }
                }
            }

            Rectangle {
                id: midBody

                anchors.top: topRule.bottom
                anchors.bottom: bottomBand.top
                anchors.left: parent.left
                anchors.right: parent.right
                gradient: Gradient {
                    GradientStop { position: 0.0; color: root.pal.sessionBodyTop }
                    GradientStop { position: 1.0; color: root.pal.sessionBodyLow }
                }

                Row {
                    id: mainRow

                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 22
                    spacing: 28

                    Repeater {
                        model: root.primaryActions

                        Item {
                            id: btn

                            required property var modelData
                            required property int index
                            readonly property bool chosen: root.selected === index
                            readonly property bool isArmed: root.armed === index

                            width: 78
                            height: 76

                            Column {
                                anchors.centerIn: parent
                                spacing: 7

                                Rectangle {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    width: 42
                                    height: 42
                                    radius: 5
                                    border.width: btn.chosen || btnHit.containsMouse ? 2 : 1
                                    border.color: btn.isArmed ? "#ffe066" : "#ffffff"
                                    gradient: Gradient {
                                        GradientStop { position: 0.0; color: btn.modelData.topColor }
                                        GradientStop { position: 1.0; color: btn.modelData.lowColor }
                                    }

                                    Icon {
                                        anchors.centerIn: parent
                                        name: btn.modelData.icon
                                        size: 24
                                        color: "#ffffff"
                                    }
                                }

                                Text {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    text: btn.isArmed ? "Confirm?" : btn.modelData.name
                                    color: root.pal.sessionText
                                    font.family: Theme.font.sans
                                    font.pixelSize: Math.round(12 * Theme.font.zoom)
                                    font.bold: btn.chosen || btn.isArmed
                                    font.underline: btn.chosen || btnHit.containsMouse
                                }
                            }

                            MouseArea {
                                id: btnHit

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: root.selected = btn.index
                                onClicked: root.trigger(btn.index)
                            }
                        }
                    }
                }

                Row {
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.top: mainRow.bottom
                    anchors.topMargin: 10
                    spacing: 16

                    Repeater {
                        model: root.secondaryActions

                        Rectangle {
                            id: secBtn

                            required property var modelData
                            required property int index
                            readonly property int actionIdx: root.primaryActions.length + index
                            readonly property bool chosen: root.selected === actionIdx
                            readonly property bool isArmed: root.armed === actionIdx

                            width: secRow.implicitWidth + 18
                            height: 26
                            radius: 3
                            color: secBtn.chosen || secHit.containsMouse ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.16)
                            border.width: 1
                            border.color: secBtn.isArmed ? "#ffe066" : Qt.rgba(1, 1, 1, 0.45)

                            Row {
                                id: secRow

                                anchors.centerIn: parent
                                spacing: 6

                                Icon {
                                    anchors.verticalCenter: parent.verticalCenter
                                    name: secBtn.modelData.icon
                                    size: 15
                                    color: "#ffffff"
                                }

                                Text {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: secBtn.isArmed ? "Confirm " + secBtn.modelData.name : secBtn.modelData.name
                                    color: root.pal.sessionText
                                    font.family: Theme.font.sans
                                    font.pixelSize: Math.round(11 * Theme.font.zoom)
                                    font.bold: secBtn.chosen || secBtn.isArmed
                                }
                            }

                            MouseArea {
                                id: secHit

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onEntered: root.selected = secBtn.actionIdx
                                onClicked: root.trigger(secBtn.actionIdx)
                            }
                        }
                    }
                }

                Text {
                    visible: root.armed >= 0
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 6
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.armed >= 0 ? "Click again or press Enter to confirm " + root.allActions[root.armed].name : ""
                    color: "#fff3b0"
                    font.family: Theme.font.sans
                    font.pixelSize: Math.round(11 * Theme.font.zoom)
                    font.bold: true
                }
            }

            Rectangle {
                id: bottomBand

                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 44
                color: root.pal.sessionBand

                Rectangle {
                    anchors.right: parent.right
                    anchors.rightMargin: 14
                    anchors.verticalCenter: parent.verticalCenter
                    width: 78
                    height: 26
                    radius: 3
                    border.width: 1
                    border.color: root.pal.buttonBorder
                    gradient: Gradient {
                        GradientStop { position: 0.0; color: cancelHit.pressed ? root.pal.buttonLow : root.pal.buttonTop }
                        GradientStop { position: 1.0; color: root.pal.buttonLow }
                    }

                    Text {
                        anchors.centerIn: parent
                        text: "Cancel"
                        color: root.pal.buttonText
                        font.family: Theme.font.sans
                        font.pixelSize: Math.round(12 * Theme.font.zoom)
                    }

                    MouseArea {
                        id: cancelHit

                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            Panels.target = null;
                            Panels.close();
                        }
                    }
                }
            }
        }
    }
}
