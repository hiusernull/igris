import QtQuick
import Quickshell
import qs.theme
import qs.components
import qs.services
import "../../lib/fuzzy.js" as Fuzzy

Overlay {
    name: "launcher"
    dim: true

    content: FocusScope {
        focus: true

        Panel {
            id: panel

            readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay)
            readonly property string mode: input.text.startsWith(">") ? "run" : input.text.startsWith("?") ? "web" : input.text.startsWith(":") ? "actions" : input.text.startsWith(".") ? "emoji" : "apps"
            readonly property string rest: input.text.slice(1).trim()
            readonly property var actions: [
                { name: "Lock", comment: "Lock the session", glyph: "lock", run: () => Panels.locked = true },
                { name: "Dark mode", comment: "Switch the scheme to dark", glyph: "dark_mode", run: () => Quickshell.execDetached(["igris", "mode", "dark"]) },
                { name: "Light mode", comment: "Switch the scheme to light", glyph: "light_mode", run: () => Quickshell.execDetached(["igris", "mode", "light"]) },
                { name: "Random wallpaper", comment: "From the wallpaper folder", glyph: "shuffle", run: () => Quickshell.execDetached(["igris", "wall", "random"]) },
                { name: "Gradient wallpaper", comment: "Paint one from the scheme", glyph: "gradient", run: () => Quickshell.execDetached(["igris", "gradient"]) },
                { name: "Pick a color", comment: "Copy a color from the screen", glyph: "colorize", run: () => Quickshell.execDetached(["igris", "pick"]) },
                { name: "Screenshot region", comment: "Select an area", glyph: "crop", run: () => Shot.take("region") },
                { name: "Screenshot output", comment: "The whole focused output", glyph: "fullscreen", run: () => Shot.take("screen") },
                { name: "Record region", comment: "Until stopped from the bar", glyph: "videocam", run: () => Record.start("region") },
                { name: "Record output", comment: "Until stopped from the bar", glyph: "screen_record", run: () => Record.start("screen") },
                { name: "Do not disturb", comment: Settings.dnd ? "On" : "Off", glyph: "do_not_disturb_on", run: () => Settings.dnd = !Settings.dnd },
                { name: "Awake", comment: Display.awake ? "On" : "Off", glyph: "coffee", run: () => Display.awake = !Display.awake },
                { name: "Night light", comment: Settings.night ? "On" : "Off", glyph: "nightlight", run: () => Settings.night = !Settings.night },
                { name: "Clipboard", comment: "History", glyph: "content_paste", panel: "clipboard" },
                { name: "Wi-Fi", comment: "Networks", glyph: "wifi", panel: "wifi" },
                { name: "Bluetooth", comment: "Devices", glyph: "bluetooth", panel: "bluetooth" },
                { name: "Sound", comment: "Outputs, inputs and apps", glyph: "volume_up", panel: "audio" },
                { name: "Wallpapers", comment: "Choose an image", glyph: "wallpaper", panel: "walls" },
                { name: "Preferences", comment: "Settings", glyph: "settings", panel: "preferences" },
                { name: "Shortcuts", comment: "Every key binding", glyph: "keyboard", panel: "keys" },
                { name: "Power", comment: "Suspend, log out, restart or shut down", glyph: "power_settings_new", panel: "session" }
            ]
            readonly property var results: mode === "apps" ? Fuzzy.rank(input.text, apps, Settings.launcherResults, Launches.counts) : mode === "actions" ? Fuzzy.rank(rest, actions, Settings.launcherResults, null) : mode === "emoji" ? Fuzzy.rank(rest, Emoji.list, Settings.launcherResults, null) : []
            readonly property string answer: mode === "apps" ? Fuzzy.calc(input.text) ?? "" : ""
            property int index: 0

            onModeChanged: if (mode === "emoji")
                Emoji.wanted = true

            function launch(entry) {
                if (!entry)
                    return;
                if (entry.emoji) {
                    Emoji.copy(entry);
                    Panels.close();
                    return;
                }
                if (entry.glyph) {
                    if (entry.panel) {
                        Panels.toggle(entry.panel);
                    } else {
                        Panels.close();
                        entry.run();
                    }
                    return;
                }
                Launches.record(entry.id);
                entry.execute();
                Panels.close();
            }

            function accept() {
                if (mode === "run" && rest) {
                    Quickshell.execDetached(["sh", "-c", rest]);
                    Panels.close();
                } else if (mode === "web" && rest) {
                    Qt.openUrlExternally("https://duckduckgo.com/?q=" + encodeURIComponent(rest));
                    Panels.close();
                } else if (answer) {
                    Quickshell.clipboardText = answer;
                    Panels.close();
                } else {
                    launch(results[index]);
                }
            }

            anchors.horizontalCenter: parent.horizontalCenter
            y: parent.height * 0.12
            width: 560
            height: column.implicitHeight + Theme.size.pad * 2
            focus: true

            Column {
                id: column

                anchors.fill: parent
                anchors.margins: Theme.size.pad
                spacing: Theme.size.gap

                Rectangle {
                    width: parent.width
                    height: 48
                    radius: Theme.size.round
                    color: Theme.c.surfaceContainerHigh

                    Icon {
                        id: glass

                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: panel.mode === "run" ? "terminal" : panel.mode === "web" ? "travel_explore" : panel.mode === "actions" ? "bolt" : panel.mode === "emoji" ? "mood" : panel.answer ? "calculate" : "search"
                        size: 20
                        color: Theme.c.onSurfaceVariant
                    }

                    TextInput {
                        id: input

                        anchors.left: glass.right
                        anchors.right: parent.right
                        anchors.leftMargin: 12
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        focus: true
                        color: Theme.c.onSurface
                        selectionColor: Theme.c.primary
                        selectedTextColor: Theme.c.onPrimary
                        font.family: Theme.font.sans
                        font.pixelSize: Theme.font.title
                        clip: true
                        onTextChanged: panel.index = 0
                        Component.onCompleted: {
                            text = Panels.query;
                            Panels.query = "";
                        }
                        Keys.onDownPressed: panel.index = Math.min(panel.results.length - 1, panel.index + 1)
                        Keys.onUpPressed: panel.index = Math.max(0, panel.index - 1)
                        Keys.onTabPressed: panel.index = (panel.index + 1) % Math.max(1, panel.results.length)
                        Keys.onReturnPressed: panel.accept()
                        Keys.onEnterPressed: panel.accept()

                        Label {
                            visible: !input.text
                            text: "Search apps, math, > run, ? web, : actions, . emoji"
                            color: Theme.c.onSurfaceVariant
                            font.pixelSize: Theme.font.title
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }
                }

                Rectangle {
                    visible: panel.answer !== ""
                    width: parent.width
                    height: 52
                    radius: Theme.size.radius
                    color: Theme.c.primaryContainer

                    Label {
                        anchors.fill: parent
                        anchors.leftMargin: 16
                        text: "= " + panel.answer
                        color: Theme.c.onPrimaryContainer
                        font.pixelSize: Theme.font.title + 4
                        font.family: Theme.font.mono
                    }

                    Label {
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Enter to copy"
                        color: Theme.c.onPrimaryContainer
                        font.pixelSize: Theme.font.small
                    }
                }

                Rectangle {
                    visible: panel.mode === "run" || panel.mode === "web"
                    width: parent.width
                    height: 52
                    radius: Theme.size.radius
                    color: Theme.c.surfaceContainerHigh

                    Label {
                        anchors.left: parent.left
                        anchors.right: hint.left
                        anchors.leftMargin: 16
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        text: panel.rest || (panel.mode === "run" ? "Type a shell command" : "Type a web search")
                        color: panel.rest ? Theme.c.onSurface : Theme.c.onSurfaceVariant
                        font.family: panel.mode === "run" ? Theme.font.mono : Theme.font.sans
                        elide: Text.ElideRight
                    }

                    Label {
                        id: hint

                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: panel.mode === "run" ? "Enter to run" : "Enter to search"
                        color: Theme.c.onSurfaceVariant
                        font.pixelSize: Theme.font.small
                    }
                }

                Repeater {
                    model: panel.answer ? [] : panel.results

                    AppItem {
                        required property var modelData
                        required property int index

                        width: column.width
                        entry: modelData
                        selected: index === panel.index
                        onHovered: panel.index = index
                        onActivated: panel.launch(modelData)
                    }
                }
            }
        }
    }
}
