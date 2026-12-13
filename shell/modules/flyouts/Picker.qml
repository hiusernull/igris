import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Overlay {
    id: root

    name: "emoji"
    when: Theme.fluent

    Binding {
        target: Panels
        property: "routes"
        value: Theme.fluent ? {
            ".": "emoji"
        } : {}
    }

    content: FocusScope {
        id: scope

        readonly property var groups: [["schedule", "Recent"], ["mood", "Smileys & Emotion"], ["waving_hand", "People & Body"], ["pets", "Animals & Nature"], ["restaurant", "Food & Drink"], ["flight", "Travel & Places"], ["sports_soccer", "Activities"], ["lightbulb", "Objects"], ["emoji_symbols", "Symbols"], ["flag", "Flags"]]
        property string group: Emoji.recent.length > 0 ? "Recent" : "Smileys & Emotion"
        readonly property var shown: {
            const q = find.text.trim().toLowerCase();
            if (q !== "")
                return Emoji.list.filter(e => e.name.includes(q)).slice(0, 200);
            if (group === "Recent")
                return Emoji.recent;
            return Emoji.list.filter(e => e.comment === group);
        }

        function pick(entry) {
            Emoji.copy(entry);
            Panels.close();
        }

        focus: true
        Component.onCompleted: Emoji.wanted = true

        Panel {
            x: parent.width - width - Theme.size.gap * 2
            y: Theme.bottom ? parent.height - height - Theme.size.gap * 2 : Theme.size.gap * 2
            width: 380
            height: 470

            Row {
                id: tabs

                x: Theme.size.pad
                y: Theme.size.pad
                spacing: 4

                Button {
                    icon: "mood"
                    active: true
                }

                Button {
                    icon: "content_paste"
                    onClicked: Panels.toggle("clipboard")
                }
            }

            Rectangle {
                id: box

                anchors.top: tabs.bottom
                anchors.topMargin: 10
                x: Theme.size.pad
                width: parent.width - Theme.size.pad * 2
                height: 36
                radius: Theme.size.control
                color: Theme.alpha(Theme.c.onSurface, 0.05)
                border.width: 1
                border.color: Theme.stroke

                Rectangle {
                    anchors.bottom: parent.bottom
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: parent.width - 2
                    height: find.activeFocus ? 2 : 1
                    color: find.activeFocus ? Theme.c.primary : Theme.alpha(Theme.c.onSurface, 0.35)
                }

                Icon {
                    id: lens

                    x: 10
                    anchors.verticalCenter: parent.verticalCenter
                    name: "search"
                    size: 16
                    color: Theme.c.onSurfaceVariant
                }

                TextInput {
                    id: find

                    anchors.left: lens.right
                    anchors.right: parent.right
                    anchors.leftMargin: 8
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    focus: true
                    clip: true
                    color: Theme.c.onSurface
                    font.family: Theme.font.sans
                    font.pixelSize: Theme.font.body
                    onTextChanged: grid.currentIndex = 0
                    Keys.onReturnPressed: if (scope.shown[grid.currentIndex])
                        scope.pick(scope.shown[grid.currentIndex])
                    Keys.onRightPressed: grid.moveCurrentIndexRight()
                    Keys.onLeftPressed: grid.moveCurrentIndexLeft()
                    Keys.onDownPressed: grid.moveCurrentIndexDown()
                    Keys.onUpPressed: grid.moveCurrentIndexUp()

                    Label {
                        visible: find.text === ""
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Search emoji"
                        color: Theme.c.onSurfaceVariant
                    }
                }
            }

            Label {
                id: heading

                anchors.top: box.bottom
                anchors.topMargin: 12
                x: Theme.size.pad + 2
                text: find.text !== "" ? "Results" : scope.group
                font.pixelSize: Theme.font.small + 1
                font.weight: Font.DemiBold
            }

            GridView {
                id: grid

                anchors.top: heading.bottom
                anchors.topMargin: 6
                anchors.bottom: bar.top
                anchors.bottomMargin: 6
                x: Theme.size.pad
                width: parent.width - Theme.size.pad * 2
                cellWidth: width / 9
                cellHeight: cellWidth
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                model: scope.shown

                delegate: Rectangle {
                    id: cell

                    required property var modelData
                    required property int index

                    width: grid.cellWidth
                    height: grid.cellHeight
                    radius: Theme.size.control
                    color: hit.containsMouse || GridView.isCurrentItem ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

                    Text {
                        anchors.centerIn: parent
                        text: cell.modelData.emoji
                        font.pixelSize: 22
                    }

                    MouseArea {
                        id: hit

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: scope.pick(cell.modelData)
                    }
                }

                Label {
                    anchors.centerIn: parent
                    visible: scope.shown.length === 0
                    text: scope.group === "Recent" && find.text === "" ? "Emoji you pick show up here" : "No emoji found"
                    color: Theme.c.onSurfaceVariant
                }
            }

            Rectangle {
                id: bar

                anchors.bottom: parent.bottom
                width: parent.width
                height: 44
                color: Theme.alpha(Theme.c.onSurface, 0.04)
                bottomLeftRadius: Theme.size.overlay
                bottomRightRadius: Theme.size.overlay

                Row {
                    anchors.centerIn: parent
                    spacing: 2

                    Repeater {
                        model: scope.groups

                        Rectangle {
                            required property var modelData

                            width: 34
                            height: 34
                            radius: Theme.size.control
                            color: tab.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

                            Icon {
                                anchors.centerIn: parent
                                name: parent.modelData[0]
                                size: 18
                                color: scope.group === parent.modelData[1] && find.text === "" ? Theme.c.primary : Theme.c.onSurfaceVariant
                            }

                            Rectangle {
                                visible: scope.group === parent.modelData[1] && find.text === ""
                                anchors.bottom: parent.bottom
                                anchors.horizontalCenter: parent.horizontalCenter
                                width: 14
                                height: 3
                                radius: 2
                                color: Theme.c.primary
                            }

                            MouseArea {
                                id: tab

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    find.text = "";
                                    scope.group = parent.modelData[1];
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
