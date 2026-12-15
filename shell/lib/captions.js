.pragma library

function visible(windows) {
    const shown = windows.filter(w => w.visible && !w.minimized);
    return shown.filter(w => {
        if (w.fullscreen || w.decoration < 18 || w.width < 76)
            return false;
        // Never draw through a floating dialog or over a fullscreen app.
        return !shown.some(other => other.id !== w.id && other.output === w.output &&
            (other.fullscreen || (other.floating && (!w.floating || !w.focused) &&
             other.x < w.x + w.width && other.x + other.width > w.x + w.width - 124 &&
             other.y - other.decoration < w.y && other.y + other.height > w.y - w.decoration)));
    });
}

function transition(before, after) {
    for (const w of after) {
        const old = before.find(item => item.id === w.id);
        if (old && old.minimized !== w.minimized) {
            const window = w.minimized ? old : w;
            if (window.visible)
                return { window, down: w.minimized };
        }
    }
    const opened = after.find(w => w.visible && !w.fullscreen && !before.some(old => old.id === w.id));
    if (opened)
        return {window: opened, down: false};
    const closed = before.find(w => w.visible && !w.fullscreen && !after.some(next => next.id === w.id));
    return closed ? {window: closed, down: true} : null;
}
