import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.theme
import qs.components
import qs.services
import "../../lib/fuzzy.js" as Fuzzy

Overlay {
    name: "launcher"
    when: Theme.style === "windows"
    dim: !Theme.fluent

    content: FocusScope {
        focus: true

        Panel {
            id: panel

            color: Settings.accentBars && Theme.fluent ? Theme.tinted : Theme.acrylic

            readonly property var apps: Search.apps
            readonly property string mode: Search.mode(input.text)
            readonly property string rest: Search.rest(input.text)
            property bool seeker: false
            readonly property bool start: mode === "apps" && input.text === "" && !seeker
            Binding {
                target: Panels
                property: "searchActive"
                value: !panel.start
                when: Panels.open === "launcher"
            }

            readonly property bool seekHome: fluent && seeker && input.text === ""
            readonly property var favorites: Fuzzy.rank("", apps, 6, Launches.counts)
            readonly property bool fluent: Theme.style === "windows"
            readonly property bool searching: fluent && mode === "apps" && input.text !== "" && answer === ""
            readonly property var recommended: {
                if (!start || !Settings.startRecommended)
                    return [];
                const apps = Launches.recent.slice(0, 3).map(r => {
                    const app = panel.apps.find(a => a.id === r.id);
                    return app ? { name: app.name, icon: app.icon, at: r.at, app } : null;
                }).filter(r => r);
                const fresh = Launches.added.slice(0, 2).map(r => {
                    const app = panel.apps.find(a => a.id === r.id);
                    return app && !apps.some(x => x.app === app) ? { name: app.name, icon: app.icon, at: r.at, app, fresh: true } : null;
                }).filter(r => r);
                const files = Recent.files.map(f => ({ name: f.name, path: f.path, at: f.at }));
                return fresh.concat(apps.concat(files).sort((a, b) => b.at - a.at)).slice(0, 6);
            }
            objectName: "host"
            property var category: null
            readonly property int columns: Math.max(3, Math.min(6, Math.floor(column.width / 87)))
            readonly property int limit: columns * 2
            readonly property var displayed: Settings.startExpanded ? pinned : pinned.slice(0, limit)
            readonly property var directory: category ? category.apps : Settings.startView === "category" ? [] : everything
            readonly property bool listing: category !== null || Settings.startView === "list"
            readonly property int stride: listing ? 1 : columns
            readonly property int tileHeight: Math.max(80, 52 + 2 * Theme.font.small)
            property bool navigating: false
            property string menu: ""
            property var target: null
            property point spot: Qt.point(0, 0)
            readonly property var choices: menu === "power" ? [["lock", "Lock"], ["bedtime", "Sleep"], ["power_settings_new", "Shut down"], ["restart_alt", "Restart"]] : menu === "account" ? [["manage_accounts", "Change account settings"], ["lock", "Lock"], ["logout", "Sign out"]] : menu === "app" && target ? [["open_in_new", "Open"], ["settings", "App settings"], ["keep", Settings.pinned.includes(target.id) ? "Unpin from Start" : "Pin to Start"], ["push_pin", Settings.taskbar.includes(target.id) ? "Unpin from taskbar" : "Pin to taskbar"], ["folder_open", "Open file location"]].concat(Settings.pinned.indexOf(target.id) > 0 ? [["arrow_upward", "Move to front"]] : []).concat([["delete", "Uninstall"]]) : []
            readonly property var everything: apps.slice().sort((a, b) => a.name.localeCompare(b.name))
            readonly property var pinned: Settings.pinned.map(id => id.startsWith("folder:") ? folderOf(id) : apps.find(a => a.id === id)).filter(a => a)
            property var folder: null
            readonly property var opened: folder ? pinned.find(p => p.folder && p.id === folder) ?? null : null

            function folderOf(id) {
                const parts = id.slice(7).split("|");
                const list = parts.slice(1).map(a => apps.find(e => e.id === a)).filter(e => e);
                return list.length ? {
                    id,
                    folder: true,
                    name: parts[0] || "Folder",
                    apps: list
                } : null;
            }

            function merge(source, target) {
                if (source.folder || source.id === target.id)
                    return;
                const list = Array.from(Settings.pinned).filter(id => id !== source.id);
                const at = list.indexOf(target.id);
                if (target.folder) {
                    list[at] = target.id + "|" + source.id;
                    if (folder === target.id)
                        folder = list[at];
                } else if (at >= 0) {
                    list[at] = "folder:Folder|" + target.id + "|" + source.id;
                } else {
                    list.push("folder:Folder|" + target.id + "|" + source.id);
                }
                Settings.pinned = list;
            }

            function unfold(entry, app) {
                const parts = entry.id.split("|");
                const rest = parts.filter((p, i) => i === 0 || p !== app.id);
                const list = Array.from(Settings.pinned);
                const at = list.indexOf(entry.id);
                if (at < 0)
                    return;
                const kept = rest.length > 2 ? [rest.join("|")] : rest.slice(1);
                list.splice(at, 1, ...kept, app.id);
                Settings.pinned = list;
                folder = rest.length > 2 ? rest.join("|") : null;
            }

            function rename(entry, name) {
                const parts = entry.id.split("|");
                parts[0] = "folder:" + (name.trim().replace(/\|/g, "") || "Folder");
                const id = parts.join("|");
                Settings.pinned = Settings.pinned.map(p => p === entry.id ? id : p);
                folder = id;
            }
            readonly property var results: start ? displayed.concat(directory) : Search.find(input.text, Settings.launcherResults)
            readonly property string answer: Search.answer(input.text)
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

            property int dragged: -1
            property int over: -1

            function move(entry, to) {
                const list = Array.from(Settings.pinned).filter(id => id !== entry.id);
                const anchor = pinned.filter(item => item.id !== entry.id)[to];
                list.splice(anchor ? list.indexOf(anchor.id) : list.length, 0, entry.id);
                Settings.pinned = list;
            }

            function context(entry, item, x, y) {
                if (entry.folder)
                    return;
                if (!fluent) {
                    pin(entry);
                    return;
                }
                target = entry;
                spot = item.mapToItem(panel, x, y);
                menu = "app";
            }

            function choose(what) {
                const entry = target;
                menu = "";
                if (what === "Open") {
                    Panels.close();
                    launch(entry);
                } else if (what.endsWith("Start")) {
                    pin(entry);
                } else if (what.endsWith("taskbar")) {
                    Settings.taskbar = Settings.taskbar.includes(entry.id) ? Settings.taskbar.filter(i => i !== entry.id) : Settings.taskbar.concat([entry.id]);
                } else if (what === "App settings") {
                    Panels.settings("apps/Installed apps");
                } else if (what === "Move to front") {
                    move(entry, 0);
                } else if (what === "Open file location") {
                    Panels.close();
                    Quickshell.execDetached(["igris", "locate", entry.id]);
                } else if (what === "Uninstall") {
                    Panels.close();
                    Quickshell.execDetached(["igris", "remove", entry.id]);
                } else {
                    Panels.close();
                    if (what === "Lock")
                        Panels.locked = true;
                    else if (what === "Sleep")
                        Quickshell.execDetached(["systemctl", "suspend"]);
                    else if (what === "Shut down")
                        Panels.confirmSession(4);
                    else if (what === "Restart")
                        Panels.confirmSession(3);
                    else if (what === "Sign out")
                        Panels.confirmSession(2);
                    else
                        Panels.settings("accounts");
                }
            }

            function launch(entry) {
                if (entry?.folder) {
                    folder = entry.id;
                    return;
                }
                Search.launch(entry);
            }

            function moveSelection(direction, vertical) {
                if (searching) {
                    finder.move(direction);
                    return;
                }
                const step = start && vertical ? (index < displayed.length ? columns : stride) : 1;
                const next = start && !navigating ? 0 : index + direction * step;
                navigating = true;
                index = Math.max(0, Math.min(results.length - 1, next));
                if (!start)
                    return;
                if (index >= displayed.length) {
                    browser.positionViewAtIndex(index - displayed.length, GridView.Contain);
                } else {
                    const top = browser.headerItem.y + 44 + Math.floor(index / columns) * tileHeight;
                    browser.contentY = Math.max(browser.headerItem.y, Math.min(top - 44, Math.max(browser.contentY, top + tileHeight - browser.height)));
                }
            }

            function resetStart() {
                index = 0;
                navigating = false;
                category = null;
                menu = "";
                folder = null;
                browser.rewind();
            }

            function accept() {
                if (start) {
                    launch(results[index]);
                    return;
                }
                if (searching) {
                    finder.activate();
                    return;
                }
                Search.accept(input.text, results[index]);
            }

            anchors.horizontalCenter: Settings.taskbarLeft ? undefined : parent.horizontalCenter
            anchors.left: Settings.taskbarLeft ? parent.left : undefined
            anchors.bottom: Theme.bottom ? parent.bottom : undefined
            y: 0
            readonly property int inset: start ? 32 : 20

            width: Math.min(parent.width, searching || seekHome ? 780 : 672)
            height: Math.min(parent.height, start ? 748 : column.implicitHeight + Theme.size.pad + inset)
            radius: Theme.size.overlay
            border.width: fluent ? 1 : 0
            border.color: fluent ? Theme.stroke : Theme.alpha(Theme.c.outlineVariant, 0.8)
            Component.onCompleted: {
                Recent.refresh();
                input.forceActiveFocus();
            }

            Item {
                visible: panel.start
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                anchors.margins: 1
                height: 64
                clip: true

                Rectangle {
                    y: -radius
                    width: parent.width
                    height: parent.height + radius
                    radius: Theme.size.overlay
                    color: Theme.mode === "dark" ? Qt.rgba(0, 0, 0, 0.18) : Qt.rgba(0, 0, 0, 0.035)
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: Theme.alpha(Theme.c.onSurface, 0.08)
                }
            }

            Column {
                id: column

                anchors.fill: parent
                anchors.margins: Theme.size.pad
                anchors.leftMargin: panel.inset
                anchors.rightMargin: panel.inset
                anchors.topMargin: panel.inset
                spacing: Theme.size.gap

                Rectangle {
                    width: parent.width
                    height: 34
                    radius: panel.fluent ? height / 2 : Theme.size.round
                    color: panel.fluent ? Theme.alpha(Theme.c.surfaceContainerLowest, 0.7) : Theme.c.surfaceContainerHigh
                    border.width: panel.fluent ? 1 : 0
                    border.color: input.activeFocus && !panel.start ? Theme.alpha(Theme.c.primary, 0.7) : Theme.stroke

                    Icon {
                        id: glass

                        anchors.left: parent.left
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        name: panel.mode === "run" ? "terminal" : panel.mode === "web" ? "travel_explore" : panel.mode === "actions" ? "bolt" : panel.mode === "emoji" ? "mood" : panel.answer ? "calculate" : "search"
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
                        font.pixelSize: panel.fluent ? Theme.font.body + 1 : Theme.font.title
                        clip: true
                        onTextChanged: {
                            panel.index = 0;
                            if (text === "")
                                panel.resetStart();
                        }
                        Component.onCompleted: {
                            text = Panels.query;
                            Panels.query = "";
                            panel.seeker = Panels.seeking;
                            Panels.seeking = false;
                        }

                        Connections {
                            target: Panels

                            function onShowStart() {
                                panel.seeker = false;
                                input.text = "";
                                panel.resetStart();
                                input.forceActiveFocus();
                            }

                            function onSeekingChanged() {
                                if (!Panels.seeking)
                                    return;
                                panel.seeker = true;
                                input.text = "";
                                Panels.seeking = false;
                            }

                            function onQueryChanged() {
                                if (Panels.query === "")
                                    return;
                                input.text = Panels.query;
                                Panels.query = "";
                            }
                        }
                        Keys.onDownPressed: panel.moveSelection(1, true)
                        Keys.onUpPressed: panel.moveSelection(-1, true)
                        Keys.onLeftPressed: event => {
                            event.accepted = panel.start;
                            if (event.accepted)
                                panel.moveSelection(-1, false);
                        }
                        Keys.onRightPressed: event => {
                            event.accepted = panel.start;
                            if (event.accepted)
                                panel.moveSelection(1, false);
                        }
                        Keys.onTabPressed: panel.searching ? finder.next() : panel.moveSelection(1, false)
                        Keys.onEscapePressed: {
                            if (panel.menu)
                                panel.menu = "";
                            else if (panel.folder)
                                panel.folder = null;
                            else if (panel.category)
                                panel.resetStart();
                            else if (text)
                                text = "";
                            else
                                Panels.close();
                        }
                        Keys.onReturnPressed: panel.accept()
                        Keys.onEnterPressed: panel.accept()

                        Label {
                            visible: !input.text
                            text: panel.fluent ? "Search for apps, settings and documents" : "Search apps, math, > run, ? web, : actions, . emoji"
                            color: Theme.c.onSurfaceVariant
                            font.pixelSize: input.font.pixelSize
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

                Column {
                    visible: panel.seekHome
                    width: parent.width
                    spacing: 4

                    Label {
                        visible: Settings.recentSearches.length > 0
                        leftPadding: 4
                        bottomPadding: 4
                        text: "Recent"
                        font.weight: Font.DemiBold
                    }

                    Repeater {
                        model: panel.seekHome ? Settings.recentSearches.slice(0, 5) : []

                        Entry {
                            required property string modelData

                            width: parent.width
                            implicitHeight: 36
                            icon: "history"
                            title: modelData
                            onClicked: input.text = modelData
                        }
                    }

                    Label {
                        leftPadding: 4
                        topPadding: 10
                        bottomPadding: 4
                        text: "Top apps"
                        font.weight: Font.DemiBold
                    }

                    Row {
                        width: parent.width

                        Repeater {
                            model: panel.seekHome ? panel.favorites : []

                            Rectangle {
                                id: topTile

                                required property var modelData

                                width: parent.width / 6
                                height: 88
                                radius: Theme.size.radius
                                color: topArea.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"

                                IconImage {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: 14
                                    implicitSize: 36
                                    asynchronous: true
                                    source: Quickshell.iconPath(topTile.modelData.icon ?? "", "application-x-executable")
                                }

                                Label {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.margins: 6
                                    anchors.bottomMargin: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    text: topTile.modelData.name
                                    elide: Text.ElideRight
                                    font.pixelSize: Theme.font.small
                                }

                                MouseArea {
                                    id: topArea

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: panel.launch(topTile.modelData)
                                }
                            }
                        }
                    }

                    Label {
                        leftPadding: 4
                        topPadding: 10
                        bottomPadding: 4
                        text: "Quick searches"
                        font.weight: Font.DemiBold
                    }

                    Flow {
                        width: parent.width
                        spacing: 8

                        Repeater {
                            model: [["partly_cloudy_day", "Today's weather", () => Panels.toggle("weather")], ["settings", "Settings", () => Panels.settings("home")], ["folder", "Downloads", () => Places.open("downloads")], ["monitoring", "Task Manager", () => Panels.toggle("taskmgr")]]

                            Button {
                                required property var modelData

                                icon: modelData[0]
                                text: modelData[1]
                                onClicked: modelData[2]()
                            }
                        }
                    }
                }

                GridView {
                    id: browser

                    visible: panel.start
                    width: parent.width
                    height: Math.max(0, panel.height - panel.inset - 34 - 64 - 2 * column.spacing)
                    cellWidth: width / panel.stride
                    cellHeight: panel.listing ? 46 : panel.tileHeight
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: visible ? panel.directory : []
                    currentIndex: -1
                    function rewind() {
                        Qt.callLater(() => {
                            if (visible && headerItem) {
                                forceLayout();
                                contentY = headerItem.y;
                            }
                        });
                    }

                    Component.onCompleted: rewind()
                    onVisibleChanged: if (visible)
                        rewind()

                    header: Column {
                        width: browser.width
                        spacing: 6
                        onHeightChanged: if (panel.start && !panel.category && !browser.moving)
                            browser.rewind()

                        Item {
                            visible: panel.displayed.length > 0
                            width: parent.width
                            height: 40

                            Label {
                                x: 8
                                anchors.verticalCenter: parent.verticalCenter
                                text: "Pinned"
                                font.pixelSize: Theme.font.body + 1
                                font.weight: Font.DemiBold
                            }

                            Button {
                                visible: panel.pinned.length > panel.limit
                                anchors.right: parent.right
                                anchors.rightMargin: 6
                                anchors.verticalCenter: parent.verticalCenter
                                text: Settings.startExpanded ? "Show less" : "Show all"
                                icon: Settings.startExpanded ? "keyboard_arrow_up" : "keyboard_arrow_down"
                                iconSize: 14
                                trailing: true
                                implicitHeight: 28
                                onClicked: {
                                    Settings.startExpanded = !Settings.startExpanded;
                                    panel.resetStart();
                                }
                            }
                        }

                        Grid {
                            id: pins

                            visible: panel.start && panel.displayed.length > 0
                            columns: panel.columns
                            width: parent.width

                            Repeater {
                                model: panel.start ? panel.displayed : []

                                Rectangle {
                                    id: tile

                                    required property var modelData
                                    required property int index

                                    width: pins.width / pins.columns
                                    height: panel.tileHeight
                                    radius: panel.fluent ? Theme.size.control : Theme.size.radius
                                    color: tileArea.containsMouse || (panel.navigating && index === panel.index) ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"
                                    opacity: panel.dragged === index ? 0.4 : 1
                                    border.width: panel.dragged >= 0 && panel.over === index && panel.dragged !== index ? 2 : 0
                                    border.color: Theme.c.primary

                                    IconImage {
                                        visible: !tile.modelData.folder
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        y: 8
                                        implicitSize: 32
                                        asynchronous: true
                                        source: tile.modelData.folder ? "" : tile.modelData.id === "pcmanfm-qt" ? Qt.resolvedUrl("../../assets/windows/folder.svg") : Quickshell.iconPath(tile.modelData.icon ?? "", "application-x-executable")
                                    }

                                    Rectangle {
                                        visible: tile.modelData.folder === true
                                        anchors.horizontalCenter: parent.horizontalCenter
                                        y: 4
                                        width: 38
                                        height: 38
                                        radius: Theme.size.control
                                        color: Theme.alpha(Theme.c.onSurface, 0.08)
                                        border.width: 1
                                        border.color: Theme.stroke

                                        Grid {
                                            anchors.centerIn: parent
                                            columns: 2
                                            spacing: 4

                                            Repeater {
                                                model: tile.modelData.folder ? tile.modelData.apps.slice(0, 4) : []

                                                IconImage {
                                                    required property var modelData

                                                    implicitSize: 16
                                                    asynchronous: true
                                                    source: Quickshell.iconPath(modelData.icon ?? "", "application-x-executable")
                                                }
                                            }
                                        }
                                    }

                                    Icon {
                                        visible: !panel.fluent && Settings.pinned.includes(tile.modelData.id)
                                        anchors.right: parent.right
                                        anchors.top: parent.top
                                        anchors.margins: 6
                                        name: "push_pin"
                                        size: 14
                                        fill: 1
                                        color: Theme.c.primary
                                    }

                                    Label {
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        y: 44
                                        anchors.margins: 5
                                        horizontalAlignment: Text.AlignHCenter
                                        text: tile.modelData.name
                                        wrapMode: Text.Wrap
                                        maximumLineCount: 2
                                        elide: Text.ElideRight
                                        font.pixelSize: Theme.font.small + 1
                                        color: tile.index === panel.index && !panel.fluent ? Theme.c.onSecondaryContainer : Theme.c.onSurface
                                    }

                                    MouseArea {
                                        id: tileArea

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        cursorShape: Qt.PointingHandCursor
                                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                                        property point origin

                                        preventStealing: panel.dragged >= 0
                                        onEntered: panel.navigating = false
                                        onPressed: mouse => origin = Qt.point(mouse.x, mouse.y)
                                        onPositionChanged: mouse => {
                                            if (!pressed || !(mouse.buttons & Qt.LeftButton) || !panel.fluent)
                                                return;
                                            if (panel.dragged < 0 && Math.abs(mouse.x - origin.x) + Math.abs(mouse.y - origin.y) > 12)
                                                panel.dragged = tile.index;
                                            if (panel.dragged >= 0) {
                                                const at = mapToItem(pins, mouse.x, mouse.y);
                                                panel.over = Math.max(0, Math.min(panel.displayed.length - 1, Math.floor(at.y / tile.height) * pins.columns + Math.floor(at.x / tile.width)));
                                            }
                                        }
                                        onReleased: mouse => {
                                            const at = mapToItem(pins, mouse.x, mouse.y);
                                            const cx = at.x - Math.floor(at.x / tile.width) * tile.width;
                                            const cy = at.y - Math.floor(at.y / tile.height) * tile.height;
                                            const centered = cx > tile.width * 0.25 && cx < tile.width * 0.75 && cy > tile.height * 0.2 && cy < tile.height * 0.8;
                                            if (panel.dragged >= 0 && panel.over >= 0 && panel.over !== panel.dragged && centered && panel.displayed[panel.over])
                                                panel.merge(tile.modelData, panel.displayed[panel.over]);
                                            else if (panel.dragged >= 0 && panel.over >= 0 && panel.over !== panel.dragged)
                                                panel.move(tile.modelData, Math.min(panel.over, Settings.pinned.filter(id => id !== tile.modelData.id).length));
                                            panel.over = -1;
                                            Qt.callLater(() => panel.dragged = -1);
                                        }
                                        onCanceled: {
                                            panel.dragged = -1;
                                            panel.over = -1;
                                        }
                                        onClicked: mouse => {
                                            if (panel.dragged >= 0) {
                                                panel.dragged = -1;
                                                return;
                                            }
                                            mouse.button === Qt.RightButton ? panel.context(tile.modelData, tile, mouse.x, mouse.y) : panel.launch(tile.modelData);
                                        }
                                    }
                                }
                            }
                        }

                        Item {
                            visible: panel.start && panel.recommended.length > 0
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
                            visible: panel.start
                            width: parent.width
                            columns: 2

                            Repeater {
                                model: panel.start ? panel.recommended : []

                                Rectangle {
                                    id: pick

                                    required property var modelData

                                    width: parent.width / 2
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
                                            text: pick.modelData.fresh ? "Recently added" : (pick.modelData.app ? "Opened " : "") + Recent.ago(pick.modelData.at)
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

                        Item {
                            width: parent.width
                            height: 44

                            Row {
                                anchors.verticalCenter: parent.verticalCenter
                                x: 8
                                spacing: 6

                                Button {
                                    visible: panel.category !== null
                                    icon: "arrow_back"
                                    onClicked: panel.category = null
                                }

                                Label {
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: panel.category?.name ?? "All"
                                    font.pixelSize: Theme.font.body + 1
                                    font.weight: Font.DemiBold
                                }
                            }

                            Choice {
                                anchors.right: parent.right
                                anchors.rightMargin: 6
                                anchors.verticalCenter: parent.verticalCenter
                                width: 128
                                options: ["Category", "Grid", "List"]
                                current: ["category", "grid", "list"].indexOf(Settings.startView)
                                onPicked: index => {
                                    panel.category = null;
                                    panel.index = 0;
                                    panel.navigating = false;
                                    Settings.startView = ["category", "grid", "list"][index];
                                }
                            }
                        }

                        Folders {
                            visible: panel.start && !panel.category && Settings.startView === "category"
                            width: parent.width
                            apps: visible ? panel.everything : []
                            onLaunched: entry => panel.launch(entry)
                            onRequested: (entry, item, x, y) => panel.context(entry, item, x, y)
                            onSelected: group => {
                                panel.category = group;
                                Qt.callLater(() => browser.positionViewAtIndex(0, GridView.Contain));
                            }
                        }
                    }

                    delegate: Rectangle {
                        id: app

                        required property var modelData
                        required property int index

                        width: browser.cellWidth
                        height: browser.cellHeight
                        radius: Theme.size.control
                        color: hit.containsMouse || (panel.navigating && panel.index === panel.displayed.length + index) ? Theme.alpha(Theme.c.onSurface, 0.07) : "transparent"

                        IconImage {
                            x: panel.listing ? 12 : (parent.width - width) / 2
                            y: panel.listing ? 9 : 12
                            implicitSize: panel.listing ? 28 : 32
                            asynchronous: true
                            source: Quickshell.iconPath(app.modelData.icon ?? "", "application-x-executable")
                        }

                        Label {
                            x: panel.listing ? 54 : 4
                            y: panel.listing ? (parent.height - height) / 2 : 50
                            width: parent.width - x - 4
                            text: app.modelData.name
                            horizontalAlignment: panel.listing ? Text.AlignLeft : Text.AlignHCenter
                            font.pixelSize: panel.listing ? Theme.font.body : Theme.font.small + 1
                            elide: Text.ElideRight
                        }

                        MouseArea {
                            id: hit

                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onEntered: panel.navigating = false
                            onClicked: mouse => mouse.button === Qt.RightButton ? panel.context(app.modelData, app, mouse.x, mouse.y) : panel.launch(app.modelData)
                        }
                    }
                }

                SearchView {
                    id: finder

                    visible: panel.searching
                    width: column.width
                    height: visible ? Math.min(implicitHeight, panel.parent.height - 80) : 0
                    text: panel.searching ? input.text : ""
                }

                Repeater {
                    model: panel.answer || panel.start || panel.searching || panel.seekHome ? [] : panel.results

                    AppItem {
                        id: found

                        required property var modelData
                        required property int index

                        width: column.width
                        entry: modelData
                        selected: index === panel.index
                        onHovered: panel.index = index
                        onActivated: panel.launch(modelData)
                        onPinned: if (!modelData.glyph && !modelData.emoji)
                            panel.context(modelData, found, found.width / 2, found.height / 2)
                    }
                }

                Item {
                    visible: panel.start
                    width: parent.width
                    height: 64

                    MouseArea {
                        anchors.fill: parent
                        acceptedButtons: Qt.RightButton
                        onClicked: Panels.settings("personalization/Start")
                    }

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Avatar {
                            size: 30
                        }

                        Label {
                            anchors.verticalCenter: parent.verticalCenter
                            text: Quickshell.env("USER") ?? ""
                            font.weight: Font.Medium
                        }
                    }

                    MouseArea {
                        visible: panel.fluent
                        x: 0
                        width: 160
                        height: parent.height
                        cursorShape: Qt.PointingHandCursor
                        onClicked: panel.menu = panel.menu === "account" ? "" : "account"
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

                        Repeater {
                            model: panel.fluent ? Settings.startFolders : []

                            Button {
                                required property string modelData
                                readonly property var place: Places.find(modelData)

                                visible: place !== null
                                icon: place?.icon ?? ""
                                onClicked: {
                                    Panels.close();
                                    Places.open(modelData);
                                }
                            }
                        }

                        Button {
                            id: powerButton

                            icon: "power_settings_new"
                            onClicked: panel.fluent ? panel.menu = panel.menu === "power" ? "" : "power" : Panels.toggle("session")
                        }
                    }
                }
            }

            MouseArea {
                anchors.fill: parent
                visible: panel.menu !== ""
                z: 9
                onClicked: panel.menu = ""
            }

            MouseArea {
                anchors.fill: parent
                visible: panel.opened !== null
                z: 7
                onClicked: panel.folder = null
            }

            Rectangle {
                visible: panel.opened !== null
                z: 8
                anchors.centerIn: parent
                width: 360
                height: folderColumn.implicitHeight + 32
                radius: Theme.size.radius
                color: Theme.c.surfaceContainerHigh
                border.width: 1
                border.color: Theme.stroke

                Shade {
                    radius: parent.radius
                    depth: 12
                }

                Column {
                    id: folderColumn

                    x: 16
                    y: 16
                    width: parent.width - 32
                    spacing: 12

                    TextInput {
                        id: folderName

                        width: parent.width
                        horizontalAlignment: TextInput.AlignHCenter
                        text: panel.opened?.name ?? ""
                        color: Theme.c.onSurface
                        selectByMouse: true
                        font.family: Theme.font.sans
                        font.pixelSize: Theme.font.title
                        font.weight: Font.DemiBold
                        onEditingFinished: if (panel.opened && text !== panel.opened.name)
                            panel.rename(panel.opened, text)
                    }

                    Grid {
                        columns: 4
                        width: parent.width

                        Repeater {
                            model: panel.opened?.apps ?? []

                            Rectangle {
                                id: inner

                                required property var modelData

                                width: folderColumn.width / 4
                                height: 84
                                radius: Theme.size.control
                                color: innerArea.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.06) : "transparent"

                                IconImage {
                                    anchors.horizontalCenter: parent.horizontalCenter
                                    y: 12
                                    implicitSize: 32
                                    asynchronous: true
                                    source: Quickshell.iconPath(inner.modelData.icon ?? "", "application-x-executable")
                                }

                                Label {
                                    anchors.left: parent.left
                                    anchors.right: parent.right
                                    anchors.bottom: parent.bottom
                                    anchors.margins: 4
                                    anchors.bottomMargin: 10
                                    horizontalAlignment: Text.AlignHCenter
                                    text: inner.modelData.name
                                    elide: Text.ElideRight
                                    font.pixelSize: Theme.font.small
                                }

                                MouseArea {
                                    id: innerArea

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                                    onClicked: mouse => {
                                        if (mouse.button === Qt.RightButton) {
                                            panel.unfold(panel.opened, inner.modelData);
                                        } else {
                                            panel.folder = null;
                                            Search.launch(inner.modelData);
                                        }
                                    }
                                }
                            }
                        }
                    }

                    Label {
                        anchors.horizontalCenter: parent.horizontalCenter
                        text: "Right-click an app to move it out"
                        font.pixelSize: Theme.font.small
                        color: Theme.c.onSurfaceVariant
                    }
                }
            }

            Rectangle {
                visible: panel.menu !== ""
                z: 10
                x: panel.menu === "app" ? Math.min(panel.spot.x, parent.width - width - 8) : panel.menu === "power" ? parent.width - width - Theme.size.pad : Theme.size.pad
                y: panel.menu === "app" ? Math.min(panel.spot.y, parent.height - height - 8) : parent.height - height - 56
                width: panel.menu === "app" ? 220 : 200
                height: menuColumn.implicitHeight + 8
                radius: Theme.size.radius
                color: Theme.c.surfaceContainerHigh
                border.width: 1
                border.color: Theme.stroke

                Shade {
                    radius: parent.radius
                    depth: 10
                }

                Column {
                    id: menuColumn

                    x: 4
                    y: 4
                    width: parent.width - 8

                    Repeater {
                        model: panel.choices

                        Rectangle {
                            required property var modelData

                            width: parent.width
                            height: 36
                            radius: Theme.size.control
                            color: pick.containsMouse ? Theme.alpha(Theme.c.onSurface, 0.08) : "transparent"

                            Icon {
                                x: 10
                                anchors.verticalCenter: parent.verticalCenter
                                name: parent.modelData[0]
                                size: 18
                            }

                            Label {
                                x: 40
                                anchors.verticalCenter: parent.verticalCenter
                                text: parent.modelData[1]
                            }

                            MouseArea {
                                id: pick

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: panel.choose(parent.modelData[1])
                            }
                        }
                    }
                }
            }
        }
    }
}
