.pragma library

function palette(mode, contrast, scheme) {
    if (contrast && contrast !== "" && scheme) {
        return {
            barTop: scheme.surfaceContainerHigh,
            barMid: scheme.surfaceContainer,
            barLow: scheme.surfaceContainerLow,
            barEdge: scheme.outline,
            trayTop: scheme.surfaceContainerHighest,
            trayMid: scheme.surfaceContainerHigh,
            trayEdge: scheme.outline,
            startTop: scheme.primary,
            startMid: scheme.primary,
            startLow: scheme.primary,
            startHover: scheme.primary,
            startPressed: scheme.primary,
            startText: scheme.onPrimary,
            taskTop: scheme.surfaceContainerHigh,
            taskLow: scheme.surfaceContainer,
            taskBorder: scheme.outline,
            taskActiveTop: scheme.primary,
            taskActiveLow: scheme.primary,
            taskActiveBorder: scheme.outline,
            taskActiveText: scheme.onPrimary,
            taskText: scheme.onSurface,
            taskUrgentTop: scheme.error,
            taskUrgentLow: scheme.error,
            headerTop: scheme.primary,
            headerMid: scheme.primary,
            headerLow: scheme.primary,
            headerText: scheme.onPrimary,
            orangeAccent: scheme.tertiary,
            leftBg: scheme.surface,
            leftText: scheme.onSurface,
            leftSub: scheme.onSurfaceVariant,
            rightBg: scheme.surfaceContainerLow,
            rightText: scheme.onSurface,
            rightBorder: scheme.outline,
            divider: scheme.outlineVariant,
            selectBg: scheme.primary,
            selectText: scheme.onPrimary,
            menuBg: scheme.surface,
            menuBorder: scheme.outline,
            menuStripe: scheme.primary,
            dialogBg: scheme.surface,
            dialogText: scheme.onSurface,
            dialogSub: scheme.onSurfaceVariant,
            buttonTop: scheme.surfaceContainerHigh,
            buttonLow: scheme.surfaceContainer,
            buttonBorder: scheme.outline,
            buttonText: scheme.onSurface,
            inputBg: scheme.surfaceContainerLowest,
            inputBorder: scheme.outline,
            sessionBand: scheme.surfaceContainerLowest,
            sessionBodyTop: scheme.surfaceContainer,
            sessionBodyLow: scheme.surfaceContainerLow,
            sessionText: scheme.onSurface
        };
    }
    if (mode === "dark") {
        return {
            barTop: "#2b5299",
            barMid: "#193973",
            barLow: "#132c59",
            barEdge: "#4472c4",
            trayTop: "#1a568f",
            trayMid: "#10406e",
            trayEdge: "#0b2a4a",
            startTop: "#4ea052",
            startMid: "#2d7f32",
            startLow: "#216125",
            startHover: "#39963f",
            startPressed: "#1e5a22",
            startText: "#ffffff",
            taskTop: "#27539e",
            taskLow: "#1e4484",
            taskBorder: "#102854",
            taskActiveTop: "#122b59",
            taskActiveLow: "#16346b",
            taskActiveBorder: "#0a1c3d",
            taskActiveText: "#ffffff",
            taskText: "#edf3ff",
            taskUrgentTop: "#e68523",
            taskUrgentLow: "#bd5d08",
            headerTop: "#2455ab",
            headerMid: "#18418c",
            headerLow: "#13336e",
            headerText: "#ffffff",
            orangeAccent: "#e58931",
            leftBg: "#1e232c",
            leftText: "#edf2fa",
            leftSub: "#a4b0c4",
            rightBg: "#1d2b44",
            rightText: "#dce8fb",
            rightBorder: "#324c78",
            divider: "#34445e",
            selectBg: "#2d64bd",
            selectText: "#ffffff",
            menuBg: "#1e232c",
            menuBorder: "#455570",
            menuStripe: "#2455ab",
            dialogBg: "#232833",
            dialogText: "#edf2fa",
            dialogSub: "#aeb9cc",
            buttonTop: "#363e4d",
            buttonLow: "#272d38",
            buttonBorder: "#567099",
            buttonText: "#edf2fa",
            inputBg: "#171b22",
            inputBorder: "#4b648a",
            sessionBand: "#0e224f",
            sessionBodyTop: "#294685",
            sessionBodyLow: "#1b3369",
            sessionText: "#ffffff"
        };
    }
    return {
        barTop: "#4993f5",
        barMid: "#245edb",
        barLow: "#1941a5",
        barEdge: "#68aaf9",
        trayTop: "#1798ed",
        trayMid: "#0f82d9",
        trayEdge: "#0a52a3",
        startTop: "#6bc16c",
        startMid: "#3c9e3d",
        startLow: "#2c7f2d",
        startHover: "#48b049",
        startPressed: "#267027",
        startText: "#ffffff",
        taskTop: "#4a8ef7",
        taskLow: "#3472dc",
        taskBorder: "#1b49a8",
        taskActiveTop: "#1a4ab0",
        taskActiveLow: "#1f53bd",
        taskActiveBorder: "#11327c",
        taskActiveText: "#ffffff",
        taskText: "#ffffff",
        taskUrgentTop: "#f79f36",
        taskUrgentLow: "#d96d0a",
        headerTop: "#4287e7",
        headerMid: "#2062d1",
        headerLow: "#164fb5",
        headerText: "#ffffff",
        orangeAccent: "#e58931",
        leftBg: "#ffffff",
        leftText: "#1f1f1f",
        leftSub: "#666666",
        rightBg: "#d3e5fa",
        rightText: "#0a246a",
        rightBorder: "#95bdee",
        divider: "#c5d4e8",
        selectBg: "#316ac5",
        selectText: "#ffffff",
        menuBg: "#ffffff",
        menuBorder: "#716f64",
        menuStripe: "#245edb",
        dialogBg: "#ece9d8",
        dialogText: "#000000",
        dialogSub: "#3b3b3b",
        buttonTop: "#ffffff",
        buttonLow: "#e3dfd1",
        buttonBorder: "#003c74",
        buttonText: "#000000",
        inputBg: "#ffffff",
        inputBorder: "#7f9db9",
        sessionBand: "#003399",
        sessionBodyTop: "#6d91e2",
        sessionBodyLow: "#5175d1",
        sessionText: "#ffffff"
    };
}

function groupTasks(toplevels, lookupFn) {
    const groups = [];
    const index = {};
    for (const win of toplevels || []) {
        const entry = lookupFn ? lookupFn(win.appId) : null;
        const key = entry && entry.id ? "e:" + entry.id : "a:" + (win.appId || win.title || "");
        let group = index[key];
        if (!group) {
            group = {
                key: key,
                entry: entry,
                appId: win.appId || "",
                icon: (entry && entry.icon) || win.appId || "application-x-executable",
                name: (entry && entry.name) || win.appId || win.title || "Window",
                windows: [],
                active: false
            };
            index[key] = group;
            groups.push(group);
        }
        group.windows.push(win);
        if (win.activated)
            group.active = true;
    }
    return groups.map(g => ({
        key: g.key,
        entry: g.entry,
        appId: g.appId,
        icon: g.icon,
        name: g.name,
        windows: g.windows,
        count: g.windows.length,
        active: g.active,
        label: g.windows.length === 1 ? (g.windows[0].title || g.name) : g.name
    }));
}

function frequentApps(apps, counts, pinnedIds, pinnedLimit, recentLimit) {
    const list = apps || [];
    const byId = {};
    for (const app of list)
        byId[app.id] = app;
    const pinned = [];
    const used = {};
    for (const id of pinnedIds || []) {
        if (pinned.length >= (pinnedLimit || 2))
            break;
        if (byId[id] && !used[id]) {
            pinned.push(byId[id]);
            used[id] = true;
        }
    }
    const tally = counts || {};
    const rest = list
        .filter(a => !used[a.id])
        .slice()
        .sort((a, b) => {
            const diff = (tally[b.id] || 0) - (tally[a.id] || 0);
            return diff !== 0 ? diff : a.name.localeCompare(b.name);
        });
    return {
        pinned: pinned,
        recent: rest.slice(0, recentLimit || 6)
    };
}

const FOLDER_RULES = [
    { name: "Accessories", icon: "folder", cats: ["Utility", "Accessibility", "TextEditor", "Calculator"] },
    { name: "Development", icon: "folder", cats: ["Development", "IDE"] },
    { name: "Games", icon: "folder", cats: ["Game"] },
    { name: "Graphics", icon: "folder", cats: ["Graphics"] },
    { name: "Internet", icon: "folder", cats: ["Network", "WebBrowser", "Email", "InstantMessaging"] },
    { name: "Multimedia", icon: "folder", cats: ["AudioVideo", "Audio", "Video", "Music"] },
    { name: "Office", icon: "folder", cats: ["Office"] },
    { name: "Settings", icon: "folder", cats: ["Settings"] },
    { name: "System Tools", icon: "folder", cats: ["System", "Monitor", "FileManager", "TerminalEmulator"] }
];

function categorizeApps(apps) {
    const sorted = (apps || []).slice().sort((a, b) => a.name.localeCompare(b.name));
    const buckets = {};
    for (const rule of FOLDER_RULES)
        buckets[rule.name] = [];
    const loose = [];
    for (const app of sorted) {
        const cats = app.categories || [];
        let matched = false;
        for (const rule of FOLDER_RULES) {
            if (rule.cats.some(c => cats.includes(c))) {
                buckets[rule.name].push(app);
                matched = true;
                break;
            }
        }
        if (!matched)
            loose.push(app);
    }
    const folders = FOLDER_RULES
        .filter(r => buckets[r.name].length > 0)
        .map(r => ({
            name: r.name,
            icon: r.icon,
            apps: buckets[r.name]
        }));
    return { folders: folders, loose: loose };
}
