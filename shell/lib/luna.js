.pragma library

function groupTasks(toplevels, lookup) {
    const groups = new Map();
    for (const win of toplevels) {
        const entry = lookup(win.appId);
        const key = entry?.id || win.appId || win.title || "window";
        if (!groups.has(key))
            groups.set(key, { key, entry, name: entry?.name || win.appId || "Window", windows: [] });
        groups.get(key).windows.push(win);
    }
    return Array.from(groups.values());
}

function frequentApps(apps, counts, pinnedIds, pinnedLimit, recentLimit) {
    const list = apps || [];
    const byId = Object.create(null);
    for (const app of list)
        byId[app.id] = app;
    const pinned = [];
    const used = Object.create(null);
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
