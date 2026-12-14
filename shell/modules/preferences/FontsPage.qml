import QtQuick
import Quickshell.Io
import qs.theme
import qs.components

Column {
    id: root

    property var fonts: []
    property int limit: 24
    readonly property var shown: {
        const q = find.text.trim().toLowerCase();
        return q ? fonts.filter(f => f.name.toLowerCase().includes(q)) : fonts;
    }

    spacing: 10

    Component.onCompleted: if (Theme.mac && visible) read.running = true
    onVisibleChanged: if (visible && fonts.length === 0)
        read.running = true

    Process {
        id: read

        command: ["igris", "fonts"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.fonts = JSON.parse(text);
                } catch (e) {}
            }
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "text_fields"
        title: "Add fonts"
        detail: "Copy font files to ~/.local/share/fonts and they show up here"
        interactive: false
    }

    Row {
        width: root.width
        spacing: 12

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: "Available fonts"
            font.weight: Font.DemiBold
        }

        Label {
            anchors.verticalCenter: parent.verticalCenter
            text: root.shown.length + " font families"
            color: Theme.c.onSurfaceVariant
        }
    }

    Rectangle {
        width: Math.min(root.width, 320)
        height: 34
        radius: Theme.size.control
        color: Theme.alpha(Theme.c.onSurface, 0.05)
        border.width: 1
        border.color: Theme.stroke

        TextInput {
            id: find

            onTextChanged: root.limit = 24
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            verticalAlignment: TextInput.AlignVCenter
            clip: true
            color: Theme.c.onSurface
            font.family: Theme.font.sans
            font.pixelSize: Theme.font.body

            Label {
                visible: find.text === ""
                anchors.verticalCenter: parent.verticalCenter
                text: "Search fonts"
                color: Theme.c.onSurfaceVariant
            }
        }
    }

    Flow {
        width: root.width
        spacing: 8

        Repeater {
            model: root.shown.slice(0, root.limit)

            Rectangle {
                required property var modelData

                width: Theme.mac ? (root.width - 8) / 2 : (root.width - 16) / 3
                height: 128
                radius: Theme.size.radius
                color: Theme.mac ? Theme.macCard : Theme.alpha(Theme.c.onSurface, 0.04)
                border.width: 1
                border.color: Theme.stroke

                Text {
                    x: 14
                    y: 14
                    width: parent.width - 28
                    height: 64
                    text: Theme.mac ? "Aa Bb Cc  123" : "The quick brown fox jumps over the lazy dog."
                    wrapMode: Text.Wrap
                    elide: Text.ElideRight
                    maximumLineCount: 2
                    color: Theme.c.onSurface
                    font.family: parent.modelData.name
                    font.pixelSize: Theme.mac ? 24 : 20
                }

                Label {
                    x: 14
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 30
                    width: parent.width - 28
                    text: parent.modelData.name
                    elide: Text.ElideRight
                }

                Label {
                    x: 14
                    anchors.bottom: parent.bottom
                    anchors.bottomMargin: 12
                    text: parent.modelData.styles + (parent.modelData.styles === 1 ? " font face" : " font faces")
                    font.pixelSize: Theme.font.small
                    color: Theme.c.onSurfaceVariant
                }
            }
        }
    }

    Button {
        visible: root.shown.length > root.limit
        text: "Show more"
        onClicked: root.limit += 24
    }
}
