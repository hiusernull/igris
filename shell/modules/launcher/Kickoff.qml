import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "launcher"
    when: Theme.style === "kde"

    content: FocusScope {
        focus: true
        Keys.onEscapePressed: Panels.close()

        Panel {
            id: menu

            readonly property var groups: [
                {
                    key: "favorites",
                    name: "Favorites",
                    icon: "star"
                },
                {
                    key: "all",
                    name: "All Applications",
                    icon: "apps"
                },
                {
                    key: "Development",
                    name: "Development",
                    icon: "code"
                },
                {
                    key: "Graphics",
                    name: "Graphics",
                    icon: "palette"
                },
                {
                    key: "Network",
                    name: "Internet",
                    icon: "public"
                },
                {
                    key: "AudioVideo",
                    name: "Multimedia",
                    icon: "movie"
                },
                {
                    key: "Office",
                    name: "Office",
                    icon: "description"
                },
                {
                    key: "Settings",
                    name: "Settings",
                    icon: "tune"
                },
                {
                    key: "System",
                    name: "System",
                    icon: "memory"
                },
                {
                    key: "Utility",
                    name: "Utilities",
                    icon: "construction"
                }
            ]
            property string group: "favorites"
            property int index: 0
            readonly property var apps: Search.apps.slice().sort((a, b) => a.name.localeCompare(b.name))
            readonly property var shown: input.text.trim() !== "" ? Search.find(input.text, 40) : group === "favorites" ? Settings.pinned.map(id => apps.find(a => a.id === id)).filter(a => a) : group === "all" ? apps : apps.filter(a => (a.categories ?? []).includes(group))

            anchors.left: parent.left
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            width: 660
            height: 540
            radius: Theme.size.radius
            onGroupChanged: index = 0

            Row {
                id: head

                x: 14
                y: 12
                width: parent.width - 28
                height: 44
                spacing: 12

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 36
                    height: 36
                    radius: 18
                    color: Theme.c.primaryContainer

                    Icon {
                        anchors.centerIn: parent
                        text: "person"
                        fill: 1
                        color: Theme.c.onPrimaryContainer
                    }
                }

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    width: 150
                    text: Quickshell.env("USER")
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - 210
                    height: 34
                    radius: Theme.size.radius - 4
                    color: Theme.c.surfaceContainerLowest
                    border.width: 1
                    border.color: input.activeFocus ? Theme.c.primary : Theme.c.outlineVariant

                    Icon {
                        id: glass

                        anchors.left: parent.left
                        anchors.leftMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: "search"
                        size: 18
                        color: Theme.c.onSurfaceVariant
                    }

                    TextInput {
                        id: input

                        anchors.left: glass.right
                        anchors.right: parent.right
                        anchors.leftMargin: 6
                        anchors.rightMargin: 8
                        anchors.verticalCenter: parent.verticalCenter
                        focus: true
                        clip: true
                        color: Theme.c.onSurface
                        font.family: Theme.font.sans
                        font.pixelSize: Theme.font.body
                        onTextChanged: menu.index = 0
                        Keys.onDownPressed: menu.index = Math.min(menu.shown.length - 1, menu.index + 1)
                        Keys.onUpPressed: menu.index = Math.max(0, menu.index - 1)
                        Keys.onReturnPressed: Search.accept(text, menu.shown[menu.index])
                        Component.onCompleted: {
                            text = Panels.query;
                            Panels.query = "";
                        }

                        Label {
                            visible: input.text === ""
                            anchors.verticalCenter: parent.verticalCenter
                            text: "Search…"
                            color: Theme.c.onSurfaceVariant
                        }
                    }
                }
            }

            Rectangle {
                id: rule

                anchors.top: head.bottom
                anchors.topMargin: 10
                width: parent.width
                height: 1
                color: Theme.c.outlineVariant
            }

            Column {
                id: side

                anchors.top: rule.bottom
                anchors.topMargin: 6
                x: 6
                width: 200
                spacing: 1
                visible: input.text === ""

                Repeater {
                    model: menu.groups

                    Rectangle {
                        id: item

                        required property var modelData

                        width: side.width
                        height: 34
                        radius: Theme.size.radius - 4
                        color: menu.group === modelData.key ? Theme.alpha(Theme.c.primary, 0.22) : groupArea.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"

                        Row {
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 10

                            Icon {
                                anchors.verticalCenter: parent.verticalCenter
                                text: item.modelData.icon
                                size: 18
                                color: menu.group === item.modelData.key ? Theme.c.primary : Theme.c.onSurfaceVariant
                            }

                            Label {
                                anchors.verticalCenter: parent.verticalCenter
                                text: item.modelData.name
                            }
                        }

                        MouseArea {
                            id: groupArea

                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: menu.group = item.modelData.key
                            onClicked: menu.group = item.modelData.key
                        }
                    }
                }
            }

            Rectangle {
                visible: side.visible
                anchors.top: rule.bottom
                anchors.bottom: foot.top
                x: side.width + 12
                width: 1
                color: Theme.alpha(Theme.c.outlineVariant, 0.6)
            }

            ListView {
                id: list

                anchors.top: rule.bottom
                anchors.topMargin: 6
                anchors.bottom: foot.top
                anchors.right: parent.right
                anchors.rightMargin: 6
                x: side.visible ? side.width + 18 : 6
                width: parent.width - x - 6
                clip: true
                model: menu.shown
                currentIndex: menu.index
                boundsBehavior: Flickable.StopAtBounds

                delegate: Rectangle {
                    id: row

                    required property var modelData
                    required property int index

                    width: list.width
                    height: 44
                    radius: Theme.size.radius - 4
                    color: row.index === menu.index ? Theme.alpha(Theme.c.primary, 0.22) : "transparent"

                    IconImage {
                        id: art

                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 30
                        asynchronous: true
                        visible: !row.modelData.glyph && !row.modelData.emoji
                        source: visible ? Quickshell.iconPath(row.modelData.icon ?? "", "application-x-executable") : ""
                    }

                    Text {
                        visible: !art.visible
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        width: 30
                        horizontalAlignment: Text.AlignHCenter
                        text: row.modelData.emoji ?? row.modelData.glyph ?? ""
                        font.family: row.modelData.emoji ? "Noto Color Emoji" : Theme.font.icon
                        font.pixelSize: 24
                        color: Theme.c.primary
                    }

                    Column {
                        anchors.left: art.right
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter

                        Label {
                            width: parent.width
                            text: row.modelData.name
                            elide: Text.ElideRight
                        }

                        Label {
                            width: parent.width
                            text: row.modelData.comment ?? ""
                            visible: text !== ""
                            elide: Text.ElideRight
                            font.pixelSize: Theme.font.small
                            color: Theme.c.onSurfaceVariant
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: menu.index = row.index
                        onClicked: Search.launch(row.modelData)
                    }
                }
            }

            Rectangle {
                id: foot

                anchors.bottom: parent.bottom
                width: parent.width
                height: 48
                color: Theme.alpha(Theme.c.onSurface, 0.04)
                radius: Theme.size.radius

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 4

                    Repeater {
                        model: [
                            {
                                name: "Sleep",
                                icon: "bedtime",
                                run: ["systemctl", "suspend"]
                            },
                            {
                                name: "Restart",
                                icon: "restart_alt",
                                run: ["systemctl", "reboot"]
                            },
                            {
                                name: "Shut Down",
                                icon: "power_settings_new",
                                run: ["systemctl", "poweroff"]
                            }
                        ]

                        Button {
                            required property var modelData

                            text: modelData.name
                            icon: modelData.icon
                            onClicked: {
                                Panels.close();
                                Quickshell.execDetached(modelData.run);
                            }
                        }
                    }

                    Button {
                        text: "Leave…"
                        icon: "logout"
                        onClicked: Panels.toggle("session")
                    }
                }
            }
        }
    }
}
