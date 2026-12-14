const fs = require("fs");
const path = require("path");
const assert = require("node:assert/strict");

const source = fs.readFileSync(path.join(__dirname, "../shell/lib/winlayout.js"), "utf8").replace(".pragma library", "");
const layout = new Function(source + "\nreturn { movePin, quickTiles, settingsMatches, previewLeft };")();
const pins = ["missing", "a", "b", "folder:Tools|c|d"];
const shown = pins.slice(1);
assert.deepEqual(layout.movePin(pins, shown, "b", 0), ["missing", "b", "a", "folder:Tools|c|d"]);
assert.deepEqual(layout.movePin(pins, shown, "a", 2), ["missing", "b", "folder:Tools|c|d", "a"]);
assert.deepEqual(layout.movePin(pins, shown, "b", 1), pins);
assert.deepEqual(layout.quickTiles(["wifi", "old", "wifi", "night"], ["night", "wifi"]), ["wifi", "night"]);
assert.deepEqual(layout.quickTiles([], ["night"]), []);
const pages = [{ key: "system", name: "System", words: "mouse speed" }];
const options = [{ path: "bluetooth/Mouse", name: "Mouse pointer speed", icon: "mouse", words: "cursor" }];
assert.equal(layout.settingsMatches("  SPEED  mouse ", pages, options)[0].key, "bluetooth/Mouse");
assert.equal(layout.settingsMatches("cursor", pages, options).length, 1);
assert.deepEqual(layout.settingsMatches("no match", pages, options), []);
for (const screen of [800, 1280, 1920]) {
    for (const width of [216, 422, screen - 16]) {
        assert.equal(layout.previewLeft(0, width, screen), 8);
        assert.equal(layout.previewLeft(screen, width, screen), screen - width - 8);
        assert.equal(layout.previewLeft(screen / 2, width, screen), (screen - width) / 2);
    }
}
console.log("Windows layout checks passed");

const read = file => fs.readFileSync(path.join(__dirname, "..", file), "utf8");
const common = read("config/sway/config");
const keys = new Function(read("shell/lib/keys.js").replace(".pragma library", "") + "\nreturn {parse};")();
const aliases = { alt: "mod1", control: "ctrl" };
for (const profile of ["windows", "xp", "2000", "default"]) {
    const config = common + "\n" + read("config/sway/keys/" + profile);
    const variables = Object.fromEntries([...config.matchAll(/^set (\$\w+) (\S+)$/gm)].map(m => [m[1], m[2]]));
    const bindings = new Map();
    for (const [line, chord] of config.matchAll(/^bindsym (?:--\S+ )*(\S+) .+$/gm)) {
        const parts = chord.replace(/\$\w+/g, v => variables[v] ?? v).toLowerCase().split("+");
        const key = parts.pop();
        const id = parts.map(p => aliases[p] ?? p).sort().concat(key).join("+");
        assert.ok(!bindings.has(id), profile + ": " + line + " conflicts with " + bindings.get(id));
        bindings.set(id, line);
    }
    const guide = keys.parse(config);
    const expect = (label, chord) => assert.ok(guide.some(b => b.text === label && b.keys.split("  ·  ").includes(chord)), profile + ": missing " + label + " on " + chord);
    expect("Terminal", "Super + Enter");
    expect("Random wallpaper", profile === "windows" ? "Super + Shift + Alt + R" : "Super + Alt + R");
    if (profile !== "default") {
        expect("Run dialog", "Super + R");
        expect("Home folder", "Super + E");
        expect("Search", "Super + S");
    }
    if (profile === "windows")
        expect("Record screen", "Super + Alt + R");
    console.log("ok    " + profile + " bindings and keyboard guide");
}
