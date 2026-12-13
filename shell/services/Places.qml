pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    readonly property string home: Quickshell.env("HOME")
    readonly property var list: [
        {
            key: "settings",
            name: "Settings",
            icon: "settings"
        },
        {
            key: "explorer",
            name: "File Explorer",
            icon: "folder_open",
            path: home
        },
        {
            key: "documents",
            name: "Documents",
            icon: "description",
            path: home + "/Documents"
        },
        {
            key: "downloads",
            name: "Downloads",
            icon: "download",
            path: home + "/Downloads"
        },
        {
            key: "music",
            name: "Music",
            icon: "music_note",
            path: home + "/Music"
        },
        {
            key: "pictures",
            name: "Pictures",
            icon: "image",
            path: home + "/Pictures"
        },
        {
            key: "videos",
            name: "Videos",
            icon: "movie",
            path: home + "/Videos"
        },
        {
            key: "network",
            name: "Network",
            icon: "lan"
        },
        {
            key: "personal",
            name: "Personal folder",
            icon: "home",
            path: home
        }
    ]

    function find(key) {
        return list.find(p => p.key === key) ?? null;
    }

    function open(key) {
        const place = find(key);
        if (!place)
            return;
        if (key === "settings")
            Panels.settings("home");
        else if (key === "network")
            Panels.settings("network");
        else
            Quickshell.execDetached(["xdg-open", place.path]);
    }

    function toggle(key, on) {
        const rest = Settings.startFolders.filter(k => k !== key);
        Settings.startFolders = on ? list.map(p => p.key).filter(k => rest.includes(k) || k === key) : rest;
    }
}
