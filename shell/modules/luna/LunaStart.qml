import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services

Overlay {
    name: "start"
    when: Theme.layout === "luna"
    dim: false

    content: FocusScope {
        id: scope

        property int index: 0
        property bool programs: false
        property int program: 0
        property string person: Quickshell.env("USER")
        property string typed: ""
        property string problem: ""

        readonly property var defaults: ["pcmanfm-qt", "foot", "brave-browser", "firefox", "org.mozilla.firefox"]
        readonly property var pinnedApps: {
            const apps = Search.apps;
            const ids = Luna.custom ? Luna.pinned : defaults;
            const found = [];
            const seen = {};
            for (const id of ids) {
                const app = apps.find(entry => entry.id === id);
                if (app && !seen[app.id]) {
                    seen[app.id] = true;
                    found.push(app);
                }
            }
            return found.slice(0, 6);
        }
        readonly property var frequent: {
            const apps = Search.apps;
            const skip = {};
            for (const app of pinnedApps)
                skip[app.id] = true;
            const picked = [];
            for (const recent of Launches.recent) {
                const app = apps.find(entry => entry.id === recent.id);
                if (app && !skip[app.id]) {
                    skip[app.id] = true;
                    picked.push(app);
                }
                if (picked.length === 4)
                    break;
            }
            return picked;
        }
        readonly property var shown: pinnedApps.concat(frequent)
        readonly property var places: [
            { id: "documents", name: "My Documents", place: "documents", icon: "folder-documents" },
            { id: "pictures", name: "My Pictures", place: "pictures", icon: "folder-pictures" },
            { id: "music", name: "My Music", place: "music", icon: "folder-music" },
            { id: "computer", name: "My Computer", place: "computer", icon: "computer" },
            { id: "lunarecent", name: "My Recent Documents", page: "lunarecent", icon: "document-open-recent" },
            { id: "lunanet", name: "My Network Places", page: "lunanet", icon: "network-workgroup" },
            { id: "lunapanel", name: "Control Panel", page: "lunapanel", icon: "preferences-system" },
            { id: "lunahelp", name: "Help and Support", page: "lunahelp", icon: "help-browser" },
            { id: "lunafind", name: "Search", page: "lunafind", icon: "edit-find" },
            { id: "lunarun", name: "Run", page: "lunarun", icon: "system-run" }
        ]
        readonly property var catalog: Search.apps.slice().sort((a, b) => a.name.localeCompare(b.name))
        readonly property var rows: {
            const list = [{ kind: "personal", id: "personal", name: person || "Personal folder" }];
            for (const app of shown)
                list.push({ kind: "app", id: "app:" + app.id, name: app.name, app });
            list.push({ kind: "programs", id: "programs", name: "All Programs" });
            for (const place of places)
                list.push({
                    kind: place.page ? "page" : "place",
                    id: place.id,
                    name: place.name,
                    place: place.place,
                    page: place.page
                });
            list.push({ kind: "session", id: "logoff", name: "Log Off", intent: "logoff" });
            list.push({ kind: "session", id: "turnoff", name: "Turn Off Computer", intent: "turnoff" });
            return list;
        }

        function lit(id) {
            return !programs && rows[index] && rows[index].id === id;
        }

        function pin(id) {
            const had = (Luna.custom ? Luna.pinned : defaults).indexOf(id) >= 0;
            Luna.pin(id);
            problem = had ? "Removed from the Start menu" : "Pinned to the Start menu";
        }

        function launch(entry) {
            if (!entry)
                return;
            Launches.record(entry.id);
            entry.execute();
            Panels.close();
        }

        function openPlace(place) {
            if (place === "settings") {
                Panels.settings("home");
                return;
            }
            const path = place === "computer" ? "/" : (Places.find(place) || {}).path;
            if (!path) {
                problem = "That folder is not available";
                return;
            }
            problem = "";
            opener.command = ["xdg-open", path];
            opener.running = true;
        }

        function session(intent) {
            if (intent === "logoff") {
                Panels.open = "lunalog";
                return;
            }
            Luna.intent = intent;
            Panels.open = "session";
        }

        function activate() {
            if (programs) {
                launch(catalog[program]);
                return;
            }
            const row = rows[index];
            if (!row)
                return;
            if (row.kind === "personal")
                openPlace("personal");
            else if (row.kind === "app")
                launch(row.app);
            else if (row.kind === "programs") {
                programs = true;
                program = 0;
            }             else if (row.kind === "place")
                openPlace(row.place);
            else if (row.kind === "page")
                Panels.open = row.page;
            else if (row.kind === "session")
                session(row.intent);
        }

        function choose(id) {
            const at = rows.findIndex(row => row.id === id);
            if (at >= 0)
                index = at;
            programs = false;
            activate();
        }

        function move(dx, dy) {
            typed = "";
            if (programs) {
                if (dx < 0)
                    programs = false;
                if (catalog.length > 0 && dy !== 0)
                    program = (program + dy + catalog.length) % catalog.length;
                return;
            }
            if (dx > 0 && rows[index] && rows[index].id === "programs") {
                programs = true;
                program = 0;
                return;
            }
            if (rows.length === 0)
                return;
            if (dy !== 0)
                index = (index + dy + rows.length) % rows.length;
        }

        anchors.fill: parent
        focus: true
        Component.onCompleted: forceActiveFocus()
        onRowsChanged: if (index >= rows.length)
            index = Math.max(0, rows.length - 1)
        Keys.onEscapePressed: event => {
            if (programs)
                programs = false;
            else
                Panels.close();
            event.accepted = true;
        }
        Keys.onUpPressed: event => {
            move(0, -1);
            event.accepted = true;
        }
        Keys.onDownPressed: event => {
            move(0, 1);
            event.accepted = true;
        }
        Keys.onLeftPressed: event => {
            move(-1, 0);
            event.accepted = true;
        }
        Keys.onRightPressed: event => {
            move(1, 0);
            event.accepted = true;
        }
        Keys.onReturnPressed: event => {
            activate();
            event.accepted = true;
        }
        Keys.onEnterPressed: event => {
            activate();
            event.accepted = true;
        }
        Keys.onPressed: event => {
            const plain = event.modifiers === Qt.NoModifier || event.modifiers === Qt.ShiftModifier;
            if (!plain || !event.text || event.text.trim().length !== 1)
                return;
            typed += event.text.toLocaleLowerCase();
            typedReset.restart();
            const names = programs ? catalog.map(app => app.name) : rows.map(row => row.name);
            const found = names.findIndex(name => name.toLocaleLowerCase().startsWith(typed));
            if (found >= 0) {
                if (programs)
                    program = found;
                else
                    index = found;
            }
            event.accepted = true;
        }

        Timer {
            id: typedReset

            interval: 800
            onTriggered: scope.typed = ""
        }

        Process {
            id: account

            command: ["igris", "account"]
            running: true
            stdout: StdioCollector {
                onStreamFinished: {
                    try {
                        const data = JSON.parse(text);
                        scope.person = data.name || data.user || scope.person;
                    } catch (e) {
                        scope.problem = "Could not read the account name";
                    }
                }
            }
            onExited: code => {
                if (code !== 0)
                    scope.problem = "Could not read the account name";
            }
        }

        Process {
            id: opener

            onExited: code => {
                if (code === 0)
                    Panels.close();
                else
                    scope.problem = "Could not open that folder";
            }
        }

        Rectangle {
            id: menu

            anchors.left: parent.left
            anchors.bottom: parent.bottom
            width: 430
            height: Math.min(560, parent.height)
            color: Luna.blueEdge
            border.width: 1
            border.color: "#001a66"

            Rectangle {
                id: header

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 3
                height: 58
                gradient: Gradient {
                    GradientStop { position: 0; color: Luna.blueTop }
                    GradientStop { position: 1; color: Luna.blueBottom }
                }

                Avatar {
                    id: face

                    x: 8
                    anchors.verticalCenter: parent.verticalCenter
                    size: 42
                }

                Text {
                    anchors.left: face.right
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    text: scope.person || "Personal folder"
                    color: "#ffffff"
                    elide: Text.ElideRight
                    font.family: Luna.face
                    font.pixelSize: Luna.text + 3
                    font.bold: true
                }

                MouseArea {
                    anchors.fill: parent
                    onClicked: scope.choose("personal")
                }
            }

            Rectangle {
                id: body

                anchors.top: header.bottom
                anchors.bottom: footer.top
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.leftMargin: 3
                anchors.rightMargin: 3
                color: Luna.paper

                Rectangle {
                    id: leftPane

                    width: parent.width * 0.52
                    height: parent.height
                    color: Luna.paper

                    Column {
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 1

                        Repeater {
                            model: scope.shown

                            Rectangle {
                                id: programRow

                                required property var modelData
                                width: parent.width
                                height: 28
                                radius: 3
                                color: scope.lit("app:" + modelData.id) ? Luna.highlight : "transparent"

                                IconImage {
                                    id: programIcon

                                    x: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    implicitSize: 16
                                    source: Quickshell.iconPath(programRow.modelData.icon, "application-x-executable")
                                }

                                Text {
                                    anchors.left: programIcon.right
                                    anchors.leftMargin: 6
                                    anchors.right: parent.right
                                    anchors.rightMargin: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: programRow.modelData.name
                                    color: scope.lit("app:" + programRow.modelData.id) ? "#ffffff" : Luna.ink
                                    elide: Text.ElideRight
                                    font.family: Luna.face
                                    font.pixelSize: Luna.text
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onClicked: mouse => mouse.button === Qt.RightButton ? scope.pin(programRow.modelData.id) : scope.choose("app:" + programRow.modelData.id)
                                }
                            }
                        }

                        Item {
                            width: 1
                            height: Math.max(0, leftPane.height - 8 - programsButton.height - scope.shown.length * 29)
                        }

                        Rectangle {
                            id: programsButton

                            width: parent.width
                            height: 30
                            radius: 3
                            color: scope.lit("programs") || scope.programs ? Luna.highlight : "transparent"

                            Text {
                                anchors.left: parent.left
                                anchors.leftMargin: 8
                                anchors.right: arrow.left
                                anchors.verticalCenter: parent.verticalCenter
                                text: "All Programs"
                                color: scope.lit("programs") || scope.programs ? "#ffffff" : Luna.ink
                                font.family: Luna.face
                                font.pixelSize: Luna.text
                                font.bold: true
                            }

                            Text {
                                id: arrow

                                anchors.right: parent.right
                                anchors.rightMargin: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: ">"
                                color: scope.lit("programs") || scope.programs ? "#ffffff" : Luna.ink
                                font.family: Luna.face
                                font.pixelSize: Luna.text
                                font.bold: true
                            }

                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onEntered: programHover.restart()
                                onExited: programHover.stop()
                                onClicked: scope.choose("programs")
                            }

                            Timer {
                                id: programHover

                                interval: 280
                                onTriggered: {
                                    const at = scope.rows.findIndex(row => row.id === "programs");
                                    if (at >= 0)
                                        scope.index = at;
                                    scope.programs = true;
                                    scope.program = 0;
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    anchors.left: leftPane.right
                    width: parent.width - leftPane.width
                    height: parent.height
                    color: Luna.pane
                    clip: true

                    Column {
                        anchors.fill: parent
                        anchors.margins: 4
                        spacing: 1

                        Repeater {
                            model: scope.places

                            Rectangle {
                                id: placeRow

                                required property var modelData
                                width: parent.width
                                height: 32
                                radius: 3
                                color: scope.lit(modelData.id) ? Luna.highlight : "transparent"

                                IconImage {
                                    id: placeIcon

                                    x: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    implicitSize: 18
                                    source: Quickshell.iconPath(placeRow.modelData.icon, "folder")
                                }

                                Text {
                                    anchors.left: placeIcon.right
                                    anchors.leftMargin: 8
                                    anchors.right: parent.right
                                    anchors.rightMargin: 6
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: placeRow.modelData.name
                                    color: scope.lit(placeRow.modelData.id) ? "#ffffff" : Luna.ink
                                    elide: Text.ElideRight
                                    font.family: Luna.face
                                    font.pixelSize: Luna.text
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: scope.choose(placeRow.modelData.id)
                                }
                            }
                        }
                    }
                }
            }

            Rectangle {
                id: footer

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 3
                height: scope.problem === "" ? 42 : 62
                gradient: Gradient {
                    GradientStop { position: 0; color: Luna.blue }
                    GradientStop { position: 1; color: Luna.blueBottom }
                }

                Row {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    height: 36

                    Rectangle {
                        width: parent.width / 2
                        height: parent.height
                        color: scope.lit("logoff") ? "#3a7ee0" : "transparent"

                        Text {
                            anchors.centerIn: parent
                            width: parent.width - 8
                            text: "Log Off"
                            color: "#ffffff"
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            font.family: Luna.face
                            font.pixelSize: Luna.text
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: scope.choose("logoff")
                        }
                    }

                    Rectangle {
                        width: parent.width / 2
                        height: parent.height
                        color: scope.lit("turnoff") ? "#3a7ee0" : "transparent"

                        Text {
                            anchors.centerIn: parent
                            width: parent.width - 8
                            text: "Turn Off Computer"
                            color: "#ffffff"
                            horizontalAlignment: Text.AlignHCenter
                            elide: Text.ElideRight
                            font.family: Luna.face
                            font.pixelSize: Luna.text
                            font.bold: true
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: scope.choose("turnoff")
                        }
                    }
                }

                Text {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    anchors.margins: 4
                    visible: scope.problem !== ""
                    text: scope.problem
                    color: "#ffe08a"
                    elide: Text.ElideRight
                    font.family: Luna.face
                    font.pixelSize: Luna.text
                }
            }
        }

        Rectangle {
            id: programMenu

            visible: scope.programs
            anchors.bottom: menu.bottom
            x: menu.x + menu.width + width > parent.width ? Math.max(0, menu.x - width) : menu.x + menu.width
            width: 240
            height: menu.height
            color: Luna.paper
            border.width: 2
            border.color: Luna.blueEdge

            Text {
                anchors.centerIn: parent
                visible: scope.catalog.length === 0
                width: parent.width - 16
                text: "No programs to show"
                color: Luna.ink
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.Wrap
                font.family: Luna.face
                font.pixelSize: Luna.text
            }

            ListView {
                id: list

                anchors.fill: parent
                anchors.margins: 4
                anchors.bottomMargin: 22
                visible: scope.catalog.length > 0
                clip: true
                model: scope.catalog
                currentIndex: scope.program
                boundsBehavior: Flickable.StopAtBounds
                onCurrentIndexChanged: if (scope.programs)
                    positionViewAtIndex(currentIndex, ListView.Contain)

                delegate: Rectangle {
                    id: catalogRow

                    required property var modelData
                    required property int index
                    width: list.width
                    height: 26
                    radius: 2
                    color: scope.program === index ? Luna.highlight : "transparent"

                    IconImage {
                        id: catalogIcon

                        x: 4
                        anchors.verticalCenter: parent.verticalCenter
                        implicitSize: 16
                        source: Quickshell.iconPath(catalogRow.modelData.icon, "application-x-executable")
                    }

                    Text {
                        anchors.left: catalogIcon.right
                        anchors.leftMargin: 6
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        text: catalogRow.modelData.name
                        color: scope.program === catalogRow.index ? "#ffffff" : Luna.ink
                        elide: Text.ElideRight
                        font.family: Luna.face
                        font.pixelSize: Luna.text
                    }

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: mouse => {
                            scope.program = catalogRow.index;
                            if (mouse.button === Qt.RightButton)
                                scope.pin(catalogRow.modelData.id);
                            else
                                scope.launch(catalogRow.modelData);
                        }
                    }
                }
            }

            Text {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 4
                text: "Right-click a program to pin it"
                color: Luna.ink
                elide: Text.ElideRight
                font.family: Luna.face
                font.pixelSize: Math.max(10, Luna.text - 1)
            }
        }
    }
}
