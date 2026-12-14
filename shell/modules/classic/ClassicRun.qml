import QtQuick
import QtQuick.Dialogs
import Quickshell
import Quickshell.Io
import qs.services

ClassicDialog {
    id: run
    title: "Run"
    icon: "run"
    lower: true
    frameWidth: 372
    frameHeight: 155 + (error ? errorLine.implicitHeight + 8 : 0) + (history.visible ? history.height + 4 : 0)
    property string error: ""
    property bool listing: false

    function remember(value) {
        Settings.runHistory = [value].concat(Settings.runHistory.filter(t => t !== value)).slice(0, 12);
    }

    function go() {
        const value = field.text.trim();
        if (!value || process.running)
            return;
        const aliases = {
            control: () => Panels.open = "preferences",
            taskmgr: () => Panels.open = "taskmgr",
            explorer: () => Places.open("explorer"),
            cmd: () => Quickshell.execDetached(["foot"]),
            winver: () => Panels.settings("about")
        };
        const alias = aliases[value.toLowerCase()];
        if (typeof alias === "function" && Object.prototype.hasOwnProperty.call(aliases, value.toLowerCase())) {
            remember(value);
            Panels.close();
            alias();
            return;
        }
        process.command = ["igris", "open", value];
        process.running = true;
    }

    Process {
        id: process
        stderr: StdioCollector { id: problem }
        onExited: status => {
            if (status === 0) {
                run.remember(command[2]);
                Panels.close();
            } else {
                run.error = problem.text.trim() || "Windows cannot find this item.";
                field.forceActiveFocus();
                field.selectAll();
            }
        }
    }

    ClassicIcon { x: 11; y: 13; size: 32; icon: "run" }
    ClassicText {
        x: 55
        y: 14
        width: parent.width - x - 14
        text: "Type the name of a program, folder, document, or Internet resource, and Windows will open it for you."
        wrapMode: Text.WordWrap
    }

    ClassicText { x: 11; y: 58; text: "Open:" }
    Bevel {
        id: box
        x: 55
        y: 54
        width: parent.width - x - 11
        height: 22
        face: "white"
        sunken: true

        TextInput {
            id: field
            x: 4
            width: parent.width - 26
            anchors.verticalCenter: parent.verticalCenter
            font.family: "Liberation Sans"
            font.pixelSize: 12
            color: "black"
            clip: true
            selectionColor: "#0a246a"
            selectedTextColor: "white"
            focus: true
            text: Settings.runHistory[0] ?? ""
            Component.onCompleted: selectAll()
            onTextChanged: run.error = ""
            Keys.onReturnPressed: run.go()
            Keys.onEnterPressed: run.go()
            Keys.onEscapePressed: run.listing ? run.listing = false : Panels.close()
            Keys.onDownPressed: {
                if (Settings.runHistory.length) {
                    run.listing = true;
                    history.picked = Math.min(history.entries.length - 1, history.picked + 1);
                    text = Settings.runHistory[history.picked];
                    selectAll();
                }
            }
            Keys.onUpPressed: if (history.picked > 0) {
                text = Settings.runHistory[--history.picked];
                selectAll();
            }
        }
        ClassicButton {
            x: parent.width - 19
            y: 2
            width: 17
            height: 18
            text: "▾"
            enabled: Settings.runHistory.length > 0
            onClicked: run.listing = !run.listing
        }
    }
    ClassicMenu {
        id: history
        x: box.x
        y: box.y + box.height
        width: box.width
        maximum: 126
        visible: run.listing
        entries: Settings.runHistory.map(name => ({name}))
        onHighlighted: item => picked = item
        onActivated: item => {
            field.text = entries[item].name;
            field.forceActiveFocus();
            run.listing = false;
        }
    }
    ClassicText {
        id: errorLine
        x: 11
        anchors.bottom: buttons.top
        anchors.bottomMargin: 10
        width: parent.width - 22
        color: "#9c0010"
        text: run.error
        wrapMode: Text.Wrap
    }
    Row {
        id: buttons
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 11
        spacing: 6
        ClassicButton {
            text: "OK"
            strong: field.activeFocus
            enabled: !!field.text.trim() && !process.running
            onClicked: run.go()
        }
        ClassicButton { text: "Cancel"; onClicked: Panels.close() }
        ClassicButton {
            text: "Browse..."
            onClicked: chooser.open()
        }
    }
    FileDialog {
        id: chooser
        currentFolder: "file://" + Places.home
        onAccepted: {
            field.text = decodeURIComponent(selectedFile.toString().replace(/^file:\/\//, ""));
            field.forceActiveFocus();
        }
    }
}
