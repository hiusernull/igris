.pragma library

function visible(windows) {
    const shown = windows.filter(w => w.visible && !w.minimized);
    return shown.filter(w => {
        const edge = w.decoration < 18;
        if (w.fullscreen || w.width < 76 || (edge && (!w.focused || w.height < 34)))
            return false;
        const right = w.x + (edge ? (w.width + 124) / 2 : w.width);
        const top = edge ? w.y : w.y - w.decoration;
        const bottom = edge ? top + 34 : w.y;
        // Never draw through a floating dialog or over a fullscreen app.
        return !shown.some(other => other.id !== w.id && other.output === w.output &&
            (other.fullscreen || (other.floating && (!w.floating || !w.focused) &&
             other.x < right && other.x + other.width > right - 124 &&
             other.y - other.decoration < bottom && other.y + other.height > top)));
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
