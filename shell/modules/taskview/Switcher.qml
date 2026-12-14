import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "switcher"

    content: FocusScope {
        focus: true
        Keys.onReleased: event => {
            if (event.key === Qt.Key_Alt || event.key === Qt.Key_Meta)
                Windows.commit();
        }
        Keys.onTabPressed: Windows.cycle(1)
        Keys.onBacktabPressed: Windows.cycle(-1)
        Keys.onRightPressed: Windows.cycle(1)
        Keys.onLeftPressed: Windows.cycle(-1)
        Keys.onReturnPressed: Windows.commit()

        Panel {
            anchors.centerIn: parent
            width: Math.min(parent.width - 40, row.implicitWidth + 24)
            height: 200
            visible: Windows.ordered.length > 0

            Flickable {
                anchors.fill: parent
                anchors.margins: 12
                contentWidth: row.implicitWidth
                clip: true
                contentX: Math.max(0, Math.min(contentWidth - width, Windows.pick * 196 - width / 2 + 96))

                Row {
                    id: row

                    spacing: 4

                    Repeater {
                        model: Windows.ordered

                        Rectangle {
                            id: card

                            required property var modelData
                            required property int index
                            readonly property bool chosen: index === Windows.pick

                            width: 192
                            height: 176
                            radius: Theme.size.overlay
                            color: chosen ? Theme.alpha(Theme.c.onSurface, 0.08) : hover.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.05) : "transparent"
                            border.width: chosen ? 2 : 0
                            border.color: Theme.c.onSurface

                            Row {
                                x: 10
                                y: 8
                                width: parent.width - 20
                                spacing: 8

                                IconImage {
                                    implicitSize: 16
                                    asynchronous: true
                                    source: Quickshell.iconPath(Windows.entry(card.modelData)?.icon ?? card.modelData.app, "application-x-executable")
                                }

                                Label {
                                    width: parent.width - 24
                                    text: card.modelData.title || card.modelData.app
                                    elide: Text.ElideRight
                                    font.pixelSize: Theme.font.small + 1
                                }
                            }

                            Rectangle {
                                x: 10
                                y: 32
                                width: parent.width - 20
                                height: parent.height - 42
                                radius: Theme.size.control
                                color: Theme.alpha(Theme.c.onSurface, 0.05)
                                border.width: 1
                                border.color: Theme.stroke

                                IconImage {
                                    anchors.centerIn: parent
                                    implicitSize: 56
                                    visible: !shot.ready
                                    asynchronous: true
                                    source: Quickshell.iconPath(Windows.entry(card.modelData)?.icon ?? card.modelData.app, "application-x-executable")
                                }

                                Thumb {
                                    id: shot

                                    anchors.fill: parent
                                    anchors.margins: 1
                                    window: card.modelData.id
                                }

                                Label {
                                    anchors.bottom: parent.bottom
                                    anchors.right: parent.right
                                    anchors.margins: 6
                                    text: "Desktop " + card.modelData.workspace
                                    font.pixelSize: Theme.font.small - 1
                                    color: Theme.c.onSurfaceVariant
                                }
                            }

                            MouseArea {
                                id: hover

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    Windows.pick = card.index;
                                    Windows.commit();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
