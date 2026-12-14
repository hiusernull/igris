pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import qs.services
import "../../lib/macpages.js" as Pages

Singleton {
    id: root

    readonly property var catalog: Pages.catalog(Search.pages, Search.options)
    property string minimized: ""

    function results(text) {
        return Pages.search(catalog, text);
    }

    function route(path) {
        return Pages.resolve(path);
    }

    property string heading: ""
    property var choices: []
    property bool fromDock: false
    property real anchor: 0
    property string monitor: ""
    property alias favorites: data.favorites
    property alias magnify: data.magnify
    property alias liquid: data.liquid
    property alias showDock: data.showDock
    readonly property bool recording: Record.active || Audio.sharing
    readonly property string activity: recording ? (Record.active ? "Screen recording" : "Screen sharing") : Audio.listening ? "Microphone in use" : ""

    property string recentActivity: ""
    readonly property string notice: activity || (recentActivity ? recentActivity + " recently" : "")

    onActivityChanged: {
        if (activity) {
            forget.stop();
            recentActivity = recording ? activity : "Microphone";
        } else if (recentActivity) {
            forget.restart();
        }
    }

    Timer {
        id: forget
        interval: 15000
        onTriggered: root.recentActivity = ""
    }

    FileView {
        id: file

        path: Settings.dir + "/macos.json"
        printErrors: false
        atomicWrites: true
        watchChanges: true
        onFileChanged: reload()
        onAdapterUpdated: writeAdapter()

        JsonAdapter {
            id: data

            property list<string> favorites: ["brave-browser", "firefox", "org.telegram.desktop", "mpv", "imv", "org.neovim.nvim", "foot", "btop"]
            property bool magnify: true
            property bool liquid: false
            property bool showDock: true
        }
    }

    function menu(name, rows, item, screen, dock = false) {
        heading = name;
        choices = rows.filter(row => row);
        fromDock = dock;
        anchor = item.mapToItem(null, dock ? item.width / 2 : 0, 0).x;
        monitor = screen.name;
        Panels.open = "macmenu";
    }

    function reveal(path) {
        Quickshell.execDetached(["xdg-open", path]);
    }

    function backdrop(name = "coast") {
        const url = Qt.resolvedUrl("../../assets/" + name + ".jpg").toString();
        const path = url.startsWith("file:") ? decodeURIComponent(url.slice(7)) : Settings.home + "/.config/quickshell/igris/assets/" + name + ".jpg";
        Quickshell.execDetached(["igris", "wall", path]);
    }
}
