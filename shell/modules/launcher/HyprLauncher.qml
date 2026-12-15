import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.components
import qs.services
import qs.theme

Overlay {
    id: overlay

    name: "launcher"
    when: Theme.hypr

    content: FocusScope {
        id: root

        readonly property bool dark: Theme.mode === "dark"
        readonly property color accent: Theme.c.primary
        readonly property color ink: Settings.contrast ? Theme.c.onSurface : dark ? "#f1f1f6" : "#21232c"
        readonly property color muted: Settings.contrast ? ink : dark ? "#b4b6c4" : "#5a5e70"
        readonly property var modes: [
            { key: "apps", prefix: "", name: "Apps", glyph: "search" },
            { key: "actions", prefix: ":", name: "Actions", glyph: "tune" },
            { key: "run", prefix: ">", name: "Run", glyph: "terminal" },
            { key: "web", prefix: "?", name: "Web", glyph: "public" },
            { key: "emoji", prefix: ".", name: "Emoji", glyph: "mood" }
        ]
        readonly property string term: input.text.trim()
        readonly property string mode: Search.mode(term)
        readonly property int tab: modes.findIndex(item => item.key === mode)
        readonly property string argument: Search.rest(term)
        readonly property string answer: Search.answer(term)
        readonly property bool direct: mode === "run" || mode === "web"
        readonly property var entries: {
            if (answer)
                return [{ name: answer, glyph: "calculate", comment: "Copy result to clipboard" }];
            if (direct)
                return argument ? [{ name: argument, glyph: modes[tab].glyph, comment: mode === "run" ? "Run command or open location" : "Search DuckDuckGo" }] : [];
            return Search.find(term, term ? 64 : Search.apps.length + Search.builtin.length);
        }
        readonly property int rowHeight: Math.max(48, Math.ceil((Theme.font.body + Theme.font.small) * 1.4) + 12)
        readonly property int visibleRows: Math.max(1, Math.floor(list.height / rowHeight))

        focus: true

        function setQuery(value) {
            input.text = value;
            input.cursorPosition = value.length;
            input.forceActiveFocus();
            list.currentIndex = entries.length ? 0 : -1;
            list.positionViewAtBeginning();
        }

        function reset() {
            setQuery(Panels.query);
            Panels.query = "";
            Panels.seeking = false;
        }

        function changeMode(index) {
            const next = modes[(index + modes.length) % modes.length];
            setQuery(next.prefix + (mode === "apps" ? term : argument));
        }

        function activate(index) {
            const entry = entries[index];
            if (!entry || !overlay.open)
                return;
            if (entry.id === "igris-themes")
                Panels.settings("themes");
            else
                Search.accept(term, entry);
        }

        function move(delta) {
            if (entries.length)
                list.currentIndex = Math.min(entries.length - 1, Math.max(0, list.currentIndex + delta));
        }

        Component.onCompleted: reset()

        Connections {
            target: overlay
            function onOpenChanged() {
                if (overlay.open)
                    root.reset();
            }
        }

        Connections {
            target: Panels
            function onQueryChanged() {
                if (overlay.open && Panels.query)
                    root.reset();
            }
        }

        Panel {
            id: frame

            anchors.centerIn: parent
            width: Math.min(parent.width, 612)
            height: Math.min(parent.height, tabs.y + tabs.height + 10 + root.rowHeight * (root.direct ? 1 : 7) + footer.height + 5)
            radius: 22
            color: Settings.contrast ? Theme.c.surface : Theme.alpha(root.dark ? "#191b22" : "#f8f9fd", Settings.transparency ? 0.97 : 1)
            border.color: Theme.alpha(root.accent, Settings.contrast ? 1 : 0.58)
            border.width: Settings.contrast ? 2 : 1

            Shade {
                radius: frame.radius
                depth: 18
            }

            Item {
                id: field

                x: 20
                y: 7
                width: parent.width - 40
                height: Math.max(52, input.implicitHeight + 18)

                Icon {
                    anchors.verticalCenter: parent.verticalCenter
                    name: root.answer ? "calculate" : root.modes[root.tab].glyph
                    size: 26
                    color: root.accent
                }

                TextInput {
                    id: input

                    anchors.left: parent.left
                    anchors.leftMargin: 39
                    anchors.right: counter.left
                    anchors.rightMargin: 12
                    anchors.verticalCenter: parent.verticalCenter
                    color: root.ink
                    font.family: root.mode === "run" ? Theme.font.mono : Theme.font.sans
                    font.pixelSize: Theme.font.title + 2
                    selectionColor: root.accent
                    selectedTextColor: Theme.c.onPrimary
                    clip: true
                    selectByMouse: true
                    focus: true
                    Accessible.name: "Search"
                    onAccepted: root.activate(list.currentIndex)
                    Keys.onPressed: event => {
                        const ctrl = event.modifiers & Qt.ControlModifier;
                        if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab)
                            root.changeMode(root.tab + (event.key === Qt.Key_Backtab || (event.modifiers & Qt.ShiftModifier) ? -1 : 1));
                        else if (event.key === Qt.Key_Down || (ctrl && event.key === Qt.Key_J))
                            root.move(1);
                        else if (event.key === Qt.Key_Up || (ctrl && event.key === Qt.Key_K))
                            root.move(-1);
                        else if (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp)
                            root.move(event.key === Qt.Key_PageDown ? root.visibleRows : -root.visibleRows);
                        else if ((event.modifiers & Qt.AltModifier) && event.key >= Qt.Key_1 && event.key <= Qt.Key_7)
                            root.activate(event.key - Qt.Key_1);
                        else if (event.key === Qt.Key_Escape && text)
                            root.setQuery("");
                        else
                            return;
                        event.accepted = true;
                    }

                    Label {
                        anchors.fill: parent
                        visible: !input.text && !input.preeditText
                        text: "Find an app or calculate…"
                        font: input.font
                        color: root.muted
                    }
                }

                Label {
                    id: counter

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    text: list.count ? (list.currentIndex + 1) + " / " + list.count : ""
                    font.family: Theme.font.mono
                    font.pixelSize: Theme.font.small
                    color: root.muted
                }
            }

            Row {
                id: tabs

                anchors.horizontalCenter: parent.horizontalCenter
                y: field.y + field.height + 1
                spacing: 5

                Repeater {
                    model: root.modes

                    Rectangle {
                        id: tabButton

                        required property int index
                        required property var modelData
                        readonly property bool chosen: root.tab === index

                        width: Math.floor((frame.width - 32 - (root.modes.length - 1) * tabs.spacing) / root.modes.length)
                        height: Math.max(31, Theme.font.body + 14)
                        radius: height / 2
                        color: chosen ? root.accent : Theme.alpha(root.ink, pointer.containsMouse ? 0.13 : 0.06)
                        Accessible.role: Accessible.PageTab
                        Accessible.name: modelData.name
                        Accessible.selected: chosen
                        Accessible.onPressAction: root.changeMode(index)

                        Label {
                            anchors.centerIn: parent
                            width: parent.width - 8
                            horizontalAlignment: Text.AlignHCenter
                            text: tabButton.index && parent.width > Theme.font.body * 7 ? tabButton.modelData.prefix + "  " + tabButton.modelData.name : tabButton.modelData.name
                            color: tabButton.chosen ? Theme.c.onPrimary : root.ink
                            font.weight: Font.Medium
                        }

                        MouseArea {
                            id: pointer
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: root.changeMode(tabButton.index)
                        }
                    }
                }
            }

            ListView {
                id: list

                x: 11
                anchors.top: tabs.bottom
                anchors.topMargin: 10
                anchors.bottom: footer.top
                anchors.bottomMargin: 5
                width: parent.width - 22
                model: root.entries
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 0
                keyNavigationEnabled: false
                clip: true
                onModelChanged: {
                    currentIndex = root.entries.length ? 0 : -1;
                    positionViewAtBeginning();
                }

                delegate: Rectangle {
                    id: result

                    required property int index
                    required property var modelData
                    readonly property bool selected: ListView.isCurrentItem

                    width: list.width
                    height: root.rowHeight
                    radius: 13
                    color: selected ? Theme.alpha(root.accent, 0.17) : "transparent"
                    border.color: selected ? Theme.alpha(root.accent, Settings.contrast ? 1 : 0.31) : "transparent"

                    Item {
                        id: art

                        x: 13
                        anchors.verticalCenter: parent.verticalCenter
                        width: 30
                        height: width

                        IconImage {
                            anchors.fill: parent
                            asynchronous: true
                            visible: !result.modelData.glyph && !result.modelData.emoji
                            source: visible ? Quickshell.iconPath(result.modelData.icon || "", "application-x-executable") : ""
                        }

                        Icon {
                            anchors.centerIn: parent
                            visible: !!name
                            name: result.modelData.glyph || ""
                            color: root.accent
                            size: 24
                        }

                        Text {
                            anchors.centerIn: parent
                            visible: !!text
                            text: result.modelData.emoji || ""
                            font.family: "Noto Color Emoji"
                            font.pixelSize: 23
                        }
                    }

                    Column {
                        anchors.left: art.right
                        anchors.leftMargin: 13
                        anchors.right: shortcut.left
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter

                        Label {
                            width: parent.width
                            text: result.modelData.name
                            textFormat: Text.PlainText
                            font.weight: Font.Medium
                            color: result.selected ? root.accent : root.ink
                        }

                        Label {
                            visible: !!text
                            width: parent.width
                            text: result.modelData.comment || result.modelData.genericName || ""
                            textFormat: Text.PlainText
                            color: root.muted
                            font.pixelSize: Theme.font.small
                        }
                    }

                    Label {
                        id: shortcut

                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: result.index < 7 ? "Alt+" + (result.index + 1) : ""
                        font.family: Theme.font.mono
                        font.pixelSize: Theme.font.small
                        color: result.selected ? root.accent : root.muted
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: list.currentIndex = result.index
                        onClicked: root.activate(result.index)
                    }
                }

                Label {
                    anchors.centerIn: parent
                    visible: !list.count
                    text: root.mode === "web" ? "Type a web search after ?" : root.mode === "run" ? "Enter a command or location after >" : "No matches"
                    color: root.muted
                }
            }

            Item {
                id: footer

                anchors.bottom: parent.bottom
                x: 20
                width: parent.width - 40
                height: Math.max(40, Theme.font.small + 24)

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.alpha(root.ink, 0.11)
                }

                Label {
                    anchors.fill: parent
                    text: "Tab  Modes      ↑ ↓  Select      Esc  " + (input.text ? "Clear" : "Close")
                    color: root.muted
                    font.pixelSize: Theme.font.small
                    rightPadding: action.width + 6
                }

                Label {
                    id: action

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    visible: list.count > 0
                    text: "Enter  " + (root.answer || root.mode === "emoji" ? "Copy" : root.mode === "web" ? "Search" : root.mode === "run" || root.mode === "actions" ? "Run" : "Open")
                    color: root.accent
                    font.pixelSize: Theme.font.small
                    font.weight: Font.DemiBold
                }
            }
        }
    }
}
