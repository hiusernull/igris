pragma Singleton

import QtQuick
import Quickshell
import qs.theme
import "../lib/winicons.js" as Icons

Singleton {
    function asset(name) {
        return name ? Qt.resolvedUrl("../assets/windows/" + name + ".svg") : "";
    }

    function section(key) {
        return asset(Icons.section(key));
    }

    function file(name) {
        return asset(Icons.file(name));
    }

    function app(entry, id = "") {
        const image = Theme.fluent ? Icons.application(entry?.id || id) : "";
        return image ? asset(image) : Quickshell.iconPath(entry?.icon || id, "application-x-executable");
    }

    function result(item) {
        if (!item)
            return "";
        switch (item.kind) {
        case "app": return app(item.entry);
        case "file": return file(item.name);
        case "folder": return asset("directory");
        case "setting": return section(item.key) || asset("settings");
        default: return "";
        }
    }
}
