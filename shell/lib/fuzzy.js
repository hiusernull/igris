.pragma library

function score(query, text, exact) {
    if (!text)
        return 0;
    const q = query.toLowerCase();
    const t = text.toLowerCase();
    if (t === q)
        return 1000;
    if (t.startsWith(q))
        return 800 - t.length;
    const word = t.indexOf(" " + q);
    if (word >= 0)
        return 600 - word;
    const sub = t.indexOf(q);
    if (sub >= 0)
        return 400 - sub;
    if (exact)
        return 0;
    let i = 0;
    let run = 0;
    let total = 0;
    for (let j = 0; j < t.length && i < q.length; j++) {
        if (t[j] === q[i]) {
            i++;
            run++;
            total += run * 2;
        } else {
            run = 0;
        }
    }
    return i === q.length ? total : 0;
}

function rank(query, entries, limit, counts) {
    const q = query.trim();
    const used = entry => counts?.[entry.id] ?? 0;
    if (!q && !counts)
        return entries.slice(0, limit);
    if (!q)
        return entries.slice().sort((a, b) => used(b) - used(a) || a.name.localeCompare(b.name)).slice(0, limit);
    const scored = [];
    for (const entry of entries) {
        const s = Math.max(score(q, entry.name) * 1.5, score(q, entry.genericName), score(q, String(entry.keywords ?? ""), true) * 0.8, score(q, entry.comment, true) * 0.4);
        if (s > 0)
            scored.push({
                entry,
                s: s + Math.log2(1 + used(entry)) * 40
            });
    }
    scored.sort((a, b) => b.s - a.s);
    return scored.slice(0, limit).map(x => x.entry);
}

function calc(text) {
    const expr = text.trim();
    if (!/^[\d\s+\-*/().%^]+$/.test(expr) || !/\d/.test(expr) || !/[+\-*/%^]/.test(expr))
        return null;
    try {
        const value = Function("return (" + expr.replace(/\^/g, "**") + ")")();
        return Number.isFinite(value) ? String(Math.round(value * 1e10) / 1e10) : null;
    } catch (e) {
        return null;
    }
}
