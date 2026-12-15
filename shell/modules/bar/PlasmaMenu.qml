import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Wayland
import Quickshell.Widgets
import qs.theme
import qs.services
import qs.components
import "../../lib/favorites.js" as Favorites

PanelWindow {
    id: menu
    required property var bar
    property int chosen: -1
    property bool moving: false
    readonly property var group: bar.groups.find(g => g.key === bar.menuKey)
    readonly property var selected: group?.windows.find(w => w.id === chosen)
    readonly property bool nested: !!selected
    readonly property string heading: moving && nested ? "Move to Desktop" : selected?.title || group?.name || ({
        workspaces: "Virtual Desktops",
        applications: "Applications",
        panel: "Panel Settings"
    })[bar.menuType] || "Applications"
    readonly property int lineHeight: Math.max(31, Theme.font.body + 14)
    readonly property var entries: {
        if (selected)
            return windowItems(selected);
        if (bar.menuType === "workspaces")
            return bar.workspaces.map(space => ({
                name: "Desktop " + space.name,
                glyph: space === bar.current ? "check" : "desktop_windows",
                run: () => space.activate()
            })).concat([
                {name: "New Desktop", glyph: "add", divider: true, run: () => bar.desktop("new")},
                {name: "Desktop Overview", glyph: "view_module", run: () => Panels.toggle("taskview")}
            ]);
        if (bar.menuType === "applications")
            return bar.groups.map(item => ({
                name: item.name, app: item.key, more: () => {
                    bar.menuKey = item.key;
                    bar.menuType = "group";
                }
            }));
        if (bar.menuType === "group")
            return group ? groupItems(group) : [];
        return [
            {name: Theme.bottom ? "Move Panel to Top" : "Move Panel to Bottom", glyph: Theme.bottom ? "keyboard_arrow_up" : "keyboard_arrow_down", run: () => Settings.kdeBottom = !Settings.kdeBottom},
            {name: "Digital Clock Settings…", glyph: "schedule", run: () => Panels.settings("time")},
            {name: "Desktop Overview", glyph: "desktop_windows", divider: true, run: () => Panels.toggle("taskview")},
            {name: "Run Command…", glyph: "search", run: () => Panels.toggle("runner")},
            {name: "System Settings…", glyph: "settings", run: () => Panels.settings("home")},
            {name: "Lock Screen", glyph: "lock", divider: true, run: () => Panels.locked = true},
            {name: "Leave…", glyph: "power_settings_new", run: () => Panels.toggle("session")}
        ];
    }

    function groupItems(item) {
        const lines = item.windows.map(w => ({
            name: w.title || item.name,
            app: item.key,
            detail: w.minimized ? "Minimized" : "Desktop " + w.workspace,
            run: () => Windows.focus(w.id),
            more: () => chosen = w.id
        }));
        const entry = item.entry;
        if (entry) {
            lines.push({
                name: item.windows.length ? "New Window" : "Launch",
                glyph: "open_in_new",
                divider: !!lines.length,
                run: () => Search.launch(entry)
            });
            lines.push({
                name: item.pinned ? "Unpin from Task Manager" : "Pin to Task Manager",
                glyph: "push_pin",
                run: () => Settings.kdePins = Favorites.toggle(Settings.kdePins, item.key)
            });
            const pins = bar.groups.filter(g => g.pinned);
            const index = pins.indexOf(item);
            if (index > 0)
                lines.push({name: "Move Left", glyph: "arrow_back", run: () => swap(item.key, pins[index - 1].key)});
            if (index >= 0 && index < pins.length - 1)
                lines.push({name: "Move Right", glyph: "arrow_forward", run: () => swap(item.key, pins[index + 1].key)});
        }
        return lines;
    }

    function swap(a, b) {
        Settings.kdePins = Favorites.swap(Settings.kdePins, a, b);
    }

    function windowItems(window) {
        const id = window.id;
        const prefix = "[con_id=" + id + "] ";
        if (moving) {
            const spaces = I3.workspaces.values.filter(w => w.number > 0 && w.name !== window.workspace);
            return spaces.map(w => ({
                name: "Desktop " + w.name, glyph: "desktop_windows",
                run: () => Windows.send(id, "number " + w.number)
            })).concat([{name: "New Desktop", glyph: "add", divider: !!spaces.length, run: () => Windows.send(id, "number " + (1 + Math.max(0, ...I3.workspaces.values.map(w => w.number))))}]);
        }
        const lines = [{name: window.minimized ? "Restore" : "Activate", glyph: "open_in_new", run: () => Windows.focus(id)}];
        if (!window.minimized)
            lines.push(
                {name: "Minimize", glyph: "remove", run: () => Windows.minimize(id)},
                {name: "Resize", glyph: "open_in_full", run: () => Windows.control("resize", id)},
                {name: window.floating ? "Tile Window" : "Float Window", glyph: "filter_none", run: () => I3.dispatch(prefix + "floating toggle")},
                {name: "Full Screen", glyph: "fullscreen", run: () => I3.dispatch(prefix + "fullscreen toggle")},
                {name: "Move to Desktop", glyph: "desktop_windows", more: () => moving = true}
            );
        lines.push({name: "Close Window", glyph: "close", divider: true, run: () => Windows.close(id)});
        return lines;
    }

    function back() {
        if (moving)
            moving = false;
        else if (nested)
            chosen = -1;
        else
            Panels.close();
    }

    function invoke(index, more = false) {
        const item = entries[index];
        if (!item)
            return;
        if (item.more && (more || !item.run))
            item.more();
        else if (!more && item.run) {
            Panels.close();
            item.run();
        }
    }

    function closeEmpty() {
        if (bar.menuActive && !entries.length)
            Panels.close();
    }

    onEntriesChanged: if (!entries.length)
        Qt.callLater(closeEmpty)

    screen: bar.modelData
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "igris-plasmaPanelMenu"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    mask: Region { item: stage }

    Item {
        id: stage
        y: Theme.bottom ? 0 : Theme.size.bar
        width: parent.width
        height: parent.height - Theme.size.bar
        focus: true
        Keys.onEscapePressed: menu.back()
        Keys.onLeftPressed: menu.back()
        Keys.onRightPressed: menu.invoke(list.currentIndex, true)
        Keys.onDownPressed: list.incrementCurrentIndex()
        Keys.onUpPressed: list.decrementCurrentIndex()
        Keys.onReturnPressed: event => { if (!event.isAutoRepeat) menu.invoke(list.currentIndex); }
        Keys.onEnterPressed: event => { if (!event.isAutoRepeat) menu.invoke(list.currentIndex); }

        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: Panels.close()
        }

        Rectangle {
            id: surface
            x: Math.max(8, Math.min(stage.width - width - 8, menu.bar.menuX - width / 2))
            y: Theme.bottom ? stage.height - height - 8 : 8
            width: Math.min(stage.width - 16, menu.group ? 336 : 272)
            height: Math.min(stage.height - 16, list.contentHeight + header.height + 13)
            radius: 7
            color: Theme.c.surfaceContainer
            border.color: Theme.alpha(Theme.c.onSurface, 0.24)

            MouseArea { anchors.fill: parent }

            Item {
                id: header
                width: parent.width
                height: Math.max(37, Theme.font.body + 21)
                Icon {
                    visible: menu.nested
                    x: 11
                    anchors.verticalCenter: parent.verticalCenter
                    name: "arrow_back"
                }
                Label {
                    x: menu.nested ? 36 : 15
                    height: parent.height
                    width: parent.width - x - 12
                    text: menu.heading
                    textFormat: Text.PlainText
                    font.weight: Font.DemiBold
                }
                MouseArea {
                    enabled: menu.nested
                    anchors.fill: parent
                    onClicked: menu.back()
                }
                Rectangle {
                    anchors.bottom: parent.bottom
                    x: 7
                    width: parent.width - 14
                    height: 1
                    color: Theme.alpha(Theme.c.onSurface, 0.18)
                }
            }

            ListView {
                id: list
                x: 6
                y: header.height + 6
                width: parent.width - 12
                height: parent.height - y - 7
                model: menu.entries
                onModelChanged: currentIndex = 0
                keyNavigationWraps: true
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                delegate: Item {
                    id: row
                    required property var modelData
                    required property int index
                    width: list.width
                    height: menu.lineHeight + (modelData.detail ? Theme.font.small + 4 : 0) + (modelData.divider ? 9 : 0)

                    Rectangle {
                        visible: !!row.modelData.divider
                        x: 5
                        y: 4
                        height: 1
                        width: parent.width - 10
                        color: Theme.alpha(Theme.c.onSurface, 0.17)
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom
                        width: parent.width
                        height: parent.height - (row.modelData.divider ? 9 : 0)
                        radius: 4
                        color: row.ListView.isCurrentItem ? Theme.alpha(Theme.c.primary, 0.18) : "transparent"
                        border.color: row.ListView.isCurrentItem ? Theme.alpha(Theme.c.primary, 0.7) : "transparent"

                        Icon {
                            visible: !!row.modelData.glyph
                            x: 8
                            anchors.verticalCenter: parent.verticalCenter
                            name: row.modelData.glyph ?? ""
                        }
                        IconImage {
                            visible: !!row.modelData.app
                            x: 7
                            anchors.verticalCenter: parent.verticalCenter
                            implicitSize: 21
                            source: visible ? Quickshell.iconPath(menu.bar.groups.find(g => g.key === row.modelData.app)?.entry?.icon || row.modelData.app, "application-x-executable") : ""
                        }
                        Column {
                            x: 36
                            width: parent.width - x - (row.modelData.more ? 38 : 8)
                            anchors.verticalCenter: parent.verticalCenter
                            Label {
                                width: parent.width
                                text: row.modelData.name
                                textFormat: Text.PlainText
                            }
                            Label {
                                visible: !!row.modelData.detail
                                width: parent.width
                                text: row.modelData.detail ?? ""
                                textFormat: Text.PlainText
                                color: Theme.c.onSurfaceVariant
                                font.pixelSize: Theme.font.small
                            }
                        }
                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onEntered: list.currentIndex = row.index
                            onClicked: mouse => menu.invoke(row.index, mouse.button === Qt.RightButton)
                        }
                        Rectangle {
                            visible: !!row.modelData.more
                            anchors.right: parent.right
                            width: 33
                            height: parent.height
                            color: more.containsMouse ? Theme.alpha(Theme.c.primary, 0.2) : "transparent"
                            radius: 4
                            Icon { anchors.centerIn: parent; name: "chevron_right" }
                            MouseArea {
                                id: more
                                hoverEnabled: true
                                anchors.fill: parent
                                onEntered: list.currentIndex = row.index
                                onClicked: menu.invoke(row.index, true)
                            }
                        }
                    }
                }
            }
        }
    }
}
