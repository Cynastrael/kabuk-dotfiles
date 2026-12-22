pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property real cpu: 0
    property real ram: 0
    property var last: null

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const t = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number)
            const now = { idle: t[3] + t[4], total: t.reduce((a, b) => a + b, 0) }
            if (root.last && now.total > root.last.total)
                root.cpu = 1 - (now.idle - root.last.idle) / (now.total - root.last.total)
            root.last = now
        }
    }
    FileView {
        id: mem
        path: "/proc/meminfo"
        onLoaded: {
            const get = k => Number(text().match(new RegExp(k + ":\\s+(\\d+)"))[1])
            root.ram = 1 - get("MemAvailable") / get("MemTotal")
        }
    }
    Timer { interval: 2000; running: true; repeat: true; onTriggered: { stat.reload(); mem.reload() } }
}
