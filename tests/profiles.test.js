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
    fs.symlinkSync(path.join(root, "shell"), path.join(home, "shell"));
    const keys = path.join(home, "config/sway/keys");
    fs.cpSync(path.join(root, "config/sway/keys"), keys, { recursive: true });
    write("wallpaper", "/home/example/My wallpaper.jpg");
    style("windows");
    assert.doesNotMatch(read("generated/sway"), /corner_radius|shadows|blur enable/);
    fs.writeFileSync(path.join(home, "sway"), '#!/bin/sh\necho "swayfx 0.6.1"\n', { mode: 0o755 });
    for (const profile of ["windows", "macos", "gnome", "kde", "xp", "2000", "hyprland"]) {
        style(profile);
        const sway = read("generated/sway");
        for (const kind of ["default_border", "default_floating_border"]) {
            const rules = sway.split("\n").filter(line => line.startsWith(kind + " "));
            assert.match(rules.at(-1), / pixel [1-3]$/, profile + " " + kind);
        }
        assert.doesNotMatch(sway, /shadows(?:_on_csd)? enable|shadow_blur_radius/);
        if (profile === "2000") {
            assert.doesNotMatch(sway, /corner_radius|shadows|blur enable/);
        } else {
            assert.match(sway, /^shadows disable$/m);
            assert.match(sway, /^shadows_on_csd disable$/m);
            assert.match(sway, /^corner_radius \d+$/m);
            for (const menu of ["launcher", "winx", "jump", "tray"])
                assert.ok(sway.includes(`"igris-${menu}" "blur enable; blur_ignore_transparent enable; shadows disable"`));
        }
        assert.doesNotMatch(read("generated/gtk.css"), /box-shadow: (?!none|inset|0 0 0 )/);
        const gtk = read("generated/gtk-settings.ini");
        const qt = read("generated/qt6ct.conf");
        const classic = profile === "2000";
        const icons = profile === "gnome" ? "Adwaita" : `Igris-${profile}-${classic ? "light" : "dark"}`;
        if (profile !== "gnome") {
            const base = path.join(home, ".local/share/icons", icons);
            assert.match(fs.readFileSync(path.join(base, "index.theme"), "utf8"), /Inherits=Papirus-.*Adwaita,hicolor/);
            for (const icon of ["folder", "folder-documents", "go-up", "user-home"])
                assert.match(fs.readFileSync(path.join(base, "scalable", icon + ".svg"), "utf8"), /<svg /);
        }
        assert.ok(gtk.includes("gtk-icon-theme-name=" + icons));
        assert.ok(gtk.includes("gtk-application-prefer-dark-theme=" + !classic));
        assert.ok(qt.includes("icon_theme=" + icons));
        assert.ok(qt.includes("stylesheets=" + path.join(state, "generated/qt.qss")));
        assert.match(read("generated/qt.qss"), /Fm--PlacesView/);
        assert.match(read("generated/gtk.css"), /treeview.view:selected/);
        for (const file of ["gtk.css", "gtk-settings.ini", "qt.qss", "qt6ct.conf", "qt6ct-colors.conf"])
            assert.doesNotMatch(read("generated/" + file), /\{\{/);
        if (classic)
            assert.match(read("generated/qt6ct-colors.conf"), /active_colors=#000000, #d4d0c8/);
        const shortcuts = read("generated/keys");
        assert.match(shortcuts, /exec \$qt xdg-open "\$HOME"/);
        assert.match(shortcuts, /panel toggle launcher/);
        assert.match(shortcuts, /^bindsym --no-repeat \$mod\+Shift\+u exec \$qs lock lock$/m);
        style("terminal");
        style("terminal");
        assert.equal(read("graphical"), profile);
        assert.equal(read("style"), "terminal");
        assert.doesNotMatch(read("generated/keys"), /\$qs|quickshell|\bMod1\+|^bindsym (Ctrl|Alt)\+/im);
        assert.match(read("generated/keys"), /^bindsym --no-repeat \$mod\+Shift\+u exec \$igris terminal lock$/m);
        assert.match(read("generated/keys"), /\$mod\+Shift\+F12 exec \$igris style return/);
        assert.doesNotMatch(read("generated/sway"), /corner_radius|blur enable|shadows/);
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
    console.log("ok    shadow-free SwayFX profiles, seven graphical round trips, terminal isolation, lock guard and rollback");
} finally {
    fs.rmSync(home, { recursive: true, force: true });
}
