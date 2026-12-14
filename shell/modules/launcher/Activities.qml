import QtQuick
import Quickshell
import Quickshell.I3
import qs.theme
import qs.components
import qs.services

Overlay {
    name: Panels.open === "apps" ? "apps" : "launcher"
    when: Theme.gnome

    content: FocusScope {
        id: root

        readonly property bool apps: Panels.open === "apps"
        readonly property bool searching: field.text.trim().length > 0
        readonly property bool compact: height < 610
        readonly property var entries: Search.apps.concat([Search.builtin[0]]).sort((a, b) => a.name.localeCompare(b.name))
        property var context: null
        property point anchor
        property int action: 0
        property bool keyboard: false
        property bool inDash: false
        readonly property var actions: {
            if (!context)
                return [];
            const app = context;
            const list = [{ name: "New Window", run: () => Search.launch(app) }];
            const favorite = Settings.gnomeFavorites.includes(app.id);
            list.push({ name: favorite ? "Remove from Favorites" : "Add to Favorites", run: () => root.pin(app.id) });
            return list;
        }

        function pin(id) {
            const favorites = Settings.gnomeFavorites;
            Settings.gnomeFavorites = favorites.includes(id) ? favorites.filter(f => f !== id) : [...favorites, id];
        }

        function menu(app, point) {
            if (!app || app.glyph || app.emoji)
                return;
            anchor = point;
            action = 0;
            context = app;
        }

        function runAction(index) {
            const item = actions[index];
            context = null;
            if (item)
                item.run();
        }

        function toggleApps() {
            field.clear();
            Panels.toggle(apps ? "launcher" : "apps");
        }

        function receive() {
            if (Panels.query || Panels.seeking) {
                field.text = Panels.query;
                Panels.query = "";
                Panels.seeking = false;
            }
            field.forceActiveFocus();
        }

        function dismiss() {
            if (context)
                context = null;
            else if (field.text)
                field.clear();
            else if (apps)
                toggleApps();
            else
                Panels.close();
        }

        function activate() {
            if (context)
                runAction(action);
            else if (inDash)
                dash.choose();
            else if (searching)
                results.choose();
            else if (apps)
                grid.choose();
            else
                spaces.choose();
        }

        function move(dx, dy, shift) {
            keyboard = true;
            if (context)
                action = (action + dx + dy + actions.length) % actions.length;
            else if (inDash)
                dash.move(dx + dy);
            else if (searching)
                results.move(dx + dy);
            else if (apps)
                grid.move(dx, dy);
            else if (shift)
                spaces.transfer(dx + dy);
            else
                spaces.move(dx, dy);
        }

        function page(by, shift) {
            keyboard = true;
            if (searching)
                results.move(by * 5);
            else if (apps)
                grid.pageBy(by);
            else if (shift)
                spaces.transfer(by);
            else
                spaces.change(by);
        }

        anchors.fill: parent
        anchors.margins: -Theme.size.gap
        focus: true
        Component.onCompleted: {
            Windows.users++;
            receive();
        }
        Component.onDestruction: Windows.users--

        Binding {
            target: Panels
            property: "searchActive"
            value: root.searching || Panels.open === "launcher"
        }

        Connections {
            target: Panels

            function onOpenChanged() {
                if (Panels.open !== "apps" && Panels.open !== "launcher")
                    return;
                root.context = null;
                root.inDash = false;
                root.keyboard = false;
                if (!Panels.query && !Panels.seeking)
                    field.clear();
                root.receive();
            }

            function onQueryChanged() {
                if (Panels.query && Panels.open === "launcher")
                    Qt.callLater(root.receive);
            }

            function onSeekingChanged() {
                if (Panels.seeking && Panels.open === "launcher")
                    Qt.callLater(root.receive);
            }
        }

        Rectangle {
            anchors.fill: parent
            color: "#222226"

            MouseArea {
                anchors.fill: parent
                onClicked: Panels.close()
            }
        }

        Rectangle {
            id: search

            anchors.horizontalCenter: parent.horizontalCenter
            y: root.compact ? 11 : Math.min(34, root.height * 0.033)
            width: Math.min(parent.width - 44, 366)
            height: Math.max(38, Theme.font.body + 22)
            radius: height / 2
            color: root.searching ? "#48484d" : "#3c3c40"
            border.color: root.searching ? "#75a9ed" : "#545459"
            border.width: root.searching ? 2 : 1

            Icon {
                id: lens

                x: field.text ? 14 : Math.max(12, (parent.width - hint.implicitWidth - 25) / 2)
                anchors.verticalCenter: parent.verticalCenter
                name: "search"
                size: 18
                color: "#dedee2"
            }

            Text {
                id: hint

                visible: field.text.length === 0
                anchors.left: lens.right
                anchors.leftMargin: 7
                anchors.verticalCenter: parent.verticalCenter
                text: "Type to search"
                font.family: Theme.font.sans
                font.pixelSize: Theme.font.body + 1
                color: "#dedee2"
            }

            TextInput {
                id: field

                anchors.fill: parent
                anchors.leftMargin: 40
                anchors.rightMargin: 36
                verticalAlignment: TextInput.AlignVCenter
                cursorVisible: text.length > 0 && activeFocus
                clip: true
                focus: true
                color: "white"
                font.family: Theme.font.sans
                font.pixelSize: Theme.font.body + 1
                selectionColor: "#1c71d8"
                selectedTextColor: "white"
                Accessible.name: "Search"
                onTextChanged: {
                    root.inDash = false;
                    root.context = null;
                }
                Keys.onPressed: event => {
                    const key = event.key;
                    const shift = !!(event.modifiers & Qt.ShiftModifier);
                    if (key === Qt.Key_Escape)
                        root.dismiss();
                    else if (key === Qt.Key_Return || key === Qt.Key_Enter) {
                        if (!event.isAutoRepeat)
                            root.activate();
                    } else if (key === Qt.Key_Tab || key === Qt.Key_Backtab) {
                        root.inDash = !root.inDash;
                        root.keyboard = true;
                    } else if (key === Qt.Key_Down || key === Qt.Key_Up)
                        root.move(0, key === Qt.Key_Down ? 1 : -1, shift);
                    else if ((key === Qt.Key_Left || key === Qt.Key_Right) && (!root.searching || root.inDash))
                        root.move(key === Qt.Key_Left ? -1 : 1, 0, shift);
                    else if (key === Qt.Key_PageDown || key === Qt.Key_PageUp)
                        root.page(key === Qt.Key_PageDown ? 1 : -1, shift);
                    else if (key === Qt.Key_Menu || (shift && key === Qt.Key_F10)) {
                        const entry = root.inDash ? dash.current : root.searching ? results.current : root.apps ? grid.current : null;
                        root.menu(entry, Qt.point(root.width / 2, root.height / 2));
                    } else if (key === Qt.Key_Delete && !root.searching && !root.apps && !root.inDash && !root.context && !event.isAutoRepeat)
                        spaces.closeSelected();
                    else if (!root.context)
                        return;
                    event.accepted = true;
                }
            }

            Icon {
                anchors.right: parent.right
                anchors.rightMargin: 11
                anchors.verticalCenter: parent.verticalCenter
                visible: !!field.text
                name: "cancel"
                size: 18
                color: "#dedee2"

                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -6
                    onClicked: field.clear()
                }
            }
        }

        Item {
            id: area

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: search.bottom
            anchors.topMargin: root.compact ? 10 : 22
            anchors.bottom: dash.top
            anchors.bottomMargin: root.compact ? 8 : 20

            ActivitySpaces {
                id: spaces

                controller: root
                visible: !root.searching
                width: parent.width
                height: root.apps ? Math.min(parent.height * 0.205, 108) : parent.height
            }

            ActivityGrid {
                id: grid

                controller: root
                visible: root.apps && !root.searching
                anchors.fill: parent
                anchors.topMargin: root.apps ? spaces.height + 8 : 0
            }

            ActivityResults {
                id: results

                controller: root
                term: field.text.trim()
                visible: root.searching
                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(710, parent.width - 32)
                height: parent.height
            }
        }

        ActivityDash {
            id: dash

            controller: root
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: root.compact ? 9 : 17
        }

        MouseArea {
            anchors.fill: parent
            visible: root.context !== null
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: root.context = null
        }

        Rectangle {
            visible: root.context !== null
            width: Math.min(root.width - 16, Math.max(205, Theme.font.body * 16))
            height: actionsColumn.height + 12
            x: Math.max(8, Math.min(root.width - width - 8, root.anchor.x - width / 2))
            y: Math.max(8, Math.min(root.height - height - 8, root.anchor.y - height - 8))
            color: "#36363a"
            border.color: "#606064"
            radius: 16

            Column {
                id: actionsColumn

                x: 6
                y: 6
                width: parent.width - 12

                Repeater {
                    model: root.actions

                    Rectangle {
                        id: option

                        required property int index
                        required property var modelData
                        width: actionsColumn.width
                        height: Math.max(34, Theme.font.body + 16)
                        radius: 10
                        color: root.action === index ? "#57575b" : "transparent"

                        Text {
                            x: 12
                            width: parent.width - 24
                            anchors.verticalCenter: parent.verticalCenter
                            text: option.modelData.name
                            font.family: Theme.font.sans
                            font.pixelSize: Theme.font.body
                            color: "white"
                            elide: Text.ElideRight
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onEntered: root.action = option.index
                            onClicked: root.runAction(option.index)
                        }
                    }
                }
            }
        }
    }
}
