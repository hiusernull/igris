const assert = require("node:assert/strict");
const fs = require("node:fs");
const os = require("node:os");
const path = require("node:path");
const { spawnSync } = require("node:child_process");

const root = path.resolve(__dirname, "..");
const binary = path.resolve(process.argv[2] || path.join(root, "target/debug/igris"));
const home = fs.mkdtempSync(path.join(os.tmpdir(), "igris-profiles-"));
const state = path.join(home, "state", "igris");
const env = { HOME: home, PATH: home, XDG_STATE_HOME: path.dirname(state), IGRIS_ROOT: home };
const read = file => fs.readFileSync(path.join(state, file), "utf8");
const write = (file, text) => fs.writeFileSync(path.join(state, file), text);
function style(name, fail = false) {
    const result = spawnSync(binary, ["style", name], { env, encoding: "utf8", timeout: 8000 });
    if (result.error)
        throw result.error;
    assert.equal(result.status, fail ? 1 : 0, result.stderr);
    return result.stderr;
}

try {
    fs.mkdirSync(state, { recursive: true });
    fs.symlinkSync(path.join(root, "templates"), path.join(home, "templates"));
    const keys = path.join(home, "config/sway/keys");
    fs.cpSync(path.join(root, "config/sway/keys"), keys, { recursive: true });
    write("wallpaper", "/home/example/My wallpaper.jpg");
    for (const profile of ["windows", "macos", "gnome", "kde", "xp", "2000", "hyprland"]) {
        style(profile);
        const shortcuts = read("generated/keys");
        assert.match(shortcuts, /panel toggle launcher/);
        style("terminal");
        style("terminal");
        assert.equal(read("graphical"), profile);
        assert.equal(read("style"), "terminal");
        assert.doesNotMatch(read("generated/keys"), /\$qs|quickshell|\bMod1\+|^bindsym (Ctrl|Alt)\+/im);
        assert.match(read("generated/keys"), /\$mod\+Shift\+F12 exec \$igris style return/);
        assert.doesNotMatch(read("generated/sway"), /corner_radius|blur enable|shadows enable/);
        assert.match(read("generated/foot.ini"), /background=101215/);
        style("return");
        assert.equal(read("style"), profile);
        assert.equal(read("generated/keys"), shortcuts);
        assert.equal(JSON.parse(read("scheme.json")).style, profile);
        assert.equal(read("wallpaper"), "/home/example/My wallpaper.jpg");
    }
    write("locked", "1");
    assert.match(style("terminal", true), /unlock/);
    assert.equal(read("style"), "hyprland");
    write("locked", "0");
    const before = read("generated/sway");
    fs.unlinkSync(path.join(keys, "terminal"));
    assert.match(style("terminal", true), /bindings/);
    assert.equal(read("style"), "hyprland");
    assert.equal(read("generated/sway"), before);
    assert.equal(JSON.parse(read("scheme.json")).style, "hyprland");
    console.log("ok    seven graphical round trips, terminal isolation, lock guard and rollback");
} finally {
    fs.rmSync(home, { recursive: true, force: true });
}
