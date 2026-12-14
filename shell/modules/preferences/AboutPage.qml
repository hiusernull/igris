import QtQuick
import Quickshell
import Quickshell.Io
import qs.theme
import qs.components
import qs.services

Column {
    id: aboutPage
    spacing: 6

    property var specs: ({})
    readonly property var device: [["Device name", specs.name], ["Device model", specs.model], ["Processor", specs.processor ? specs.processor + " (" + specs.threads + " threads)" : ""], ["Installed RAM", specs.memory ? (specs.memory / 1073741824).toFixed(1) + " GB" : ""], ["System type", specs.type]]
    readonly property var system: [["Edition", specs.os], ["Kernel", specs.kernel], ["Installed on", specs.installed], ["Compositor", specs.sway], ["Shell", "igris on Quickshell"]]

    Component.onCompleted: if (Theme.mac && visible) specRead.running = true
    onVisibleChanged: if (visible && !specs.name)
        specRead.running = true

    Process {
        id: specRead

        command: ["igris", "about"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    aboutPage.specs = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Repeater {
        model: [["Device specifications", "device"], ["System specifications", "system"]]

        Rectangle {
            id: specBox

            required property var modelData
            readonly property var rows: aboutPage[modelData[1]]

            width: parent.width
            height: specColumn.y + specColumn.implicitHeight + 16
            radius: Theme.size.radius
            color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
            border.width: 1
            border.color: Theme.stroke

            Label {
                x: 16
                y: 14
                width: Theme.mac ? parent.width - 130 : implicitWidth
                text: specBox.modelData[0]
                font.weight: Font.DemiBold
            }

            Button {
                anchors.right: parent.right
                anchors.rightMargin: 12
                y: 8
                text: "Copy"
                onClicked: Quickshell.clipboardText = specBox.modelData[0] + "\n" + specBox.rows.map(r => r[0] + "\t" + (r[1] ?? "")).join("\n")
            }

            Column {
                id: specColumn

                x: 16
                y: 48
                width: parent.width - 32
                spacing: 6

                Repeater {
                    model: specBox.rows

                    Row {
                        required property var modelData

                        spacing: 0

                        Label {
                            width: Theme.mac ? Math.min(158, specColumn.width * 0.38) : 180
                            text: modelData[0]
                            color: Theme.c.onSurfaceVariant
                        }

                        Label {
                            width: specColumn.width - (Theme.mac ? Math.min(158, specColumn.width * 0.38) : 180)
                            wrapMode: Theme.mac ? Text.Wrap : Text.NoWrap
                            text: modelData[1] ?? ""
                            elide: Text.ElideRight
                        }
                    }
                }
            }
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "cloud"
        title: Theme.mac ? "Igris" : "igris"
        detail: Theme.mac ? "A lightweight Sway desktop with a Quickshell interface." : "A light sway desktop. Quickshell draws the shell, the igris tool themes everything."
        interactive: false
    }

    Entry {
        width: parent.width
        card: true
        icon: "description"
        title: "Settings file"
        detail: Settings.dir + "/settings.json"
        interactive: false
    }

    Entry {
        width: parent.width
        card: true
        icon: "keyboard"
        title: "Keyboard shortcuts"
        detail: "Every key binding, also with Super+F1"
        onClicked: Panels.toggle("keys")

        Icon {
            name: "chevron_right"
        }
    }

    Entry {
        width: parent.width
        card: true
        icon: "health_and_safety"
        title: "Check the system"
        detail: "Runs igris doctor in a terminal"
        onClicked: Quickshell.execDetached(["igris", "term", "igris", "doctor"])

        Icon {
            name: "chevron_right"
        }
    }
}
