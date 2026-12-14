import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services
import "../../lib/luna.js" as Menu

Overlay {
    name: "launcher"
    when: Theme.layout === "luna"

    content: FocusScope {
        id: scope

        readonly property var pins: Luna.custom ? Luna.pinned : Luna.defaults
        readonly property var apps: Menu.frequentApps(Search.apps, Launches.counts, pins, 6, Math.max(2, 8 - pins.length))
        readonly property var shown: Settings.legacyPrograms ? apps.pinned.concat(apps.recent) : apps.pinned
        readonly property var places: [
            { name: "My Documents", place: "documents", icon: "folder-documents" },
            { name: "My Recent Documents", page: "lunarecent", icon: "folder-recent" },
            { name: "My Pictures", place: "pictures", icon: "folder-pictures" },
            { name: "My Music", place: "music", icon: "folder-music" },
            { name: "My Computer", place: "computer", icon: "computer" },
            { name: "My Network Places", page: "lunanet", icon: "network-workgroup" },
            { name: "Control Panel", page: "lunapanel", icon: "preferences-system" },
            { name: "Printers and Faxes", page: "lunaprint", icon: "printer" },
            { name: "Help and Support", page: "keys", icon: "help-browser" },
            { name: "Search", page: "lunafind", icon: "system-search" },
            { name: "Run...", page: "run", icon: "utilities-terminal" }
        ].filter(item => Settings.legacyDocuments || item.page !== "lunarecent")
        readonly property var rows: shown.concat([{ name: "All Programs" }], places, [{ name: "Log Off", page: "lunalog" }, { name: "Turn Off Computer", page: "session" }])
        readonly property var catalog: {
            if (!programs)
                return [];
            const tree = Menu.categorizeApps(Search.apps);
            return tree.folders.concat(tree.loose);
        }
        readonly property var childrenList: catalog[folder]?.apps ?? []
        property int index: -1
        property bool programs: false
        property int program: 0
        property int folder: -1
        property int child: 0
        property string typed: ""
        property string problem: ""
        property string person: Quickshell.env("USER") || "User"

        function pin(app) {
            problem = pins.includes(app.id) ? "Removed from Start" : "Pinned to Start";
            Luna.pin(app.id);
            message.restart();
        }

        function openPlace(key) {
            const path = Luna.place(key);
            if (path) {
                opener.command = ["igris", "reveal", path];
                opener.running = true;
            } else
                problem = "That folder is unavailable.";
        }

        function select(at) {
            hover.stop();
            folder = -1;
            programs = false;
            index = at;
        }

        function activate(at) {
            select(at);
            const row = rows[at];
            if (!row)
                return;
            if (at === shown.length) {
                programs = true;
                program = 0;
            } else if (row.place)
                openPlace(row.place);
            else if (row.page)
                Panels.toggle(row.page);
            else
                Search.launch(row);
        }

        function choose(at, pinItem) {
            const app = catalog[at];
            if (!app)
                return;
            hover.stop();
            program = at;
            if (app.apps) {
                folder = at;
                child = 0;
            } else if (pinItem)
                pin(app);
            else
                Search.launch(app);
        }

        function back() {
            hover.stop();
            if (folder >= 0)
                folder = -1;
            else if (programs)
                programs = false;
            else
                Panels.close();
        }

        function move(delta) {
            typed = "";
            hover.stop();
            if (folder >= 0)
                child = (child + delta + childrenList.length) % childrenList.length;
            else if (programs)
                program = (program + delta + catalog.length) % Math.max(1, catalog.length);
            else if (index < 0)
                index = delta > 0 ? 0 : rows.length - 1;
            else
                index = (index + delta + rows.length) % rows.length;
        }

        function enter() {
            if (folder >= 0)
                Search.launch(childrenList[child]);
            else if (programs)
                choose(program, false);
            else
                activate(Math.max(0, index));
        }

        anchors.fill: parent
        focus: true
        function redirect() {
            if (Panels.open === "launcher" && (Panels.query || Panels.seeking))
                Panels.open = "lunafind";
        }

        Component.onCompleted: {
            forceActiveFocus();
            Qt.callLater(redirect);
        }

        Connections {
            target: Panels

            function onQueryChanged() {
                Qt.callLater(scope.redirect);
            }

            function onSeekingChanged() {
                Qt.callLater(scope.redirect);
            }
        }
        Keys.onEscapePressed: back()
        Keys.onUpPressed: move(-1)
        Keys.onDownPressed: move(1)
        Keys.onLeftPressed: {
            if (programs)
                back();
            else
                index = Math.max(0, Math.min(shown.length, index - shown.length - 1));
        }
        Keys.onRightPressed: {
            if (folder >= 0)
                return;
            if (programs) {
                if (catalog[program]?.apps)
                    choose(program, false);
            } else if (index < 0 || index === shown.length)
                activate(shown.length);
            else if (index < shown.length)
                index += shown.length + 1;
        }
        Keys.onReturnPressed: enter()
        Keys.onEnterPressed: enter()
        Keys.onPressed: event => {
            if ((event.modifiers & ~Qt.ShiftModifier) || !event.text || event.text.trim().length !== 1)
                return;
            typed += event.text.toLocaleLowerCase();
            reset.restart();
            const list = folder >= 0 ? childrenList : programs ? catalog : rows;
            const at = list.findIndex(item => item.name.toLocaleLowerCase().startsWith(typed));
            if (at >= 0) {
                if (folder >= 0)
                    child = at;
                else if (programs)
                    program = at;
                else
                    index = at;
            }
            event.accepted = true;
        }

        Timer {
            id: hover
            interval: 270
            onTriggered: {
                if (!scope.programs)
                    scope.activate(scope.shown.length);
                else if (scope.catalog[scope.program]?.apps)
                    scope.choose(scope.program, false);
                else
                    scope.folder = -1;
            }
        }

        Timer {
            id: message
            interval: 1700
            onTriggered: scope.problem = ""
        }

        Timer {
            id: reset
            interval: 800
            onTriggered: scope.typed = ""
        }

        Process {
            id: opener

            onExited: code => {
                if (code === 0)
                    Panels.close();
                else
                    scope.problem = "Could not open that folder.";
            }
        }

        Rectangle {
            id: menu

            x: -Theme.size.gap
            anchors.bottom: parent.bottom
            anchors.bottomMargin: -Theme.size.gap * 2
            width: Math.min(parent.width, Math.max(385, Luna.text * 33))
            height: Math.min(parent.height + Theme.size.gap * 2, Math.max(478, Luna.text * 42))
            color: "#145dd5"
            topLeftRadius: 7
            topRightRadius: 7
            border.color: "#003398"

            MouseArea { anchors.fill: parent }

            Rectangle {
                id: header

                x: 1
                y: 1
                width: parent.width - 2
                height: 63
                topLeftRadius: 6
                topRightRadius: 6
                gradient: Gradient {
                    GradientStop { position: 0; color: "#78adee" }
                    GradientStop { position: 0.08; color: "#1763cd" }
                    GradientStop { position: 1; color: "#4895f3" }
                }

                Rectangle {
                    id: portrait

                    x: 8
                    y: 7
                    width: 48
                    height: 48
                    radius: 5
                    color: "white"
                    border.color: "#164e9d"

                    Avatar {
                        anchors.centerIn: parent
                        size: 42
                        fallback: Qt.resolvedUrl("portrait.svg")
                        radius: 3
                    }
                }

                Text {
                    x: 64
                    width: parent.width - 76
                    anchors.verticalCenter: parent.verticalCenter
                    text: scope.person
                    color: "white"
                    style: Text.Raised
                    styleColor: "#1a416d"
                    elide: Text.ElideRight
                    font.family: Luna.face
                    font.pixelSize: Luna.text + 6
                    font.bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: mouse => mouse.x < 60 ? Panels.toggle("lunaaccount") : scope.openPlace("personal")
                }

                Rectangle {
                    anchors.bottom: parent.bottom
                    width: parent.width
                    height: 2
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: "#ffc154" }
                        GradientStop { position: 0.45; color: "#f98d13" }
                        GradientStop { position: 1; color: "white" }
                    }
                }
            }

            Rectangle {
                id: body

                x: 2
                width: parent.width - 4
                anchors.top: header.bottom
                anchors.bottom: footer.top
                color: Luna.paper

                Column {
                    id: appColumn

                    x: 3
                    y: 4
                    width: Math.floor(parent.width / 2) - 6

                    Repeater {
                        model: scope.shown

                        Item {
                            id: programRow

                            required property var modelData
                            required property int index
                            readonly property bool hot: scope.index === index
                            readonly property bool pinned: index < scope.apps.pinned.length
                            readonly property bool rule: index === scope.apps.pinned.length - 1
                            readonly property string category: modelData.categories?.includes("WebBrowser") ? "Internet" : modelData.categories?.includes("Email") ? "E-mail" : modelData.genericName || ""
                            width: appColumn.width
                            height: Math.floor((body.height - 44) / 8) + (rule ? 6 : 0)

                            Rectangle {
                                anchors.fill: parent
                                anchors.bottomMargin: programRow.rule ? 6 : 0
                                color: programRow.hot ? Luna.highlight : "transparent"

                                LunaIcon {
                                    x: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    size: Math.min(32, parent.height - 2)
                                    name: programRow.modelData.icon || programRow.modelData.id
                                    app: programRow.modelData.id
                                }

                                Column {
                                    x: 41
                                    width: parent.width - x - 3
                                    anchors.verticalCenter: parent.verticalCenter

                                    Text {
                                        visible: programRow.pinned && text && parent.parent.height >= Luna.text * 2.5
                                        width: parent.width
                                        text: programRow.category
                                        color: programRow.hot ? "white" : "black"
                                        elide: Text.ElideRight
                                        font.family: Luna.face
                                        font.pixelSize: Luna.text
                                        font.bold: true
                                    }

                                    Text {
                                        width: parent.width
                                        text: programRow.modelData.name
                                        color: programRow.hot ? "white" : programRow.pinned && programRow.category ? "#666666" : "black"
                                        elide: Text.ElideRight
                                        font.family: Luna.face
                                        font.pixelSize: Luna.text
                                    }
                                }
                            }

                            Rectangle {
                                visible: programRow.rule
                                x: 8
                                width: parent.width - 16
                                y: parent.height - 3
                                height: 1
                                color: "#c6c6c6"
                            }

                            MouseArea {
                                anchors.fill: parent
                                acceptedButtons: Qt.LeftButton | Qt.RightButton
                                hoverEnabled: true
                                onPositionChanged: scope.select(programRow.index)
                                onClicked: mouse => mouse.button === Qt.RightButton ? scope.pin(programRow.modelData) : scope.activate(programRow.index)
                            }
                        }
                    }
                }

                Rectangle {
                    x: appColumn.x
                    y: parent.height - 30
                    width: appColumn.width
                    height: 1
                    color: "#c6c6c6"

                    Rectangle {
                        id: all

                        readonly property bool hot: scope.index === scope.shown.length
                        y: 2
                        width: parent.width
                        height: 26
                        color: hot ? Luna.highlight : "white"

                        Row {
                            anchors.centerIn: parent
                            spacing: 9

                            Text {
                                anchors.verticalCenter: parent.verticalCenter
                                text: "All Programs"
                                color: all.hot ? "white" : "black"
                                font.family: Luna.face
                                font.bold: true
                                font.pixelSize: Luna.text
                            }

                            Image {
                                width: 18
                                height: 18
                                source: "arrow.svg"
                            }
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: {
                                if (!scope.programs) {
                                    scope.index = scope.shown.length;
                                    hover.restart();
                                }
                            }
                            onExited: hover.stop()
                            onClicked: scope.activate(scope.shown.length)
                        }
                    }
                }

                Rectangle {
                    id: placeColumn

                    anchors.right: parent.right
                    width: Math.ceil(parent.width / 2)
                    height: parent.height
                    color: Luna.pane

                    Rectangle {
                        width: 1
                        height: parent.height
                        color: "#99bdeb"
                    }

                    Column {
                        x: 3
                        y: 3
                        width: parent.width - 6

                        Repeater {
                            model: scope.places

                            Item {
                                id: place

                                required property int index
                                required property var modelData
                                readonly property bool rule: modelData.page === "lunapanel" || modelData.page === "keys"
                                readonly property int at: scope.shown.length + index + 1
                                readonly property bool hot: scope.index === at
                                width: parent.width
                                height: Math.floor((placeColumn.height - 20) / scope.places.length) + (rule ? 7 : 0)

                                Rectangle {
                                    y: 3
                                    x: 6
                                    width: parent.width - 12
                                    height: 1
                                    visible: place.rule
                                    color: "#99bdeb"
                                }

                                Rectangle {
                                    anchors.fill: parent
                                    anchors.topMargin: place.rule ? 7 : 0
                                    color: place.hot ? Luna.highlight : "transparent"

                                    LunaIcon {
                                        x: 4
                                        anchors.verticalCenter: parent.verticalCenter
                                        size: Math.min(24, parent.height - 2)
                                        name: place.modelData.icon
                                    }

                                    Text {
                                        x: 34
                                        width: parent.width - 37
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: place.modelData.name
                                        color: place.hot ? "white" : Luna.ink
                                        elide: Text.ElideRight
                                        font.family: Luna.face
                                        font.pixelSize: Luna.text
                                        font.bold: place.index < 6 && place.index !== 1
                                    }
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onPositionChanged: scope.select(place.at)
                                    onClicked: scope.activate(place.at)
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: footer

                anchors.bottom: parent.bottom
                width: parent.width
                height: scope.problem ? 57 : 40
                gradient: Gradient {
                    GradientStop { position: 0; color: "#418ae3" }
                    GradientStop { position: 1; color: "#1060ce" }
                }

                Row {
                    anchors.right: parent.right
                    anchors.rightMargin: 7
                    y: 3
                    spacing: 3

                    Repeater {
                        model: 2

                        Rectangle {
                            id: option

                            required property int index
                            readonly property int at: scope.rows.length - 2 + index
                            width: label.implicitWidth + 39
                            height: 33
                            color: scope.index === at ? "#1554ba" : "transparent"

                            LunaSymbol {
                                x: 4
                                anchors.verticalCenter: parent.verticalCenter
                                size: 23
                                action: option.index === 0 ? "logoff" : "turnoff"
                            }

                            Text {
                                id: label

                                x: 32
                                anchors.verticalCenter: parent.verticalCenter
                                text: scope.rows[option.at].name
                                color: "white"
                                font.family: Luna.face
                                font.pixelSize: Luna.text
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onPositionChanged: scope.select(option.at)
                                onClicked: scope.activate(option.at)
                            }
                        }
                    }
                }

                Text {
                    x: 8
                    y: 37
                    text: scope.problem
                    color: "white"
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                }
            }
        }

        LunaPrograms {
            id: programsMenu

            visible: scope.programs
            entries: scope.catalog
            selected: scope.program
            available: menu.height - footer.height
            x: Math.max(0, Math.min(menu.width / 2 - 24, parent.width - 2 * width + 2))
            anchors.bottom: menu.bottom
            anchors.bottomMargin: footer.height
            onPoint: at => {
                if (scope.program !== at || !hover.running) {
                    scope.program = at;
                    hover.restart();
                }
            }
            onChoose: (at, pin) => scope.choose(at, pin)
        }

        LunaPrograms {
            visible: scope.folder >= 0
            entries: scope.childrenList
            selected: scope.child
            available: parent.height
            x: Math.min(programsMenu.x + programsMenu.width - 2, parent.width - width)
            y: Math.min(parent.height - height, Math.max(0, programsMenu.y + programsMenu.offset))
            onPoint: at => {
                hover.stop();
                scope.child = at;
            }
            onChoose: (at, pin) => pin ? scope.pin(entries[at]) : Search.launch(entries[at])
        }
    }
}
