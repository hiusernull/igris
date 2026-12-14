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
