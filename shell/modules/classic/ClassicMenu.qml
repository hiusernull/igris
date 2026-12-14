import QtQuick

Bevel {
    id: menu
    property var entries: []
    property bool branded: false
    property int picked: -1
    property int maximum: parent.height
    property int rowHeight: branded ? 34 : 20
    readonly property var current: entries[picked]
    readonly property int offset: 3 + picked * rowHeight - list.contentY + entries.slice(0, picked).filter(e => e.divider).length * 5
    signal highlighted(int item)
    signal activated(int item)

    width: branded ? 178 : 211
    height: Math.min(maximum, 6 + entries.length * rowHeight + entries.filter(e => e.divider).length * 5)

    onPickedChanged: if (picked >= 0 && list.count > picked)
        list.positionViewAtIndex(picked, ListView.Contain)

    Rectangle {
        visible: menu.branded
        x: 3
        y: 3
        width: 22
        height: parent.height - 6
        clip: true
        gradient: Gradient {
            GradientStop { position: 0; color: "#000000" }
            GradientStop { position: 0.65; color: "#000080" }
            GradientStop { position: 1; color: "#0000ff" }
        }

        Row {
            x: 1
            y: parent.height - 5
            transformOrigin: Item.TopLeft
            rotation: -90
            ClassicText {
                text: "Windows"
                font.pixelSize: 18
                font.bold: true
                color: "white"
            }
            ClassicText {
                text: "2000"
                font.pixelSize: 18
                color: "white"
            }
            ClassicText {
                y: 3
                text: " Professional"
                font.pixelSize: 14
                color: "white"
            }
        }
    }

    ListView {
        id: list
        x: menu.branded ? 25 : 3
        y: 3
        width: menu.width - x - 3
        height: menu.height - 6
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        model: menu.entries

        delegate: Item {
            id: line
            required property int index
            required property var modelData
            readonly property bool active: index === menu.picked
            width: list.width
            height: menu.rowHeight + (modelData.divider ? 5 : 0)

            Bevel {
                visible: !!line.modelData.divider
                x: 2
                y: 1
                width: parent.width - 4
                height: 2
                thin: true
                sunken: true
            }

            Rectangle {
                anchors.bottom: parent.bottom
                width: parent.width
                height: menu.rowHeight
                color: line.active ? "#0a246a" : "transparent"

                ClassicIcon {
                    x: 4
                    anchors.verticalCenter: parent.verticalCenter
                    size: menu.branded ? 32 : 16
                    icon: line.modelData.icon ?? ""
                    app: line.modelData.app?.icon ?? ""
                }

                ClassicText {
                    x: menu.branded ? 44 : 26
                    width: parent.width - x - 14
                    height: parent.height
                    text: line.modelData.name
                    color: line.active ? "white" : "black"
                    elide: Text.ElideRight
                }

                Column {
                    visible: !!line.modelData.children
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    Repeater {
                        model: [1, 2, 3, 4, 3, 2, 1]
                        Rectangle {
                            required property int modelData
                            width: modelData
                            height: 1
                            color: line.active ? "white" : "black"
                        }
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onPositionChanged: menu.highlighted(line.index)
                    onClicked: menu.activated(line.index)
                }
            }
        }
    }
}
