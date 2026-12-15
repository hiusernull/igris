import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services
import "../../lib/keys.js" as Parser

Overlay {
    name: "keys"
    dim: !Theme.mac

    content: FocusScope {
        focus: true

        Panel {
            id: panel

            readonly property var binds: Parser.parse(source.text() + "\n" + profileKeys.text())
            readonly property var groups: ["Shell", "Apps", "Theme", "Windows", "Workspaces", "Sway"].filter(g => binds.some(b => b.group === g))

            anchors.centerIn: parent
            anchors.verticalCenterOffset: Theme.mac ? -44 : 0
            width: Math.min(parent.width, 1000)
            height: Math.min(parent.height - (Theme.mac ? 92 : 0), flow.implicitHeight + 70 + Theme.size.pad * 2)
            focus: true

            FileView {
                id: source

                path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/sway/config"
                printErrors: false
            }

            FileView {
                id: profileKeys

                path: Theme.state + "/igris/generated/keys"
                printErrors: false
            }

            Header {
                id: heading

                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.size.pad
                title: "Keyboard shortcuts"
                detail: Theme.mac ? "Super is the Command key in Igris." : "Read from your sway config"
            }

            Flickable {
                anchors.top: heading.bottom
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.margins: Theme.size.pad
                contentHeight: flow.implicitHeight
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Flow {
                    id: flow

                    width: parent.width
                    spacing: Theme.size.pad

                    Repeater {
                        model: panel.groups

                        Column {
                            id: block

                            required property string modelData

                            width: Theme.mac && flow.width < 810 ? flow.width : (flow.width - Theme.size.pad) / 2
                            spacing: 2

                            Label {
                                text: block.modelData
                                bottomPadding: 4
                                color: Theme.mac ? Theme.c.onSurface : Theme.c.primary
                                font.pixelSize: Theme.mac ? Theme.font.body : Theme.font.small
                                font.weight: Font.DemiBold
                            }

                            Repeater {
                                model: panel.binds.filter(b => b.group === block.modelData)

                                Item {
                                    required property var modelData

                                    width: block.width
                                    height: Theme.mac ? Math.max(26, Theme.font.body + 7) : 26

                                    Label {
                                        anchors.left: parent.left
                                        anchors.right: combo.left
                                        anchors.rightMargin: 8
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: parent.modelData.text
                                    }

                                    Label {
                                        id: combo

                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: Theme.mac ? parent.modelData.keys.replace(/Super/g, "⌘") : parent.modelData.keys
                                        color: Theme.c.onSurfaceVariant
                                        font.family: Theme.font.mono
                                        font.pixelSize: Theme.font.small
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
