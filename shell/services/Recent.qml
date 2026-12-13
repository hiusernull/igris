pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property var files: []

    function refresh() {
        scan.running = true;
    }

    function ago(ms) {
        const minutes = Math.max(0, Math.round((Date.now() - ms) / 60000));
        if (minutes < 1)
            return "Just now";
        if (minutes < 60)
            return minutes + "m ago";
        if (minutes < 1440)
            return Math.round(minutes / 60) + "h ago";
        return Math.round(minutes / 1440) + "d ago";
    }

    Process {
        id: scan

        command: ["sh", "-c", "cd \"$HOME\" && find Downloads Documents Desktop Pictures/Screenshots Videos/Recordings -maxdepth 1 -type f ! -name '.*' -printf '%T@\\t%p\\n' 2>/dev/null | sort -rn | head -8"]
        stdout: StdioCollector {
            onStreamFinished: root.files = text.split("\n").filter(l => l.includes("\t")).map(l => {
                const [time, path] = l.split("\t");
                return {
                    path: Quickshell.env("HOME") + "/" + path,
                    name: path.split("/").pop(),
                    at: Number(time) * 1000
                };
            })
        }
    }
}
