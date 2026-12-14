.pragma library

const apps = {
    "pcmanfm-qt": "folder", pcmanfm: "folder", "org.kde.dolphin": "folder", "org.gnome.nautilus": "folder", thunar: "folder",
    foot: "terminal", footclient: "terminal", "foot-server": "terminal", "foot-server-client": "terminal",
    "igris-settings": "settings", "igris-themes": "personalize",
    "igris-taskmgr": "tasks", "igris-capture": "capture", "igris-weather": "weather", "igris-clock": "clock",
    "nm-connection-editor": "network", "blueman-manager": "bluetooth", "igris-walls": "picture"
};

const sections = {
    home: "home", system: "system", bluetooth: "bluetooth", network: "network",
    personalization: "personalize", apps: "apps", accounts: "accounts", time: "time",
    gaming: "gaming", access: "access", privacy: "privacy", update: "update",
    themes: "personalize", display: "system", weather: "weather"
};

function lookup(map, key) {
    return Object.prototype.hasOwnProperty.call(map, key) ? map[key] : "";
}

function application(id) {
    return lookup(apps, (id || "").toLowerCase().replace(/\.desktop$/, ""));
}

function section(key) {
    return lookup(sections, (key || "").split("/")[0]);
}

function file(name) {
    if (/\.(avif|gif|jpe?g|png|svg|webp|heic)$/i.test(name))
        return "picture";
    if (/\.(avi|mkv|mov|mp4|webm)$/i.test(name))
        return "video";
    return "document";
}
