import QtQuick
import Quickshell
import qs.services

FocusScope {
    id: start
    focus: true
    property int depth: 0
    readonly property var menus: [main, branch, leaf]
    readonly property var programs: {
        const groups = [
            ["Utility", "Accessories"], ["System", "System Tools"], ["Development", "Development"],
            ["Game", "Games"], ["Graphics", "Graphics"], ["Network", "Internet"],
            ["AudioVideo", "Multimedia"], ["Office", "Office"], ["Education", "Education"]
        ];
        const folders = groups.map(g => ({ name: g[1], icon: "folder", children: [] }));
        folders[0].children.push(
            { name: "Command Prompt", icon: "terminal", run: () => Quickshell.execDetached(["foot"]) },
            { name: "Windows Explorer", icon: "folder", run: () => Places.open("explorer") }
        );
        folders[1].children.push({ name: "Task Manager", icon: "computer", run: () => Panels.open = "taskmgr" });
        const other = [];
        for (const app of Search.apps.slice().sort((a, b) => a.name.localeCompare(b.name))) {
            const category = groups.findIndex(g => app.categories?.includes(g[0]));
            const entry = { name: app.name, app, run: () => Search.launch(app) };
            if (category < 0)
                other.push(entry);
            else
                folders[category].children.push(entry);
        }
        const recent = (Settings.legacyPrograms ? Launches.recent : []).map(r => Search.apps.find(a => a.id === r.id)).filter(Boolean).slice(0, 4);
        return folders.filter(f => f.children.length).concat(other, recent.map((app, i) => ({ name: app.name, app, divider: !i, run: () => Search.launch(app) })));
    }
    readonly property var documents: [
        { name: "My Documents", icon: "documents", run: () => Quickshell.execDetached(["igris", "reveal", Places.home + "/Documents"]) },
        { name: "My Pictures", icon: "folder", run: () => Quickshell.execDetached(["igris", "reveal", Places.home + "/Pictures"]) }
    ].concat((Settings.legacyDocuments ? Recent.files : []).slice(0, 12).map((f, i) => ({ name: f.name, icon: "document", divider: !i, run: () => Quickshell.execDetached(["xdg-open", f.path]) })))

    function back() {
        delayed.stop();
        if (!depth)
            Panels.close();
        else
            --depth;
    }

    function choose(level, index, hover) {
        delayed.stop();
        const menu = menus[level];
        const entry = menu.entries[index];
        if (!entry)
            return;
        if (hover && menu.picked === index && depth > level)
            return;
        depth = level;
        menu.picked = index;
        if (entry.children) {
            if (hover)
                delayed.restart();
            else {
                ++depth;
                menus[depth].picked = 0;
            }
        } else if (!hover) {
            Panels.close();
            entry.run();
        }
    }

    function step(by) {
        delayed.stop();
        const menu = menus[depth];
        const length = menu.entries.length;
        menu.picked = menu.picked < 0 ? by > 0 ? 0 : length - 1 : (menu.picked + by + length) % length;
    }

    Component.onCompleted: Recent.refresh()
    Keys.onDownPressed: step(1)
    Keys.onUpPressed: step(-1)
    Keys.onEscapePressed: back()
    Keys.onLeftPressed: if (depth) back()
    Keys.onRightPressed: {
        if (menus[depth].picked < 0)
            step(1);
        if (menus[depth].current?.children)
            choose(depth, menus[depth].picked, false);
    }
    Keys.onReturnPressed: choose(depth, menus[depth].picked, false)
    Keys.onEnterPressed: choose(depth, menus[depth].picked, false)
    Keys.onPressed: event => {
        const menu = menus[depth];
        const key = event.text.toLowerCase();
        if (key.length !== 1)
            return;
        const match = menu.entries.findIndex(e => (e.key || e.name[0]).toLowerCase() === key);
        if (match >= 0) {
            choose(depth, match, false);
            event.accepted = true;
        }
    }

    Timer {
        id: delayed
        interval: 210
        onTriggered: {
            if (start.menus[start.depth].current?.children)
                start.menus[++start.depth].picked = -1;
        }
    }

    ClassicMenu {
        id: main
        anchors.bottom: parent.bottom
        branded: true
        rowHeight: Math.min(34, Math.floor((start.height - 11) / entries.length))
        entries: [
            { name: "Programs", icon: "programs", children: start.programs },
            { name: "Documents", icon: "documents", children: start.documents },
            { name: "Settings", icon: "settings", children: [
                { name: "Control Panel", icon: "control", run: () => Panels.open = "preferences" },
                { name: "Network and Dial-up Connections", icon: "network", run: () => Panels.settings("network") },
                { name: "Taskbar and Start Menu...", icon: "flag", run: () => Panels.open = "classicOptions" }
            ] },
            { name: "Search", key: "f", icon: "search", children: [
                { name: "For Files or Folders...", icon: "search", run: () => Panels.open = "classicFiles" },
                { name: "For Applications...", key: "a", icon: "programs", run: () => Panels.open = "classicSearch" },
                { name: "On the Internet...", icon: "globe", run: () => Panels.open = "classicWeb" }
            ] },
            { name: "Help", icon: "help", run: () => Panels.open = "keys" },
            { name: "Run...", icon: "run", run: () => Panels.open = "run" },
            { name: "Shut Down...", key: "u", divider: true, icon: "shutdown", run: () => Panels.open = "session" }
        ]
        onHighlighted: item => start.choose(0, item, true)
        onActivated: item => start.choose(0, item, false)
    }

    ClassicMenu {
        id: branch
        visible: start.depth >= 1
        entries: main.current?.children ?? []
        x: main.width - 3
        y: Math.max(0, Math.min(start.height - height, main.y + main.offset - 3))
        width: Math.min(250, Math.floor((start.width - main.width) / (entries.some(e => e.children) ? 2 : 1)))
        onHighlighted: item => start.choose(1, item, true)
        onActivated: item => start.choose(1, item, false)
    }

    ClassicMenu {
        id: leaf
        visible: start.depth === 2
        entries: branch.current?.children ?? []
        x: branch.x + branch.width - 3
        y: Math.max(0, Math.min(start.height - height, branch.y + branch.offset - 3))
        width: branch.width
        onHighlighted: item => start.choose(2, item, true)
        onActivated: item => start.choose(2, item, false)
    }
}
