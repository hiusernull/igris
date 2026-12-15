const fs = require("fs");
const path = require("path");
const assert = require("node:assert/strict");

const source = fs.readFileSync(path.join(__dirname, "../shell/lib/winlayout.js"), "utf8").replace(".pragma library", "");
const layout = new Function(source + "\nreturn { movePin, quickTiles, settingsMatches, previewLeft, switchIndex };")();
const windows = [{focused: true}, {focused: false}, {focused: false}];
assert.equal(layout.switchIndex([], 1), 0);
assert.equal(layout.switchIndex(windows, 1), 1);
assert.equal(layout.switchIndex(windows, -1), 2);
assert.equal(layout.switchIndex(windows, -4), 2);
assert.equal(layout.switchIndex(windows.slice().reverse(), 1), 0);
assert.equal(layout.switchIndex(windows.slice(1), 1), 1);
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
const common = read("config/sway/config") + "\n" + read("config/sway/keys/graphical");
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
        expect("Close panel or window", "Alt + F4");
        assert.match(config, /^bindsym --no-repeat Mod1\+F4 exec \$qs panel quit$/m);
        expect("Home folder", "Super + E");
        expect("Search", "Super + S");
    }
    if (profile === "windows")
        expect("Record screen", "Super + Alt + R");
    console.log("ok    " + profile + " bindings and keyboard guide");
}

const icons = new Function(read("shell/lib/winicons.js").replace(".pragma library", "") + "\nreturn {apps, sections, application, section, file};")();
const { initialPins } = new Function(source + "\nreturn {initialPins};")();
const defaults = JSON.parse(read("shell/services/Settings.qml").match(/defaultPins: (\[.+\])/)[1]);
const fresh = initialPins(defaults, defaults);
assert.equal(fresh.length, new Set(fresh).size);
assert.ok(defaults.every(id => fresh.includes(id)));
for (const saved of [[], ["folder:Tools|foot|btop"], defaults.slice().reverse()])
    assert.deepEqual(initialPins(saved, defaults), saved);
const tools = [...(read("shell/services/WinStart.qml") + read("shell/services/Search.qml")).matchAll(/id: "(igris-[a-z]+)"/g)].map(m => m[1]);
for (const id of fresh.filter(id => id.startsWith("igris-")))
    assert.ok(tools.includes(id), "No launcher action for " + id);
for (const id of tools)
    assert.ok(icons.application(id), "Missing system tool icon for " + id);
const sections = JSON.parse(read("shell/modules/preferences/Preferences.qml").match(/var order: (\[.+\])/)[1]);
for (const id of sections)
    assert.ok(icons.section(id), "Missing Settings icon for " + id);
for (const id of ["foot", "Foot.desktop", "footclient"])
    assert.equal(icons.application(id), "terminal");
assert.equal(icons.application("pcmanfm-qt.desktop"), "folder");
assert.equal(icons.application("constructor"), "");
assert.equal(icons.application("unlisted"), "");
assert.equal(icons.file("Background.JPG"), "picture");
assert.equal(icons.file("Video.mkv"), "video");
assert.equal(icons.file("Notes.txt"), "document");
for (const name of [...Object.values(icons.apps), ...Object.values(icons.sections)])
    assert.ok(read("shell/assets/windows/" + name + ".svg").startsWith("<svg"));
console.log("ok    Windows Start defaults, custom pins and system artwork");

const search = read("shell/services/Search.qml");
const descriptors = key => JSON.parse(search.split("readonly property var " + key + ": ")[1].split("\n    ]")[0].replace(/(\w+): /g, '"$1": ') + "]");
const routes = new Set([...descriptors("pages").map(p => p.key), ...descriptors("options").map(p => p.path)]);
const preferences = read("shell/modules/preferences/Preferences.qml");
const children = {network: "Network", bluetooth: "Devices", apps: "Apps"};
for (const route of routes) {
    const [page, sub] = route.split("/");
    assert.ok(preferences.includes('window.page === "' + page + '"') || preferences.includes('"' + page + '"].includes(window.page)'), route);
    if (sub) {
        const view = children[page] ? read("shell/modules/preferences/" + children[page] + ".qml") : preferences;
        assert.ok(view.includes('sub === "' + sub + '"'), "Missing settings view for " + route);
    }
}
console.log("ok    " + routes.size + " Windows settings routes have matching views");

const controls = {Entry: "onClicked", Button: "onClicked", Switch: "onToggled", Choice: "onPicked", Slider: "onMoved", ClassicButton: "onClicked", LunaButton: "onClicked"};
const block = new RegExp("^( *)(?:delegate: )?(" + Object.keys(controls).join("|") + ") \\{(?=([^\\n}]*\\}|\\n[\\s\\S]*?^\\1\\}))", "gm");
let total = 0;
for (const dir of ["preferences", "flyouts", "classic", "luna", "taskmgr", "dashboard", "taskview", "session", "bar", "launcher", "connect", "clipboard", "desktop", "snap", "keys", "notifications", "wallpaper", "capture"]) {
    const folder = "shell/modules/" + dir;
    for (const file of fs.readdirSync(path.join(__dirname, "..", folder)).filter(name => name.endsWith(".qml"))) {
        const source = read(folder + "/" + file);
        for (const match of source.matchAll(block)) {
            const [, indent, type, body] = match;
            const direct = body.startsWith("\n") ? body.split("\n").filter(line => line.search(/\S/) === indent.length + 4).join("\n") : body;
            const inert = type === "Entry" && direct.includes("interactive: false");
            assert.ok(inert || direct.includes(controls[type] + ":"),
                file + " line " + source.slice(0, match.index).split("\n").length + " needs " + controls[type]);
            total++;
        }
    }
}
console.log("ok    " + total + " Windows control declarations and settings rows");

const captions = new Function(read("shell/lib/captions.js").replace(".pragma library", "") + "\nreturn {visible, transition};")();
const base = {id: 1, output: "A", x: 0, y: 28, width: 800, height: 570, decoration: 28, visible: true, minimized: false};
const dialog = {...base, id: 2, x: 630, y: 40, floating: true, focused: true};
const hidden = {...base, visible: false, minimized: true};
assert.deepEqual(captions.visible([base, dialog]), [dialog]);
assert.equal(captions.visible([base, {...dialog, output: "B"}]).length, 2);
assert.deepEqual(captions.visible([hidden, {...base, fullscreen: true}, {...base, decoration: 0}]), []);
assert.deepEqual(captions.transition([base], [hidden]), {window: base, down: true});
assert.deepEqual(captions.transition([hidden], [base]), {window: base, down: false});
assert.equal(captions.transition([base], [{...base, visible: false}]), null);
for (const profile of ["windows", "xp", "2000", "macos", "gnome", "kde", "hyprland"]) {
    const guide = keys.parse(common + "\n" + read("config/sway/keys/" + profile));
    for (const key of ["Alt + F8", "Alt + F9", "Alt + Shift + F9", "Alt + F10", "Super + Ctrl + M"])
        assert.ok(guide.some(item => item.keys.split("  ·  ").includes(key)), profile + " missing " + key);
}
console.log("ok    caption occlusion, minimize transitions and shared shortcuts");
assert.deepEqual(captions.transition([base], []), {window: base, down: true});
assert.deepEqual(captions.transition([], [base]), {window: base, down: false});

// A client-provided title or plain border gets the same center grip, regardless of app ID.
const edge = {...base, decoration: 0, focused: true, app: "unlisted.client"};
assert.deepEqual(captions.visible([edge]), [edge]);
for (const patch of [{focused: false}, {fullscreen: true}, {minimized: true}, {width: 54}, {height: 25}])
    assert.deepEqual(captions.visible([{...edge, ...patch}]), []);
assert.deepEqual(captions.visible([edge, dialog]), [edge, dialog]);
const covering = {...dialog, x: 367, width: 90};
assert.deepEqual(captions.visible([edge, covering]), [covering]);
assert.deepEqual(captions.visible([edge, {...covering, y: 160}]).length, 2);
assert.doesNotMatch(common, /\$own_caption/);
console.log("ok    focused window controls respect floating dialogs and fullscreen");
