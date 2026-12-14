import QtQuick
import Quickshell
import qs.components
import qs.services
import qs.theme

Column {
    id: root

    signal navigate(string page)
    readonly property bool dark: Theme.mode === "dark"
    readonly property color active: Theme.macAccent
    spacing: 15

    component Group: Rectangle {
        width: root.width
        radius: 15
        color: Theme.macCard
        border.color: Theme.stroke
    }

    component Line: Item {
        required property string label
        property bool last: false
        property int inset: 80
        width: parent.width
        height: Math.max(43, Theme.font.body + 19)
        Label {
            x: 15
            height: parent.height
            width: parent.width - parent.inset
            text: parent.label
        }
        Rectangle {
            x: 15
            width: parent.width - 30
            anchors.bottom: parent.bottom
            height: 1
            color: Theme.stroke
            visible: !parent.last
        }
    }

    component Option: Line {
        id: option
        required property bool checked
        signal change()

        Switch {
            anchors.right: parent.right
            anchors.rightMargin: 15
            anchors.verticalCenter: parent.verticalCenter
            checked: option.checked
            onToggled: option.change()
        }
        MouseArea {
            anchors.fill: parent
            onClicked: option.change()
        }
    }

    component Link: Line {
        signal follow()
        Icon {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            name: "chevron_right"
            color: Theme.c.onSurfaceVariant
        }
        ActionArea {
            label: parent.label
            onInvoke: parent.follow()
        }
    }

    Group {
        height: Math.max(111, 88 + Theme.font.body)
        Label {
            x: 15
            y: 15
            visible: root.width > 360 + 9 * Theme.font.body
            text: "Appearance"
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 20
            anchors.verticalCenter: parent.verticalCenter
            spacing: 15

            Repeater {
                model: ["Light", "Dark", "Liquid Glass"]
                Column {
                    id: choice
                    required property string modelData
                    readonly property bool night: modelData === "Dark"
                    readonly property bool liquid: modelData === "Liquid Glass"
                    readonly property bool chosen: liquid ? Mac.liquid : !Mac.liquid && night === root.dark
                    spacing: 6
                    Rectangle {
                        id: preview
                        width: Math.min(Math.max(99, Theme.font.body * 6), Math.max(48, (root.width - (root.width > 360 + 9 * Theme.font.body ? 165 : 70)) / 3))
                        height: 63
                        radius: 12
                        border.width: 3
                        border.color: choice.chosen ? root.active : "transparent"
                        color: "transparent"

                        Rectangle {
                            anchors.fill: parent
                            anchors.margins: 5
                            radius: 7
                            gradient: Gradient {
                                GradientStop { position: 0; color: choice.liquid ? "#55443b" : choice.night ? "#1a2464" : "#47bafa" }
                                GradientStop { position: 1; color: choice.liquid ? "#e4dacf" : choice.night ? "#4e358c" : "#b3c2ff" }
                            }
                            Rectangle {
                                x: 7
                                y: 7
                                width: parent.width * 0.66
                                height: 35
                                radius: 5
                                color: choice.liquid ? "#69544655" : choice.night ? "#565867" : "#eff1f5"
                                Row {
                                    x: 4
                                    y: 4
                                    spacing: 2
                                    Repeater {
                                        model: ["#ff5755", "#ffb931", "#25c55d"]
                                        Rectangle {
                                            required property string modelData
                                            width: 4
                                            height: 4
                                            radius: 2
                                            color: modelData
                                        }
                                    }
                                }
                            }
                            Rectangle {
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.margins: 6
                                width: parent.width * 0.63
                                height: 30
                                radius: 5
                                color: choice.liquid ? "#60ffffff" : choice.night ? "#21222a" : "#ffffff"
                                border.color: choice.liquid ? "#d0ffffff" : "#23000000"
                                Rectangle {
                                    y: 6
                                    x: 5
                                    width: parent.width * 0.64
                                    height: 4
                                    radius: 2
                                    color: root.active
                                }
                                Rectangle {
                                    y: 15
                                    x: 5
                                    width: parent.width * 0.81
                                    height: 3
                                    radius: 2
                                    color: choice.night ? "#656571" : "#d7dae0"
                                }
                            }
                        }
                        ActionArea {
                            label: choice.modelData
                            onInvoke: {
                                Mac.liquid = choice.liquid;
                                if (!choice.liquid && root.dark !== choice.night)
                                    Quickshell.execDetached(["igris", "mode", choice.modelData.toLowerCase()]);
                            }
                        }
                    }
                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: preview.width
                        horizontalAlignment: Text.AlignHCenter
                        font.pixelSize: Math.min(Theme.font.body, width / 6.15)
                        text: choice.modelData
                    }
                }
            }
        }
    }

    Group {
        height: options.implicitHeight
        Column {
            id: options
            width: parent.width
            Line {
                label: "Accent color"
                inset: palette.width + 36
                Row {
                    id: palette
                    anchors.right: parent.right
                    anchors.rightMargin: 15
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 5
                    Repeater {
                        model: ["#087afb", "#ae53da", "#f02f86", "#ef4240", "#fb8c19", "#f9c02a", "#34bf58", "#86868b"]
                        Rectangle {
                            id: swatch
                            required property string modelData
                            width: Math.max(10, Math.min(22, (root.width - 175) / 8))
                            height: width
                            radius: width / 2
                            color: modelData
                            border.color: "#14000000"
                            Rectangle {
                                visible: root.active === swatch.color
                                anchors.centerIn: parent
                                width: parent.width * 0.36
                                height: width
                                radius: width / 2
                                color: "white"
                            }
                            ActionArea {
                                label: "Accent " + swatch.modelData
                                onInvoke: {
                                    const hex = swatch.modelData;
                                    Settings.accent = hex;
                                    Settings.accentRecent = [hex].concat(Settings.accentRecent.filter(c => c !== hex)).slice(0, 5);
                                    Quickshell.execDetached(["igris", "color", hex]);
                                }
                            }
                        }
                    }
                }
            }
            Option {
                label: "Reduce transparency"
                checked: !Settings.transparency
                onChange: Settings.transparency = !Settings.transparency
            }
            Line {
                visible: Settings.transparency
                label: "Panel opacity"
                inset: 172
                Stepper {
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    value: Settings.opacity
                    from: 50
                    to: 100
                    step: 2
                    suffix: "%"
                    onMoved: v => Settings.opacity = v
                }
            }
            Option {
                label: "Reduce motion"
                checked: !Settings.animations
                last: true
                onChange: Settings.animations = !Settings.animations
            }
        }
    }

    Label {
        text: "Desktop & Dock"
        font.weight: Font.DemiBold
    }

    Group {
        height: desktop.implicitHeight
        Column {
            id: desktop
            width: parent.width
            Option {
                label: "Dock magnification"
                checked: Mac.magnify
                onChange: Mac.magnify = !Mac.magnify
            }
            Option {
                label: "Show Dock"
                checked: Mac.showDock
                onChange: Mac.showDock = !Mac.showDock
            }
            Link {
                visible: Mac.liquid
                label: "Use Dune wallpaper"
                onFollow: Mac.backdrop("dune")
            }
            Link {
                label: "Wallpaper"
                onFollow: root.navigate("personalization")
            }
            Link {
                label: "Desktop profiles"
                last: true
                onFollow: root.navigate("themes")
            }
        }
    }
}
