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
const xp = load("xp.js", ["palette", "groupTasks", "frequentApps", "categorizeApps"]);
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

test("keys collapses numbered workspaces and skips modes", () => {
    const binds = keys.parse(config);
    assert.strictEqual(binds.find(b => b.text === "Go to workspace").keys, "Super + 1…0");
    assert.ok(!binds.some(b => b.text.startsWith("Resize shrink")));
    assert.ok(binds.some(b => b.text === "Resize mode"));
    assert.ok(binds.some(b => b.text === "Emoji"));
});

test("sway exec lines keep shell separators quoted", () => {
    const config = fs.readFileSync(path.join(__dirname, "..", "config", "sway", "config"), "utf8");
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
    const all = emoji.parse(fs.readFileSync("/usr/share/unicode/emoji/emoji-test.txt", "utf8"));
    assert.ok(all.length > 1500 && all.some(e => e.name === "red heart"));
});

test("qml runs no inline shell scripts", () => {
    const walk = dir => fs.readdirSync(dir, { withFileTypes: true }).flatMap(e => e.isDirectory() ? walk(path.join(dir, e.name)) : [path.join(dir, e.name)]);
    const shell = path.join(__dirname, "..", "shell");
    const offenders = walk(shell).filter(f => f.endsWith(".qml")).filter(f => /\["(sh|bash)",\s*"-c"/.test(fs.readFileSync(f, "utf8")));
    assert.deepStrictEqual(offenders, []);
});

test("xp palette returns light, dark and contrast colors", () => {
    const light = xp.palette("light", "", null);
    const dark = xp.palette("dark", "", null);
    const hc = xp.palette("dark", "night", {
        primary: "#ffee32",
        onPrimary: "#000000",
        surface: "#000000",
        surfaceContainerLowest: "#000000",
        surfaceContainerLow: "#000000",
        surfaceContainer: "#000000",
        surfaceContainerHigh: "#101010",
        surfaceContainerHighest: "#1a1a1a",
        onSurface: "#ffffff",
        onSurfaceVariant: "#8080ff",
        outline: "#ffffff",
        outlineVariant: "#ffffff",
        error: "#ff6060",
        tertiary: "#3ff23f"
    });
    assert.strictEqual(light.barMid, "#245edb");
    assert.strictEqual(light.startMid, "#3c9e3d");
    assert.strictEqual(light.rightBg, "#d3e5fa");
    assert.notStrictEqual(dark.leftBg, light.leftBg);
    assert.strictEqual(hc.selectBg, "#ffee32");
    assert.strictEqual(hc.selectText, "#000000");
});

test("xp groups taskbar windows by app and tracks active state", () => {
    const entries = {
        foot: { id: "foot", name: "Foot", icon: "foot" },
        brave: { id: "brave-browser", name: "Brave", icon: "brave" }
    };
    const wins = [
        { appId: "foot", title: "shell 1", activated: false },
        { appId: "brave", title: "Igris docs", activated: false },
        { appId: "foot", title: "shell 2", activated: true }
    ];
    const groups = xp.groupTasks(wins, id => entries[id] || null);
    assert.strictEqual(groups.length, 2);
    assert.strictEqual(groups[0].count, 2);
    assert.strictEqual(groups[0].label, "Foot");
    assert.strictEqual(groups[0].active, true);
    assert.strictEqual(groups[1].count, 1);
    assert.strictEqual(groups[1].label, "Igris docs");
    assert.strictEqual(groups[1].active, false);
});

test("xp start separates pinned and frequent apps without duplicates", () => {
    const sample = [
        { id: "a", name: "Alpha" },
        { id: "b", name: "Bravo" },
        { id: "c", name: "Charlie" },
        { id: "d", name: "Delta" }
    ];
    const out = xp.frequentApps(sample, { d: 9, b: 2 }, ["a", "c"], 2, 4);
    assert.deepStrictEqual(out.pinned.map(x => x.id), ["a", "c"]);
    assert.deepStrictEqual(out.recent.map(x => x.id), ["d", "b"]);
});

test("xp All Programs groups apps into classic folders and omits empty ones", () => {
    const sample = [
        { id: "foot", name: "Foot", categories: ["System", "TerminalEmulator"] },
        { id: "brave", name: "Brave", categories: ["Network", "WebBrowser"] },
        { id: "calc", name: "Calculator", categories: ["Utility", "Calculator"] },
        { id: "custom", name: "Custom Tool", categories: [] }
    ];
    const tree = xp.categorizeApps(sample);
    assert.deepStrictEqual(tree.folders.map(f => f.name), ["Accessories", "Internet", "System Tools"]);
    assert.strictEqual(tree.loose.length, 1);
    assert.strictEqual(tree.loose[0].id, "custom");
});

test("xp sway keybindings have no duplicates with base config and parse cleanly", () => {
    const base = fs.readFileSync(path.join(__dirname, "..", "config", "sway", "config"), "utf8");
    const xpKeys = fs.readFileSync(path.join(__dirname, "..", "config", "sway", "keys", "xp"), "utf8");
    const extract = text => {
        const out = [];
        let depth = 0;
        for (const raw of text.split("\n")) {
            const line = raw.trim();
            if (line.endsWith("{")) depth++;
            if (line === "}") depth = Math.max(0, depth - 1);
            if (depth > 0) continue;
            const m = line.match(/^bindsym\s+(?:--\S+\s+)*(\S+)\s+/);
            if (m) out.push(m[1]);
        }
        return out;
    };
    const baseSet = new Set(extract(base));
    const xpBinds = extract(xpKeys);
    const dupes = xpBinds.filter(k => baseSet.has(k));
    assert.deepStrictEqual(dupes, []);
    assert.strictEqual(new Set(xpBinds).size, xpBinds.length);
    const parsed = keys.parse(base + "\n" + xpKeys);
    assert.ok(parsed.some(b => b.text === "Run dialog"));
    assert.ok(parsed.some(b => b.text === "Task Manager"));
    assert.ok(parsed.some(b => b.text === "Keyboard shortcuts"));
});

process.exit(failed ? 1 : 0);
