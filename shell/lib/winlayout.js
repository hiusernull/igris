.pragma library

function movePin(ids, displayed, id, index) {
    const rest = Array.from(ids).filter(value => value !== id);
    const anchor = displayed.filter(value => value !== id)[Math.max(0, index)];
    const at = rest.indexOf(anchor);
    rest.splice(at < 0 ? rest.length : at, 0, id);
    return rest;
}

function quickTiles(saved, supported) {
    return saved.filter((key, i) => supported.includes(key) && saved.indexOf(key) === i);
}

function settingsMatches(query, pages, options) {
    const words = query.trim().toLowerCase().split(/\s+/);
    const matches = text => words.every(word => text.toLowerCase().includes(word));
    const items = pages.concat(options.map(o => ({ key: o.path, name: o.name, icon: o.icon, words: o.words })));
    return items.filter(p => matches(p.name + " " + p.words)).sort((a, b) => Number(matches(b.name)) - Number(matches(a.name)));
}

function previewLeft(center, width, screen) {
    return Math.max(8, Math.min(screen - width - 8, Math.round(center - width / 2)));
}

function initialPins(saved, original) {
    if (saved.length !== original.length || saved.some((id, i) => id !== original[i]))
        return saved.slice();
    const first = ["brave-browser", "pcmanfm-qt", "igris-settings", "igris-walls", "igris-clock", "igris-capture",
                   "foot", "igris-taskmgr", "igris-weather", "google-chrome", "org.telegram.desktop", "discord"];
    return first.concat(original.filter(id => !first.includes(id)));
}

function switchIndex(windows, steps) {
    const count = windows.length;
    if (!count)
        return 0;
    const current = Math.max(0, windows.findIndex(w => w.focused));
    return ((current + steps) % count + count) % count;
}
