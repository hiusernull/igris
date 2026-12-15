const fs = require("fs");
const path = require("path");
const assert = require("assert");

function load(name, exports) {
    const file = path.join(__dirname, "..", "shell", "lib", name);
    const source = fs.readFileSync(file, "utf8").replace(".pragma library", "");
    return new Function(source + "\nreturn {" + exports.join(",") + "};")();
}

const fuzzy = load("fuzzy.js", ["rank", "calc", "score"]);
const keys = load("keys.js", ["parse", "key"]);
const emoji = load("emoji.js", ["parse"]);
let failed = 0;

function test(name, body) {
    try {
        body();
        console.log("ok    " + name);
    } catch (e) {
        failed++;
        console.log("FAIL  " + name + "\n      " + e.message);
    }
}

test("calc evaluates arithmetic", () => {
    assert.strictEqual(fuzzy.calc("2+2"), "4");
    assert.strictEqual(fuzzy.calc("2^10"), "1024");
    assert.strictEqual(fuzzy.calc("(1+2)*3/4"), "2.25");
    assert.strictEqual(fuzzy.calc("10 % 4"), "2");
});

test("calc ignores plain text and unsafe input", () => {
    assert.strictEqual(fuzzy.calc("firefox"), null);
    assert.strictEqual(fuzzy.calc("42"), null);
    assert.strictEqual(fuzzy.calc("alert(1)+1"), null);
    assert.strictEqual(fuzzy.calc("1/0"), null);
});

const apps = [
    { id: "a", name: "Firefox", genericName: "Web Browser", comment: "" },
    { id: "b", name: "Files", genericName: "File Manager", comment: "" },
    { id: "c", name: "Foot", genericName: "Terminal", comment: "" },
    { id: "d", name: "Brave", genericName: "Web Browser", comment: "" }
];

test("rank prefers name prefixes", () => {
    assert.strictEqual(fuzzy.rank("fi", apps, 10, {})[0].name, "Files");
    assert.strictEqual(fuzzy.rank("brow", apps, 10, {}).length, 2);
});

test("rank ignores scattered letters in keywords and comments", () => {
    const noisy = [{ id: "v", name: "Volume Control", genericName: "", keywords: "pulseaudio fader mixer recording", comment: "Adjust the volume level of inputs and recordings" }];
    assert.strictEqual(fuzzy.rank("fire", noisy.concat(apps), 10, {}).length, 1);
    assert.strictEqual(fuzzy.rank("mixer", noisy, 10, {}).length, 1);
});

test("rank boosts often used apps", () => {
    const top = fuzzy.rank("f", apps, 10, { c: 20 })[0];
    assert.strictEqual(top.name, "Foot");
});

test("rank keeps order without query or counts", () => {
    assert.deepStrictEqual(fuzzy.rank("", apps, 2, null).map(a => a.id), ["a", "b"]);
    assert.strictEqual(fuzzy.rank("", apps, 10, { d: 3 })[0].id, "d");
});

const config = `set $mod Mod4
set $qs qs -c igris ipc call
bindsym $mod+Return exec foot
bindsym $mod+d exec $qs panel toggle launcher
bindsym $mod+period exec $qs panel search .
bindsym --locked XF86AudioMute exec $qs audio mute
bindsym $mod+1 workspace number 1
bindsym $mod+2 workspace number 2
bindsym $mod+3 workspace number 3
bindsym $mod+4 workspace number 4
bindsym $mod+5 workspace number 5
mode "resize" {
    bindsym h resize shrink width 20px
}
bindsym $mod+r mode "resize"`;

test("keys expands variables and names", () => {
    const binds = keys.parse(config);
    const launcher = binds.find(b => b.text === "Launcher");
    assert.strictEqual(launcher.keys, "Super + D");
    assert.strictEqual(binds.find(b => b.text === "Terminal").group, "Apps");
    assert.strictEqual(binds.find(b => b.text === "Mute").keys, "Mute");
});

test("app launches inherit the Qt theme and keep readable shortcut names", () => {
    const read = file => fs.readFileSync(path.join(__dirname, "../config", file), "utf8");
    const theme = read("environment/igris.conf").match(/^QT_QPA_PLATFORMTHEME=.+$/m)[0];
    assert.ok(read("sway/config").includes("set $qt env " + theme));
    assert.doesNotMatch(read("systemd/igris.service"), /^Environment=QT_QPA_PLATFORMTHEME=$/m);
    const bindings = keys.parse(read("sway/config") + "\n" + read("sway/keys/macos"));
    for (const name of ["Terminal", "Home folder", "Downloads"])
        assert.ok(bindings.some(b => b.group === "Apps" && b.text === name), name);
});

test("keys collapses numbered workspaces and skips modes", () => {
    const binds = keys.parse(config);
    assert.strictEqual(binds.find(b => b.text === "Go to workspace").keys, "Super + 1…0");
    assert.ok(!binds.some(b => b.text.startsWith("Resize shrink")));
    assert.ok(binds.some(b => b.text === "Resize mode"));
    assert.ok(binds.some(b => b.text === "Emoji"));
});

test("sway exec lines keep shell separators quoted", () => {
    const config = ["config", "keys/graphical"].map(name => fs.readFileSync(path.join(__dirname, "..", "config", "sway", name), "utf8")).join("\n");
    for (const line of config.split("\n")) {
        if (!/^\s*(exec|exec_always|bindsym|bindgesture)\b/.test(line))
            continue;
        let quote = "";
        for (const ch of line) {
            if (quote) {
                if (ch === quote)
                    quote = "";
            } else if (ch === "'" || ch === '"') {
                quote = ch;
            } else {
                assert.notStrictEqual(ch, ";", "sway splits commands on ';': " + line);
            }
        }
    }
});

test("emoji keeps qualified emoji without skin tones or components", () => {
    const text = [
        "# group: Smileys & Emotion",
        "1F600                                                  ; fully-qualified     # 😀 E1.0 grinning face",
        "263A                                                   ; unqualified         # ☺ E0.6 smiling face",
        "# group: People & Body",
        "1F44B 1F3FB                                            ; fully-qualified     # 👋🏻 E1.0 waving hand: light skin tone",
        "# group: Component",
        "1F3FB                                                  ; fully-qualified     # 🏻 E1.0 light skin tone"
    ].join("\n");
    const list = emoji.parse(text);
    assert.strictEqual(list.length, 1);
    assert.deepStrictEqual(list[0], { id: "😀", emoji: "😀", name: "grinning face", comment: "Smileys & Emotion" });
    const all = emoji.parse(fs.readFileSync(process.env.IGRIS_EMOJI_TEST || "/usr/share/unicode/emoji/emoji-test.txt", "utf8"));
    assert.ok(all.length > 1500 && all.some(e => e.name === "red heart"));
});

test("qml runs no inline shell scripts", () => {
    const walk = dir => fs.readdirSync(dir, { withFileTypes: true }).flatMap(e => e.isDirectory() ? walk(path.join(dir, e.name)) : [path.join(dir, e.name)]);
    const shell = path.join(__dirname, "..", "shell");
    const offenders = walk(shell).filter(f => f.endsWith(".qml")).filter(f => /\["(sh|bash)",\s*"-c"/.test(fs.readFileSync(f, "utf8")));
    assert.deepStrictEqual(offenders, []);
});

test("Bluetooth pairs before trusting and skips duplicate connection requests", () => {
    const source = fs.readFileSync(path.join(__dirname, "../shell/modules/connect/Devices.qml"), "utf8");
    const methods = source.match(/function completePair\(\)[\s\S]*?(?=function status\()/)[0];
    const panel = new Function("finish", "BluetoothDeviceState", `
        let pending = null, rejected = null, on = true;
        ${methods}
        return { choose, completePair };
    `)({ stop() {}, restart() {} }, { Connecting: 1 });
    const calls = [];
    const device = {
        pair() { calls.push("pair"); },
        set trusted(value) { calls.push(["trust", value]); },
        connect() { calls.push("connect"); },
        cancelPair() { calls.push("cancel"); }
    };
    panel.choose(device);
    panel.completePair();
    assert.deepStrictEqual(calls, ["pair"]);
    device.pairing = true;
    panel.choose(device);
    device.pairing = false;
    device.paired = true;
    panel.completePair();
    assert.deepStrictEqual(calls, ["pair", "cancel"]);
    device.paired = false;
    panel.choose(device);
    device.paired = true;
    panel.completePair();
    panel.completePair();
    assert.deepStrictEqual(calls.slice(2), ["pair", ["trust", true], "connect"]);
    device.paired = false;
    panel.choose(device);
    device.paired = true;
    device.connected = true;
    panel.completePair();
    assert.deepStrictEqual(calls.slice(5), ["pair", ["trust", true]]);
});

const luna = load("luna.js", ["groupTasks", "categorizeApps", "frequentApps"]);

test("Luna groups windows by desktop entry without losing individual titles", () => {
    const first = { appId: "foot", title: "First" };
    const second = { appId: "footclient", title: "Second" };
    const other = { appId: "constructor", title: "Separate" };
    const groups = luna.groupTasks([first, other, second], id => id.startsWith("foot") ? { id: "foot", name: "Terminal" } : null);
    assert.deepStrictEqual(groups.map(group => group.name), ["Terminal", "constructor"]);
    assert.deepStrictEqual(groups[0].windows, [first, second]);
    assert.deepStrictEqual(luna.groupTasks([], () => null), []);
});

test("Luna lists every program once, including uncategorized applications", () => {
    const apps = [
        { id: "editor", name: "Editor", categories: ["Utility", "Development"] },
        { id: "extra", name: "Extra" },
        { id: "calc", name: "Calculator", categories: ["Calculator"] }
    ];
    const catalog = luna.categorizeApps(apps);
    assert.deepStrictEqual(catalog.folders.map(f => f.name), ["Accessories"]);
    assert.deepStrictEqual(catalog.folders[0].apps.map(a => a.id), ["calc", "editor"]);
    assert.deepStrictEqual(catalog.loose, [apps[1]]);
    const menu = luna.frequentApps(apps, { extra: 7 }, ["missing", "editor", "editor"], 2, 2);
    assert.deepStrictEqual(menu.pinned, [apps[0]]);
    assert.deepStrictEqual(menu.recent, [apps[1], apps[2]]);
});

test("XP adds Run and Control Panel to the active shortcut guide", () => {
    const config = path.join(__dirname, "..", "config", "sway");
    const read = name => fs.readFileSync(path.join(config, name), "utf8");
    const guide = keys.parse(read("config") + "\n" + read("keys/xp"));
    assert(guide.some(b => b.text === "Run dialog" && b.keys === "Super + R"));
    assert(guide.some(b => b.text === "Control Panel" && b.keys.includes("Super + I")));
    assert(guide.some(b => b.text === "Launcher" && b.keys.includes("Ctrl + Esc")));
});

process.exit(failed ? 1 : 0);
