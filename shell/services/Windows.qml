pragma Singleton

import QtQuick
import Quickshell
import Quickshell.I3
import Quickshell.Io
import Quickshell.Wayland
import qs.theme
import "../lib/winlayout.js" as Layout

Singleton {
    id: root

    property var list: []
    property var urgent: []
    property var recent: []
    property int users: 0
    property int pick: 0
    property int pendingSteps: 0
    property bool loadingSwitch: false
    property bool commitAfterLoad: false
    property var launcher: ({})
    readonly property var ordered: {
        const rank = id => {
            const at = recent.indexOf(id);
            return at < 0 ? 1e6 + id : at;
        };
        const here = I3.focusedWorkspace?.name ?? "";
        return list.filter(w => Settings.switcherAll || w.workspace === here).sort((a, b) => rank(a.id) - rank(b.id));
    }

    readonly property var running: ToplevelManager.toplevels.values
    readonly property var items: {
        const apps = DesktopEntries.applications.values;
        const list = Settings.taskbar.map(id => apps.find(a => a.id === id)).filter(e => e).map(entry => ({
                    entry,
                    appId: "",
                    pinned: true
                }));
        for (const t of running) {
            const entry = DesktopEntries.heuristicLookup(t.appId);
            if (!list.some(i => (i.entry && entry && i.entry.id === entry.id) || (!i.entry && i.appId === t.appId)))
                list.push({
                    entry,
                    appId: t.appId,
                    pinned: false
                });
        }
        return list;
    }

    function calling(item) {
        return urgent.length > 0 && group(item).some(t => urgent.includes(t.appId));
    }

    I3IpcListener {
        subscriptions: ["window"]
        onIpcEvent: event => {
            let data;
            try {
                data = JSON.parse(event.data);
            } catch (e) {
                return;
            }
            const app = data.container?.app_id || data.container?.window_properties?.class || "";
            if (!app)
                return;
            const rest = root.urgent.filter(a => a !== app);
            if (data.change === "urgent" && data.container.urgent && !data.container.focused)
                root.urgent = rest.concat([app]);
            else if (data.change === "focus" || data.change === "close" || data.change === "urgent")
                if (rest.length !== root.urgent.length)
                    root.urgent = rest;
        }
    }

    function group(item) {
        return running.filter(t => {
            const entry = DesktopEntries.heuristicLookup(t.appId);
            return item.entry && entry ? entry.id === item.entry.id : t.appId === item.appId;
        });
    }

    function open(item) {
        const list = group(item);
        if (list.length === 0) {
            if (item.entry) {
                Launches.record(item.entry.id);
                item.entry.execute();
            }
            return;
        }
        const active = list.findIndex(t => t.activated);
        if (active >= 0 && list.length === 1) {
            I3.dispatch("move scratchpad");
            return;
        }
        raise(list[(active + 1) % list.length]);
    }

    function raise(toplevel) {
        raiser.target = toplevel;
        raiser.command = ["igris", "raise", toplevel.appId, toplevel.title];
        raiser.running = true;
    }

    function refresh() {
        tree.running = true;
    }

    function snapped(toplevel) {
        const window = list.find(w => w.id === find(toplevel));
        if (!window || window.floating || window.minimized)
            return [];
        const members = list.filter(w => w.workspace === window.workspace && !w.floating && !w.minimized);
        return members.length > 1 ? members : [];
    }

    function find(toplevel) {
        return list.find(w => w.app === toplevel.appId && w.title === toplevel.title)?.id ?? -1;
    }

    function on(workspace) {
        return list.filter(w => w.workspace === workspace);
    }

    function focus(id) {
        const window = list.find(w => w.id === id);
        I3.dispatch(window && window.minimized ? `[con_id=${id}] scratchpad show, floating disable, focus` : `[con_id=${id}] focus`);
    }

    function close(id) {
        I3.dispatch(`[con_id=${id}] kill`);
        refresh();
    }

    function send(id, workspace) {
        I3.dispatch(`[con_id=${id}] move container to workspace ${workspace}`);
        refresh();
    }

    function entry(window) {
        return DesktopEntries.heuristicLookup(window.app);
    }

    function cycle(step) {
        if (Panels.locked)
            return;
        if (Panels.open !== "switcher") {
            pendingSteps = step;
            loadingSwitch = true;
            commitAfterLoad = false;
            pick = Layout.switchIndex(ordered, step);
            Panels.toggle("switcher");
            refresh();
        } else if (loadingSwitch) {
            pendingSteps += step;
        } else {
            const n = Math.max(1, ordered.length);
            pick = (pick + step + n) % n;
        }
    }

    function finishSwitch() {
        if (!loadingSwitch || Panels.open !== "switcher")
            return;
        loadingSwitch = false;
        pick = Layout.switchIndex(ordered, pendingSteps);
        if (commitAfterLoad || !ordered.length)
            commit();
    }

    function commit() {
        if (Panels.open !== "switcher" || Panels.locked)
            return;
        if (loadingSwitch) {
            commitAfterLoad = true;
            return;
        }
        const window = ordered[pick];
        Panels.close();
        if (window)
            focus(window.id);
    }

    onUsersChanged: if (users > 0)
        refresh()

    Process {
        id: tree

        command: ["igris", "windows"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.list = JSON.parse(text);
                } catch (e) {
                    root.list = [];
                }
                root.finishSwitch();
            }
        }
    }

    Process {
        id: raiser

        property var target: null

        onExited: code => {
            if (code !== 0 && target)
                target.activate();
        }
    }

    Timer {
        id: settle

        interval: 120
        onTriggered: root.refresh()
    }

    I3IpcListener {
        subscriptions: ["window"]
        onIpcEvent: event => {
            const data = JSON.parse(event.data);
            const id = data.container?.id;
            if (data.change === "focus" && id !== undefined)
                root.recent = [id].concat(root.recent.filter(r => r !== id)).slice(0, 64);
            if (data.change === "close")
                root.recent = root.recent.filter(r => r !== id);
            if (root.users > 0 || Panels.open === "switcher")
                settle.restart();
        }
    }

    IpcHandler {
        target: "taskbar"

        function open(n: int): void {
            const item = root.items[n - 1];
            if (item)
                root.open(item);
        }
    }

    IpcHandler {
        target: "switcher"

        function next(): void {
            root.cycle(1);
        }

        function prev(): void {
            root.cycle(-1);
        }
    }

    Process {
        running: Theme.fluent
        command: ["igris", "progress"]
        stdout: SplitParser {
            onRead: line => {
                try {
                    const u = JSON.parse(line);
                    const next = Object.assign({}, root.launcher);
                    next[u.app] = Object.assign({}, next[u.app] ?? {}, u);
                    root.launcher = next;
                } catch (e) {}
            }
        }
    }
}
