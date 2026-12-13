pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property int users: 0
    property int watchers: 0
    property real cpu: 0
    property real memory: 0
    property real memoryUsed: 0
    property real memoryTotal: 0
    property real temperature: 0

    property var last: [0, 0]
    property var cpuHistory: []
    property var memoryHistory: []
    property var temperatureHistory: []

    function push(list, value) {
        return list.concat([value]).slice(-40);
    }

    Timer {
        interval: root.watchers > 0 ? 2000 : 5000
        running: root.users > 0
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            stat.reload();
            meminfo.reload();
            thermal.reload();
        }
    }

    FileView {
        id: stat

        path: "/proc/stat"
        onLoaded: {
            const fields = text().split("\n", 1)[0].trim().split(/\s+/).slice(1).map(Number);
            const idle = fields[3] + (fields[4] || 0);
            const total = fields.reduce((a, b) => a + b, 0);
            const dt = total - root.last[0];
            if (root.last[0] > 0 && dt > 0) {
                root.cpu = 1 - (idle - root.last[1]) / dt;
                root.cpuHistory = root.push(root.cpuHistory, root.cpu);
            }
            root.last = [total, idle];
        }
    }

    FileView {
        id: meminfo

        path: "/proc/meminfo"
        onLoaded: {
            const data = text();
            const read = key => parseInt((data.match(new RegExp(key + ":\\s+(\\d+)")) || [0, 0])[1]);
            const total = read("MemTotal");
            const available = read("MemAvailable");
            root.memoryTotal = total * 1024;
            root.memoryUsed = (total - available) * 1024;
            root.memory = total > 0 ? 1 - available / total : 0;
            root.memoryHistory = root.push(root.memoryHistory, root.memory);
        }
    }

    FileView {
        id: thermal

        path: "/sys/class/thermal/thermal_zone0/temp"
        printErrors: false
        onLoaded: {
            root.temperature = parseInt(text()) / 1000;
            root.temperatureHistory = root.push(root.temperatureHistory, root.temperature / 100);
        }
    }
}
