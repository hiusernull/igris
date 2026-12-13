.pragma library

function parse(text) {
    const list = [];
    let group = "";
    for (const line of text.split("\n")) {
        if (line.startsWith("# group: ")) {
            group = line.slice(9).trim();
            continue;
        }
        if (group === "Component" || line.indexOf("; fully-qualified") < 0)
            continue;
        const note = line.slice(line.indexOf("# ") + 2);
        const space = note.indexOf(" ");
        const emoji = note.slice(0, space);
        const name = note.slice(note.indexOf(" ", space + 1) + 1).trim();
        if (name.indexOf("skin tone") >= 0)
            continue;
        list.push({ id: emoji, emoji, name, comment: group });
    }
    return list;
}
