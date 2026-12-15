.pragma library

const names = {
    Mod4: "Super",
    Super_L: "Super",
    Mod1: "Alt",
    Return: "Enter",
    comma: ",",
    minus: "-",
    slash: "/",
    period: ".",
    space: "Space",
    Escape: "Esc",
    Print: "PrtSc",
    XF86AudioRaiseVolume: "Volume up",
    XF86AudioLowerVolume: "Volume down",
    XF86AudioMute: "Mute",
    XF86AudioMicMute: "Mic mute",
    XF86MonBrightnessUp: "Brightness up",
    XF86MonBrightnessDown: "Brightness down",
    XF86AudioPlay: "Play",
    XF86AudioNext: "Next",
    XF86AudioPrev: "Previous"
};

function key(combo) {
    return combo.split("+").map(k => names[k] ?? (k.length === 1 ? k.toUpperCase() : k)).join(" + ");
}

const labels = {
    "Lock lock": "Lock",
    "Notifications dnd": "Do not disturb",
    "Notifications clear": "Clear notifications",
    "Walls": "Wallpapers",
    "Keys": "Keyboard shortcuts",
    "Snap": "Snap layouts",
    "Taskview": "Task view",
    "Switcher next": "Switch windows",
    "Switcher prev": "Switch windows backwards",
    "Pick": "Pick a color",
    "Foot": "Terminal",
    "Workspace back_and_forth": "Previous workspace",
    "Workspace next_on_output": "Next workspace on output",
    "Workspace prev_on_output": "Previous workspace on output",
    "Splith": "Split horizontally",
    "Splitv": "Split vertically",
    "Layout stacking": "Stacked layout",
    "Layout tabbed": "Tabbed layout",
    "Layout toggle split": "Toggle split layout",
    "Border toggle": "Cycle window title bar and borders",
    "Floating toggle": "Toggle floating",
    "Focus mode_toggle": "Focus tiling or floating",
    "Move scratchpad": "Send to scratchpad",
    "Scratchpad show": "Show scratchpad",
    "Mode \"resize\"": "Resize mode",
    "Audio up": "Volume up",
    "Audio down": "Volume down",
    "Audio mute": "Mute",
    "Audio mic": "Mute microphone",
    "Media toggle": "Play or pause",
    "Media next": "Next track",
    "Media previous": "Previous track",
    "Shot region": "Screenshot a region",
    "Shot window": "Screenshot a window",
    "Shot screen": "Screenshot the output",
    "Seek": "Search",
    "Quit": "Close panel or window",
    "Lunafind": "Search",
    "Lunapanel": "Control Panel",
    "Lunaabout": "System Properties",
    "Run": "Run dialog",
    "Runner": "KRunner",
    "Dashboard": "Quick settings",
    "Center": "Notifications and calendar",
    "Winx": "Quick Link menu",
    "Record region": "Record a region",
    "Wallpaper random": "Random wallpaper",
    "Taskmgr": "Task Manager",
    "Desktop show": "Show desktop",
    "Window minimize": "Minimize window",
    "Window maximize": "Maximize or restore window",
    "Window resize": "Free resize · Super + right drag",
    "Window restore": "Restore last minimized window",
    "Windows startMinimized": "Toggle opening apps minimized",
    "Desktop minimize": "Minimize all windows",
    "Desktop restore": "Restore minimized windows",
    "Desktop quit": "Close window or shut down",
    "Xdg-open": "Open personal folder"
};

function words(text) {
    const s = text.trim();
    const t = s.charAt(0).toUpperCase() + s.slice(1);
    return labels[t] ?? t;
}

function describe(cmd) {
    cmd = cmd.replace(/^exec env QT_QPA_PLATFORMTHEME=\S+ /, "exec ");
    let m = cmd.match(/^exec qs -c igris ipc call (\S+) (\S+)(?: (\S+))?/);
    if (m) {
        if (m[1] === "panel" && m[2] === "search")
            return { group: "Shell", text: m[3] === "." ? "Emoji" : "Search" };
        if (m[1] === "panel")
            return { group: "Shell", text: words(m[3] ?? m[2]) };
        return { group: "Shell", text: words(m[1] + " " + m[2]) };
    }
    m = cmd.match(/^exec (?:\S*\/)?igris (.+)$/);
    if (m)
        return { group: /^(window|desktop) /.test(m[1]) ? "Windows" : "Theme", text: words(m[1].replace(/^wall /, "wallpaper ").replace(/^mode$/, "dark or light")) };
    m = cmd.match(/^(move container to )?workspace number \d+$/);
    if (m)
        return { group: "Workspaces", text: m[1] ? "Move window to workspace" : "Go to workspace" };
    m = cmd.match(/^(focus|move) (left|right|up|down)$/);
    if (m)
        return { group: "Windows", text: words(m[1]) + " " + m[2] };
    if (cmd === "kill")
        return { group: "Windows", text: "Close window" };
    if (cmd === "reload")
        return { group: "Sway", text: "Reload configuration" };
    if (cmd === "exec sh -c 'footclient || foot'" || cmd === "exec footclient")
        return { group: "Apps", text: "Terminal" };
    if (cmd === 'exec xdg-open "$HOME"' || cmd === "exec xdg-open $HOME")
        return { group: "Apps", text: "Home folder" };
    if (cmd === 'exec xdg-open "$HOME/Downloads"')
        return { group: "Apps", text: "Downloads" };
    m = cmd.match(/^exec (\S+)/);
    if (m)
        return { group: "Apps", text: words(m[1]) };
    return { group: "Sway", text: words(cmd) };
}

function collapse(combos) {
    const digits = combos.filter(c => /\+\d$/.test(c));
    if (digits.length >= 5) {
        const base = digits[0].replace(/\d$/, "");
        if (digits.every(c => c.startsWith(base)))
            return [key(base + "0") .replace(/0$/, "1…0")].concat(combos.filter(c => !digits.includes(c)).map(key));
    }
    return combos.map(key);
}

function parse(text) {
    const vars = {};
    const groups = {};
    const order = [];
    let depth = 0;
    for (const raw of text.split("\n")) {
        const line = raw.trim();
        if (line.endsWith("{"))
            depth++;
        if (line === "}")
            depth = Math.max(0, depth - 1);
        if (depth > 0)
            continue;
        let m = line.match(/^set (\$\S+) (.+)$/);
        if (m) {
            vars[m[1]] = m[2];
            continue;
        }
        m = line.match(/^bindsym\s+(?:--\S+\s+)*(\S+)\s+(.+)$/);
        if (!m)
            continue;
        const expand = s => s.replace(/\$\w+/g, v => vars[v] ?? v);
        const combo = expand(m[1]);
        const what = describe(expand(m[2]));
        const id = what.group + "\t" + what.text;
        if (!groups[id]) {
            groups[id] = { group: what.group, text: what.text, combos: [] };
            order.push(id);
        }
        groups[id].combos.push(combo);
    }
    return order.map(id => ({
        group: groups[id].group,
        text: groups[id].text,
        keys: collapse(groups[id].combos).slice(0, 3).join("  ·  ")
    }));
}
