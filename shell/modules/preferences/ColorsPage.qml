import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services

Column {
    id: root

    readonly property var palette: ["#ffb900", "#ff8c00", "#f7630c", "#ca5010", "#da3b01", "#ef6950", "#d13438", "#ff4343", "#e74856", "#e81123", "#ea005e", "#c30052", "#e3008c", "#bf0077", "#c239b3", "#9a0089", "#0078d7", "#0063b1", "#8e8cd8", "#6b69d6", "#8764b8", "#744da9", "#b146c2", "#881798", "#0099bc", "#2d7d9a", "#00b7c3", "#038387", "#00b294", "#018574", "#00cc6a", "#10893e", "#7a7574", "#5d5a58", "#68768a", "#515c6b", "#567c73", "#486860", "#498205", "#107c10", "#767676", "#4c4a48", "#69797e", "#4a5459", "#647c64", "#525e54", "#847545", "#7e735f"]

    spacing: Theme.fluent ? 3 : 6

    function pick(hex) {
        Settings.accent = hex;
        Settings.accentRecent = [hex].concat(Settings.accentRecent.filter(c => c !== hex)).slice(0, 5);
        Quickshell.execDetached(["igris", "color", hex]);
    }

    function follow() {
        Settings.accent = "";
        if (Theme.wallpaper !== "")
            Quickshell.execDetached(["igris", "wall", Theme.wallpaper]);
    }

    component Swatch: Rectangle {
        id: swatch

        required property string hex
        property int size: 40

        width: size
        height: size
        radius: Theme.size.control
        color: hex
        border.width: Settings.accent === hex ? 2 : hit.containsMouse ? 1 : 0
        border.color: Theme.c.onSurface

        Icon {
            visible: Settings.accent === swatch.hex
            anchors.centerIn: parent
            name: "check"
            size: 16
            color: "#ffffff"
        }

        MouseArea {
            id: hit

            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.pick(swatch.hex)
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "dark_mode"
        title: "Choose your mode"
        detail: "Change the colors that appear in the shell and your apps"
        interactive: false

        Choice {
            options: ["Light", "Dark"]
            current: Theme.mode === "light" ? 0 : 1
            onPicked: index => Quickshell.execDetached(["igris", "mode", index === 0 ? "light" : "dark"])
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "blur_on"
        title: "Transparency effects"
        detail: "Windows and surfaces appear translucent"
        interactive: false

        Switch {
            checked: Settings.transparency
            onToggled: value => Settings.transparency = value
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "palette"
        title: "Accent color"
        interactive: false

        Choice {
            options: ["Automatic", "Manual"]
            current: Settings.accent === "" ? 0 : 1
            onPicked: index => index === 0 ? root.follow() : root.pick(root.palette[16])
        }
    }

    Rectangle {
        width: root.width
        height: inner.implicitHeight + 32
        radius: Theme.size.radius
        color: Theme.alpha(Theme.c.onSurface, 0.03)
        border.width: 1
        border.color: Theme.stroke

        Column {
            id: inner

            x: 18
            y: 16
            width: parent.width - 36
            spacing: 10

            Label {
                visible: Settings.accentRecent.length > 0
                text: "Recent colors"
            }

            Row {
                visible: Settings.accentRecent.length > 0
                spacing: Theme.fluent ? 3 : 6

                Repeater {
                    model: Settings.accentRecent

                    Swatch {
                        required property string modelData

                        hex: modelData
                    }
                }
            }

            Label {
                topPadding: 4
                text: "Accent colors"
            }

            Grid {
                columns: 8
                spacing: Theme.fluent ? 3 : 6

                Repeater {
                    model: root.palette

                    Swatch {
                        required property string modelData

                        hex: modelData
                    }
                }
            }

            Row {
                topPadding: 6
                spacing: 10

                Label {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "Custom color"
                }

                Rectangle {
                    width: 120
                    height: 32
                    radius: Theme.size.control
                    color: Theme.alpha(Theme.c.onSurface, 0.05)
                    border.width: 1
                    border.color: /^#[0-9a-fA-F]{6}$/.test(custom.text) || custom.text === "" ? Theme.stroke : Theme.c.error

                    TextInput {
                        id: custom

                        anchors.fill: parent
                        anchors.leftMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        maximumLength: 7
                        color: Theme.c.onSurface
                        font.family: Theme.font.mono
                        font.pixelSize: Theme.font.body
                        onAccepted: if (/^#[0-9a-fA-F]{6}$/.test(text))
                            root.pick(text.toLowerCase())

                        Label {
                            visible: custom.text === ""
                            anchors.verticalCenter: parent.verticalCenter
                            text: "#0078d7"
                            color: Theme.c.onSurfaceVariant
                        }
                    }
                }

                Button {
                    text: "Apply"
                    enabled: /^#[0-9a-fA-F]{6}$/.test(custom.text)
                    onClicked: root.pick(custom.text.toLowerCase())
                }
            }
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "window"
        title: "Show accent color on Start and taskbar"
        interactive: false

        Switch {
            checked: Settings.accentBars
            onToggled: value => Settings.accentBars = value
        }
    }

    Entry {
        width: root.width
        card: true
        icon: "crop_square"
        title: "Show accent color on title bars and window borders"
        interactive: false

        Switch {
            checked: Settings.accentFrames
            onToggled: value => Settings.accentFrames = value
        }
    }
}
