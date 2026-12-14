.pragma library

const sections = [
    ["network", "Wi-Fi & Network", "wifi", "#057fff"],
    ["bluetooth", "Bluetooth", "bluetooth", "#057fff", "bluetooth devices pair headphones keyboard cihaz"],
    ["power", "Battery & Power", "battery_full", "#34bd52"],
    ["home", "General", "settings", "#898b91", "system about storage updates"],
    ["access", "Accessibility", "accessibility", "#2477ee"],
    ["appearance", "Appearance", "contrast", "#25262b", "dark light liquid glass color accent motion transparency"],
    ["multitasking", "Desktop & Dock", "dock", "#5856d6", "dock magnification favorites pinned apps mission control spaces switcher"],
    ["display", "Displays", "desktop_windows", "#4678e3"],
    ["personalization", "Wallpaper", "wallpaper", "#9953df", "wallpaper backgrounds slideshow pictures duvar kağıdı"],
    ["notifications", "Notifications", "notifications", "#ff403c"],
    ["sound", "Sound", "volume_up", "#f6415e"],
    ["time", "Date & Time", "schedule", "#53565d"],
    ["privacy", "Privacy & Security", "shield", "#1881ed"],
    ["accounts", "Users & Groups", "group", "#777b80"],
    ["apps", "Applications", "apps", "#158afa"],
    ["storage", "Storage", "storage", "#8c8f94"],
    ["clipboard", "Clipboard", "content_paste", "#ed8d23"],
    ["weather", "Weather", "partly_cloudy_day", "#289af5"],
    ["update", "Software Update", "autorenew", "#777b80"],
    ["themes", "Desktop Profiles", "style", "#7756d9"],
    ["about", "About", "info", "#737680"]
];

const children = {
    bluetooth: ["Mouse", "Touchpad", "Printers & scanners"],
    network: ["VPN", "Proxy", "Mobile hotspot", "Advanced network settings"],
    apps: ["Installed apps", "Default apps", "Startup"],
    personalization: ["Fonts", "Lock screen"]
};

function resolve(path) {
    if (path === "system") return "home";
    if (path === "personalization/Colors") return "appearance";
    if (/^personalization\/(Taskbar|Start)/.test(path)) return "multitasking";
    const [key, child] = path.split("/");
    if (!sections.some(row => row[0] === key)) return "appearance";
    return children[key]?.includes(child) ? key + "/" + child : key;
}

function catalog(pages, options) {
    const items = sections.map(([key, name, icon, color, words]) => ({
        key, name, icon, color, path: key, words: words ?? pages.find(p => p.key === key)?.words ?? ""
    }));
    for (const item of items.slice()) {
        for (const title of children[item.key] ?? []) {
            const path = item.key + "/" + title;
            const option = options.find(o => o.path === path);
            items.push(Object.assign({}, item, { path, name: title === "Startup" ? "Login Items" : title, icon: option?.icon ?? item.icon, words: title }));
        }
    }
    for (const option of options) {
        if (["Desktop icons", "Snap windows"].includes(option.name) || /\/(Start|Taskbar)/.test(option.path)) continue;
        const item = items.find(p => p.path === resolve(option.path));
        if (item) item.words += " " + option.name + " " + option.words;
    }
    return items;
}

function search(items, text) {
    const query = text.trim().toLowerCase();
    if (!query) return items.filter(p => p.path === p.key);
    const terms = query.split(/\s+/);
    const score = p => p.name.toLowerCase() === query ? 0 : p.name.toLowerCase().includes(query) ? 1 : 2;
    return items.filter(p => terms.every(t => (p.name + " " + p.words).toLowerCase().includes(t))).sort((a, b) => score(a) - score(b));
}
