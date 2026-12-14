import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    property int pointer: 24

    spacing: Theme.fluent ? 3 : 6
    Component.onCompleted: read.running = true

    Process {
        id: read

        command: ["igris", "pointer"]
        stdout: StdioCollector {
            onStreamFinished: root.pointer = parseInt(text) || 24
        }
    }

    Label {
        bottomPadding: 4
        text: "Vision"
        font.weight: Font.DemiBold
    }

    Entry {
        id: contrast

        readonly property var keys: ["", "aquatic", "desert", "dusk", "night"]

        width: root.width
        card: true
        icon: "contrast"
        title: "Contrast themes"
        detail: "Color themes for low vision and light sensitivity, applied to the shell"
        interactive: false

        Choice {
            options: ["None", "Aquatic", "Desert", "Dusk", "Night sky"]
            current: Math.max(0, contrast.keys.indexOf(Settings.contrast))
            onPicked: index => Settings.contrast = contrast.keys[index]
        }
    }

    Rectangle {
        width: root.width
        height: Theme.mac ? sample.implicitHeight + 32 : 132
        radius: Theme.size.radius
        color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
        border.width: 1
        border.color: Theme.stroke

        Column {
            id: sample
            x: 20
            y: 16
            width: parent.width - 40
            spacing: 10

            Row {
                width: parent.width
                spacing: 16

                Icon {
                    name: "text_fields"
                    size: 20
                }

                Column {
                    width: parent.width - (Theme.mac ? 147 : 220)

                    Label {
                        text: "Text size"
                    }

                    Label {
                        width: Theme.mac ? parent.width : implicitWidth
                        wrapMode: Theme.mac ? Text.Wrap : Text.NoWrap
                        text: "Changes the text size in the shell"
                        color: Theme.c.onSurfaceVariant
                        font.pixelSize: Theme.font.small + 1
                    }
                }

                Label {
                    width: Theme.mac ? 95 : 160
                    horizontalAlignment: Text.AlignRight
                    text: Settings.textSize + "%"
                    color: Theme.c.onSurfaceVariant
                }
            }

            Slider {
                width: parent.width
                value: (Settings.textSize - 100) / 125
                onMoved: v => Settings.textSize = Math.round((100 + v * 125) / 5) * 5
            }

            Label {
                width: parent.width
                elide: Text.ElideRight
                text: "Drag the slider until this text is easy to read"
            }
        }
    }

    Entry {
        width: root.width
        card: true
        interactive: !Theme.mac
        icon: "auto_awesome"
        title: "Animation effects"
        onClicked: Settings.animations = !Settings.animations

        Switch {
            checked: Settings.animations
            onToggled: value => Settings.animations = value
        }
    }

    Entry {
        width: root.width
        card: true
        interactive: !Theme.mac
        icon: "opacity"
        title: "Transparency effects"
        onClicked: Settings.transparency = !Settings.transparency

        Switch {
            checked: Settings.transparency
            onToggled: value => Settings.transparency = value
        }
    }

    Entry {
        width: root.width
        card: true
        interactive: !Theme.mac && pointerSize.visible && pointerSize.enabled
        icon: "mouse"
        title: "Mouse pointer size"
        detail: root.pointer + " px"
        onClicked: pointerSize.showMenu()

        Choice {
            id: pointerSize
            readonly property var sizes: [24, 32, 48, 64, 96]

            options: sizes.map(s => s + " px")
            current: sizes.indexOf(root.pointer)
            placeholder: root.pointer + " px"
            onPicked: index => {
                root.pointer = sizes[index];
                Quickshell.execDetached(["igris", "pointer", String(sizes[index])]);
            }
        }
    }

    Label {
        topPadding: 8
        bottomPadding: 4
        text: "Interaction"
        font.weight: Font.DemiBold
    }

    Entry {
        width: root.width
        card: true
        icon: "keyboard"
        title: "Keyboard"
        detail: "Keyboard layouts"
        onClicked: Panels.settings("time")

        Icon {
            name: "chevron_right"
            size: 16
        }
    }

    Entry {
        width: root.width
        card: true
        interactive: !Theme.mac && delayMenu.visible && delayMenu.enabled
        icon: "notifications"
        title: "Dismiss notifications after this amount of time"
        detail: Settings.notificationSeconds + " seconds"
        onClicked: delayMenu.showMenu()

        Choice {
            id: delayMenu
            readonly property var times: [5, 7, 15, 30, 60, 300]

            options: ["5 seconds", "7 seconds", "15 seconds", "30 seconds", "1 minute", "5 minutes"]
            current: times.indexOf(Settings.notificationSeconds)
            placeholder: Settings.notificationSeconds + " seconds"
            onPicked: index => Settings.notificationSeconds = times[index]
        }
    }
}
