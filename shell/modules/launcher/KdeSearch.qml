import QtQuick
import qs.components
import qs.services
import qs.theme

Rectangle {
    id: root

    required property KdeResults targetView
    signal category(int delta)
    property alias text: input.text
    property string hint: "Search…"
    property bool runner: false
    readonly property string query: text.trim()
    readonly property string mode: Search.mode(query)
    readonly property string argument: Search.rest(query)
    readonly property string answer: Search.answer(query)
    readonly property var matches: {
        if (!query)
            return [];
        if (answer)
            return [{ name: answer, comment: "Copy result to clipboard", glyph: "calculate" }];
        if (mode === "run" || mode === "web")
            return argument ? [{ name: argument, comment: mode === "run" ? "Run command or open location" : "Search the web", glyph: mode === "run" ? "terminal" : "public" }] : [];
        return Search.find(query, runner ? 12 : 48);
    }
    readonly property string empty: mode === "run" ? "Enter a command or location" : mode === "web" ? "Enter a web search" : "No matching results"

    implicitHeight: Math.max(runner ? 42 : 34, input.implicitHeight + 12)
    radius: Theme.size.control
    color: Theme.c.surfaceContainerLowest
    border.color: input.activeFocus ? Theme.c.primary : Theme.c.outlineVariant
    border.width: input.activeFocus ? 2 : 1

    function start(value) {
        input.text = value;
        input.cursorPosition = value.length;
        input.forceActiveFocus();
    }

    Icon {
        x: 9
        anchors.verticalCenter: parent.verticalCenter
        name: root.mode === "run" ? "terminal" : root.mode === "web" ? "public" : "search"
        color: Theme.c.onSurfaceVariant
        size: root.runner ? 22 : 18
    }

    TextInput {
        id: input

        anchors.left: parent.left
        anchors.leftMargin: root.runner ? 40 : 33
        anchors.right: parent.right
        anchors.rightMargin: text ? 36 : 9
        anchors.verticalCenter: parent.verticalCenter
        clip: true
        focus: true
        selectByMouse: true
        font.family: Theme.font.sans
        font.pixelSize: root.runner ? Theme.font.title : Theme.font.body
        color: Theme.c.onSurface
        selectionColor: Theme.c.primary
        selectedTextColor: Theme.c.onPrimary
        onAccepted: root.targetView.activate(root.targetView.currentIndex)
        Keys.onPressed: event => {
            const view = root.targetView;
            if (!root.runner && (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab || ((event.modifiers & Qt.ControlModifier) && [Qt.Key_Left, Qt.Key_Right].includes(event.key)))) {
                root.category(event.key === Qt.Key_Backtab || event.key === Qt.Key_Left || (event.modifiers & Qt.ShiftModifier) ? -1 : 1);
            } else if (event.modifiers & Qt.ControlModifier && [Qt.Key_D, Qt.Key_P].includes(event.key)) {
                if (!event.isAutoRepeat)
                    view.togglePin(view.model[view.currentIndex], event.key === Qt.Key_P);
            } else if (event.key === Qt.Key_Down || event.key === Qt.Key_Up) {
                view.step(event.key === Qt.Key_Down ? view.columns : -view.columns);
            } else if (!text && view.tiles && [Qt.Key_Left, Qt.Key_Right].includes(event.key) && !(event.modifiers & Qt.ControlModifier)) {
                view.step(event.key === Qt.Key_Right ? 1 : -1);
            } else if (event.key === Qt.Key_Escape && text) {
                clear();
            } else {
                return;
            }
            event.accepted = true;
        }

        Label {
            anchors.fill: parent
            visible: !input.text && !input.preeditText
            text: root.hint
            color: Theme.c.onSurfaceVariant
            font: input.font
        }
    }

    Button {
        visible: input.text !== ""
        anchors.right: parent.right
        anchors.rightMargin: 4
        anchors.verticalCenter: parent.verticalCenter
        radius: Theme.size.control
        width: 26
        height: 26
        icon: "close"
        onClicked: root.start("")
    }
}
