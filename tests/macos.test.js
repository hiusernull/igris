const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");

const read = file => fs.readFileSync(path.join(__dirname, "..", file), "utf8");
const base = read("config/sway/config");
const mac = read("config/sway/keys/macos");
const keys = new Function(read("shell/lib/keys.js").replace(".pragma library", "") + "\nreturn {parse};")();
const help = keys.parse(base + "\n" + mac);
const vars = Object.fromEntries([...base.matchAll(/^set (\$\w+) (\S+)$/gm)].map(m => [m[1], m[2]]));
const combos = new Map();

for (const [line, chord] of (base + "\n" + mac).matchAll(/^bindsym (?:--\S+ )*(\S+) .+$/gm)) {
    const parts = chord.replace(/\$\w+/g, v => vars[v] ?? v).toLowerCase().split("+");
    const key = parts.pop();
    const normalized = parts.map(p => p === "alt" ? "mod1" : p).sort().concat(key).join("+");
    assert.ok(!combos.has(normalized), line + " conflicts with " + combos.get(normalized));
    combos.set(normalized, line);
}
console.log("ok    macOS and common top-level bindings do not collide");

for (const [text, key] of [
    ["Launcher", "Super + Space"],
    ["Apps", "Super + D"],
    ["Task view", "Ctrl + Up"],
    ["Home folder", "Super + Shift + O"],
    ["Downloads", "Super + Shift + D"],
    ["Close window", "Super + W"],
    ["Preferences", "Super + ,"]
])
    assert.ok(help.some(b => b.text === text && b.keys.split("  ·  ").includes(key)), text + " missing " + key);
console.log("ok    macOS help includes shared and profile-specific shortcuts");

const pages = new Function(read("shell/lib/macpages.js").replace(".pragma library", "") + "\nreturn {catalog, resolve, search};")();
const searchSource = read("shell/services/Search.qml");
const descriptors = key => JSON.parse(searchSource.split("readonly property var " + key + ": ")[1].split("\n    ]")[0].replace(/(\w+): /g, '"$1": ') + "]");
const items = pages.catalog(descriptors("pages"), descriptors("options"));
const paths = items.map(p => p.path);
assert.equal(new Set(paths).size, 33);
assert.equal(pages.search(items, " ").length, 21);
for (const path of paths)
    assert.equal(pages.resolve(path), path);
for (const [query, path] of [
    ["vpn", "network/VPN"], ["Startup", "apps/Startup"], ["touchpad scrolling", "bluetooth/Touchpad"],
    ["mouse speed", "bluetooth/Mouse"], ["liquid glass", "appearance"], ["Dock", "multitasking"],
    ["accent color", "appearance"], ["fonts", "personalization/Fonts"], ["Klavye", "time"]
])
    assert.equal(pages.search(items, query)[0]?.path, path, query);
assert.deepEqual(pages.search(items, "taskbar"), []);
assert.equal(pages.resolve("personalization/Taskbar"), "multitasking");
assert.equal(pages.resolve("personalization/Colors"), "appearance");
assert.equal(pages.resolve("network/unknown"), "network");
assert.equal(pages.resolve("unknown"), "appearance");
console.log("ok    macOS settings and Spotlight share searchable pages and nested routes");
