import QtQuick
import qs.components
import qs.services
import qs.theme

Column {
    spacing: 14

    Repeater {
        model: [["about", "update", "storage"], ["time", "apps/Startup", "clipboard"], ["personalization/Fonts", "personalization/Lock screen", "themes"]]

        Rectangle {
            id: group
            required property var modelData
            width: parent.width
            height: rows.implicitHeight
            radius: 14
            color: Theme.macCard
            border.color: Theme.stroke

            Column {
                id: rows
                width: parent.width
                Repeater {
                    model: group.modelData
                    Rectangle {
                        id: row
                        required property string modelData
                        required property int index
                        readonly property var entry: Mac.catalog.find(p => p.path === modelData)
                        width: parent.width
                        height: Math.max(44, Theme.font.body + 21)
                        radius: group.radius
                        color: hit.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"
                        Rectangle {
                            x: 13
                            anchors.verticalCenter: parent.verticalCenter
                            width: 24
                            height: width
                            radius: 6
                            color: row.entry.color
                            Icon { anchors.centerIn: parent; name: row.entry.icon; color: "white"; size: 17 }
                        }
                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            x: 49
                            width: parent.width - x - 35
                            text: row.entry.name
                        }
                        Icon {
                            anchors.verticalCenter: parent.verticalCenter
                            x: parent.width - 31
                            name: "chevron_right"
                            color: Theme.c.onSurfaceVariant
                        }
                        Rectangle {
                            visible: row.index > 0
                            x: 49
                            width: parent.width - x - 12
                            height: 1
                            color: Theme.stroke
                        }
                        MouseArea {
                            id: hit
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: Panels.settings(row.modelData)
                        }
                    }
                }
            }
        }
    }
}
