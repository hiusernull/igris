pragma Singleton

import QtQuick
import Quickshell

Singleton {
    readonly property var tools: [
        { id: "igris-walls", name: "Backgrounds", keywords: "wallpaper desktop picture", glyph: "wallpaper", panel: "walls" },
        { id: "igris-capture", name: "Snipping Tool", keywords: "screenshot screen recording", glyph: "crop", panel: "capture" },
        { id: "igris-taskmgr", name: "Task Manager", keywords: "processes cpu memory taskmgr", glyph: "monitoring", panel: "taskmgr" },
        { id: "igris-weather", name: "Weather", keywords: "forecast widgets", glyph: "cloud", panel: "weather" },
        { id: "igris-clock", name: "Clock & calendar", keywords: "date time focus", glyph: "schedule", panel: "center" },
        ...Search.builtin.map(entry => entry.id === "igris-themes" ? Object.assign({}, entry, { panel: "", run: () => Panels.settings("themes") }) : entry)
    ].map(entry => Object.assign({ categories: ["Utility"] }, entry))

    readonly property var apps: tools.concat(Search.apps.map(app => {
        const title = app.id === "pcmanfm-qt" ? "File Explorer" : app.id === "foot" ? "Terminal" : "";
        if (!title)
            return app;
        return {
            id: app.id, name: title, icon: app.icon, categories: app.categories,
            genericName: app.name, keywords: app.keywords, comment: app.comment,
            execute: () => app.execute()
        };
    }))

    function togglePin(id) {
        const list = Array.from(Settings.windowsPinned);
        Settings.windowsPinned = list.includes(id) ? list.filter(p => p !== id) : list.concat([id]);
    }
}
