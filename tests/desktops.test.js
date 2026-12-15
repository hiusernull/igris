const fs = require("node:fs");
const path = require("node:path");
const assert = require("node:assert/strict");

const read = file => fs.readFileSync(path.join(__dirname, "..", file), "utf8");
const library = (name, names) => new Function(read("shell/lib/" + name + ".js").replace(".pragma library", "") + "\nreturn {" + names + "};")();
const { toggle, swap } = library("favorites", "toggle, swap");
const saved = Object.freeze(["editor", "missing", "foot"]);
assert.deepEqual(toggle(saved, "foot"), ["editor", "missing"]);
assert.deepEqual(toggle(saved, "files"), ["editor", "missing", "foot", "files"]);
assert.deepEqual(toggle(toggle(saved, "files"), "files"), saved);
assert.deepEqual(swap(saved, "editor", "foot"), ["foot", "missing", "editor"]);
assert.deepEqual(swap(saved, "editor", undefined), saved);
assert.deepEqual(swap(saved, "missing-id", "editor"), saved);
console.log("Desktop favorites checks passed");

const { parse } = library("keys", "parse");
const common = read("config/sway/config") + "\n" + read("config/sway/keys/graphical");
const aliases = { alt: "mod1", control: "ctrl" };
for (const profile of ["gnome", "kde", "hyprland"]) {
    const config = common + "\n" + read("config/sway/keys/" + profile);
    const vars = Object.fromEntries([...config.matchAll(/^set (\$\w+) (\S+)$/gm)].map(m => [m[1], m[2]]));
    const chords = new Set();
    for (const [, chord] of config.matchAll(/^bindsym (?:--\S+ )*(\S+) .+$/gm)) {
        const parts = chord.replace(/\$\w+/g, v => vars[v] ?? v).toLowerCase().split("+");
        const key = parts.pop();
        const id = parts.map(p => aliases[p] ?? p).sort().concat(key).join("+");
        assert.ok(!chords.has(id), profile + " duplicate shortcut " + id);
        chords.add(id);
    }
    const guide = parse(config);
    const expect = (label, chord) => assert.ok(guide.some(b => b.text === label && b.keys.split("  ·  ").includes(chord)), profile + " missing " + label + " on " + chord);
    expect("Launcher", profile === "hyprland" ? "Super + D" : "Super");
    expect("Launcher", "Super + Space");
    expect("Terminal", "Super + Enter");
    expect("Preferences", "Super + I");
    expect("Lock", profile === "hyprland" ? "Super + Ctrl + L" : "Super + L");
    expect("Notifications and calendar", "Super + M");
    if (profile === "gnome") {
        expect("Apps", "Super + A");
        expect("Quick settings", "Super + S");
        expect("Notifications and calendar", "Super + V");
        expect("Split vertically", "Super + Ctrl + V");
    } else if (profile === "hyprland") {
        expect("Quick settings", "Super + A");
        expect("Resize mode", "Super + R");
        expect("Move window to workspace", "Super + Shift + 1…0");
        expect("Go to workspace", "Super + 1…0");
    } else {
        expect("Quick settings", "Super + A");
        expect("KRunner", "Alt + Space");
        expect("KRunner", "Alt + F2");
        expect("Split vertically", "Super + V");
    }
    console.log("ok    " + profile + " bindings and keyboard guide");
}
