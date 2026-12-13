pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string layout: "…"
    property var names: []
    property int users: 0
    readonly property string short: {
        const known = { Turkish: "TR", English: "EN", German: "DE", French: "FR", Russian: "RU", Spanish: "ES", Italian: "IT", Arabic: "AR", Azerbaijani: "AZ" };
        const word = layout.split(/[ (]/)[0];
        return known[word] ?? word.slice(0, 2).toUpperCase();
    }

    readonly property bool known: layout !== "Unknown" && layout !== "…"
    readonly property string language: {
        const codes = { Turkish: "TUR", English: "ENG", German: "DEU", French: "FRA", Russian: "RUS", Spanish: "SPA", Italian: "ITA", Arabic: "ARA", Azerbaijani: "AZE", Portuguese: "POR", Polish: "POL", Ukrainian: "UKR", Dutch: "NLD", Greek: "ELL", Japanese: "JPN", Korean: "KOR", Chinese: "ZHO" };
        const word = layout.split(/[ (]/)[0];
        return codes[word] ?? word.slice(0, 3).toUpperCase();
    }
    readonly property string region: {
        const inside = layout.match(/\(([^)]+)\)/);
        return inside && inside[1].length <= 3 ? inside[1].toUpperCase() : short;
    }

    function refresh() {
        query.running = true;
    }

    function use(index) {
        Quickshell.execDetached(["swaymsg", "input type:keyboard xkb_switch_layout " + index]);
        later.restart();
    }

    function next() {
        Quickshell.execDetached(["swaymsg", "input type:keyboard xkb_switch_layout next"]);
        later.restart();
    }

    Timer {
        id: later

        interval: 200
        onTriggered: root.refresh()
    }

    Process {
        id: query

        command: ["swaymsg", "-r", "-t", "get_inputs"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const board = JSON.parse(text).find(i => i.type === "keyboard" && i.xkb_active_layout_name);
                    root.layout = board ? board.xkb_active_layout_name : "Unknown";
                    root.names = board?.xkb_layout_names ?? [];
                } catch (e) {
                    root.layout = "Unknown";
                }
            }
        }
    }

    Process {
        running: root.users > 0
        command: ["swaymsg", "-m", "-t", "subscribe", "[\"input\"]"]
        stdout: SplitParser {
            onRead: line => {
                if (line.indexOf("xkb_layout") >= 0 || line.indexOf("xkb_keymap") >= 0)
                    root.refresh();
            }
        }
        onRunningChanged: if (running)
            root.refresh()
    }
}
