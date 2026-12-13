import QtQuick
import Quickshell
import Quickshell.Widgets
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
            readonly property var builtin: [
                { id: "igris-settings", name: "Settings", genericName: "Ayarlar", keywords: "settings preferences ayarlar tercihler themes temalar tasarım design control panel", comment: "Themes, display, power, apps and more", glyph: "settings", panel: "preferences" },
                { id: "igris-themes", name: "Themes", genericName: "Temalar", keywords: "theme tema windows mac macos gnome kde design tasarım dark light karanlık aydınlık", comment: "Design style and colors", glyph: "style", panel: "preferences" }
            ]
            readonly property bool start: mode === "apps" && input.text === ""
            readonly property bool fluent: Settings.startStyle === "fluent"
            readonly property var recommended: {
                const apps = Launches.recent.slice(0, 3).map(r => {
                    const app = panel.apps.find(a => a.id === r.id);
                    return app ? { name: app.name, icon: app.icon, at: r.at, app } : null;
                }).filter(r => r);
                const files = Recent.files.map(f => ({ name: f.name, path: f.path, at: f.at }));
                return apps.concat(files).sort((a, b) => b.at - a.at).slice(0, 6);
            }
            property bool all: false
            readonly property var everything: apps.slice().sort((a, b) => a.name.localeCompare(b.name))
            readonly property var pinned: {
                const chosen = Settings.pinned.map(id => apps.find(a => a.id === id)).filter(a => a);
                const rest = Fuzzy.rank("", apps.filter(a => !Settings.pinned.includes(a.id)), 18, Launches.counts);
                return chosen.concat(rest).slice(0, 18);
            }
            readonly property var results: start ? (all ? everything : pinned) : mode === "apps" ? Fuzzy.rank(input.text, builtin.concat(apps), Settings.launcherResults, Launches.counts) : mode === "actions" ? Fuzzy.rank(rest, actions, Settings.launcherResults, null) : mode === "emoji" ? Fuzzy.rank(rest, Emoji.list, Settings.launcherResults, null) : []
            readonly property string answer: mode === "apps" ? Fuzzy.calc(input.text) ?? "" : ""
            property int index: 0

            function pin(entry) {
                const list = Array.from(Settings.pinned);
                const at = list.indexOf(entry.id);
                if (at >= 0)
                    list.splice(at, 1);
                else
                    list.push(entry.id);
                Settings.pinned = list;
            }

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
                    Quickshell.execDetached([Quickshell.env("SHELL") || "bash", "-c", rest]);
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
            anchors.bottom: Settings.bottom ? parent.bottom : undefined
            y: Settings.bottom ? 0 : parent.height * 0.12
            width: fluent ? 660 : 600
            height: column.implicitHeight + Theme.size.pad * 2
            focus: true
            color: fluent ? Theme.alpha(Theme.c.surfaceContainer, 0.97) : Theme.c.surfaceContainerLow
            radius: fluent ? 10 : Theme.size.radius + 6
            border.width: fluent ? 1 : 0
            border.color: Theme.alpha(Theme.c.outlineVariant, 0.8)
            Component.onCompleted: Recent.refresh()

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
                        Keys.onDownPressed: panel.index = Math.min(panel.results.length - 1, panel.index + (panel.start && !panel.all ? 6 : 1))
                        Keys.onUpPressed: panel.index = Math.max(0, panel.index - (panel.start && !panel.all ? 6 : 1))
                        Keys.onLeftPressed: event => {
                            if (panel.start && !panel.all)
                                panel.index = Math.max(0, panel.index - 1);
                            else
                                event.accepted = false;
                        }
                        Keys.onRightPressed: event => {
                            if (panel.start && !panel.all)
                                panel.index = Math.min(panel.results.length - 1, panel.index + 1);
                            else
                                event.accepted = false;
                        }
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

                Item {
                    visible: panel.start
                    width: parent.width
                    height: 28

                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: panel.all ? "All apps" : "Pinned"
                        font.weight: Font.DemiBold
                    }

                    Button {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        text: panel.all ? "Back" : "All apps"
                        icon: panel.all ? "chevron_left" : "chevron_right"
                        onClicked: {
                            panel.all = !panel.all;
                            panel.index = 0;
                        }
                    }
                }

                Grid {
                    visible: panel.start && !panel.all
                    columns: 6
                    width: parent.width

                    Repeater {
                        model: panel.start && !panel.all ? panel.results : []

                        Rectangle {
                            id: tile

                            required property var modelData
                            required property int index

                            width: column.width / 6
                            height: 88
                            radius: Theme.size.radius
                            color: index === panel.index ? (panel.fluent ? Theme.alpha(Theme.c.onSurface, 0.08) : Theme.c.secondaryContainer) : tileArea.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"

                            IconImage {
                                anchors.horizontalCenter: parent.horizontalCenter
                                y: 14
                                implicitSize: 36
                                asynchronous: true
                                source: Quickshell.iconPath(tile.modelData.icon ?? "", "application-x-executable")
                            }

                            Icon {
                                visible: Settings.pinned.includes(tile.modelData.id)
                                anchors.right: parent.right
                                anchors.top: parent.top
                                anchors.margins: 6
                                text: "push_pin"
                                size: 14
                                fill: 1
                                color: Theme.c.primary
                            }

                            Label {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                anchors.margins: 6
                                anchors.bottomMargin: 10
                                horizontalAlignment: Text.AlignHCenter
                                text: tile.modelData.name
                                elide: Text.ElideRight
                                font.pixelSize: Theme.font.small
                                color: tile.index === panel.index && !panel.fluent ? Theme.c.onSecondaryContainer : Theme.c.onSurface
                            }

                            MouseArea {
                                id: tileArea

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                onEntered: panel.index = tile.index
                                onClicked: mouse => mouse.button === Qt.RightButton ? panel.pin(tile.modelData) : panel.launch(tile.modelData)
                            }
                        }
                    }
                }

                ListView {
                    id: everyApp

                    visible: panel.start && panel.all
                    width: parent.width
                    height: Math.min(440, contentHeight)
                    clip: true
                    model: panel.start && panel.all ? panel.results : []
                    currentIndex: panel.index
                    highlightFollowsCurrentItem: false
                    onCurrentIndexChanged: positionViewAtIndex(currentIndex, ListView.Contain)
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: AppItem {
                        required property var modelData
                        required property int index

                        width: everyApp.width
                        entry: modelData
                        selected: index === panel.index
                        onHovered: panel.index = index
                        onActivated: panel.launch(modelData)
                        onPinned: if (!modelData.glyph && !modelData.emoji)
                            panel.pin(modelData)
                    }
                }

                Repeater {
                    model: panel.answer || panel.start ? [] : panel.results

                    AppItem {
                        required property var modelData
                        required property int index

                        width: column.width
                        entry: modelData
                        selected: index === panel.index
                        onHovered: panel.index = index
                        onActivated: panel.launch(modelData)
                        onPinned: if (!modelData.glyph && !modelData.emoji)
                            panel.pin(modelData)
                    }
                }

                Item {
                    visible: panel.fluent && panel.start && !panel.all && panel.recommended.length > 0
                    width: parent.width
                    height: 34

                    Label {
                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 4
                        text: "Recommended"
                        font.weight: Font.DemiBold
                    }
                }

                Grid {
                    visible: panel.fluent && panel.start && !panel.all
                    width: parent.width
                    columns: 2

                    Repeater {
                        model: panel.fluent && panel.start && !panel.all ? panel.recommended : []

                        Rectangle {
                            id: pick

                            required property var modelData

                            width: column.width / 2
                            height: 52
                            radius: 6
                            color: pickArea.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"

                            IconImage {
                                id: pickIcon

                                anchors.left: parent.left
                                anchors.leftMargin: 10
                                anchors.verticalCenter: parent.verticalCenter
                                implicitSize: 30
                                asynchronous: true
                                source: Quickshell.iconPath(pick.modelData.app ? pick.modelData.icon ?? "" : /\.(png|jpe?g|webp|gif)$/i.test(pick.modelData.name) ? "image-x-generic" : /\.(mp4|mkv|webm)$/i.test(pick.modelData.name) ? "video-x-generic" : /\.pdf$/i.test(pick.modelData.name) ? "application-pdf" : "text-x-generic", "text-x-generic")
                            }

                            Column {
                                anchors.left: pickIcon.right
                                anchors.right: parent.right
                                anchors.leftMargin: 12
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter

                                Label {
                                    width: parent.width
                                    text: pick.modelData.name
                                    elide: Text.ElideMiddle
                                    font.pixelSize: Theme.font.small + 1
                                }

                                Label {
                                    text: (pick.modelData.app ? "Opened " : "") + Recent.ago(pick.modelData.at)
                                    font.pixelSize: Theme.font.small - 1
                                    color: Theme.c.onSurfaceVariant
                                }
                            }

                            MouseArea {
                                id: pickArea

                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: {
                                    if (pick.modelData.app) {
                                        panel.launch(pick.modelData.app);
                                    } else {
                                        Qt.openUrlExternally("file://" + pick.modelData.path);
                                        Panels.close();
                                    }
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    visible: Settings.bottom
                    width: parent.width
                    height: 1
                    color: Theme.c.outlineVariant
                }

                Item {
                    visible: Settings.bottom
                    width: parent.width
                    height: 36

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Rectangle {
                            width: 30
                            height: 30
                            radius: 15
                            color: Theme.c.primaryContainer

                            Icon {
                                anchors.centerIn: parent
                                text: "person"
                                fill: 1
                                color: Theme.c.onPrimaryContainer
                            }
                        }

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Quickshell.env("USER") ?? ""
                            font.weight: Font.Medium
                        }
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Button {
                            visible: !panel.fluent
                            icon: "settings"
                            onClicked: Panels.toggle("preferences")
                        }

                        Button {
                            visible: !panel.fluent
                            icon: "lock"
                            onClicked: {
                                Panels.close();
                                Panels.locked = true;
                            }
                        }

                        Button {
                            visible: !panel.fluent
                            icon: "bedtime"
                            onClicked: {
                                Panels.close();
                                Quickshell.execDetached(["systemctl", "suspend"]);
                            }
                        }

                        Button {
                            icon: "power_settings_new"
                            onClicked: Panels.toggle("session")
                        }
                    }
                }
            }
        }
    }
}
