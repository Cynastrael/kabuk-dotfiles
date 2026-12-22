pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Live audio spectrum of everything the PC plays (needs the "cava" package)
Singleton {
    id: root
    readonly property int bars: 80
    property var values: Array(bars).fill(0)   // each 0..1
    readonly property bool active: values.some(v => v > 0.01)

    Process {
        id: proc
        running: true
        command: ["sh", "-c", 'command -v cava >/dev/null && exec cava -p "$1"', "sh", Quickshell.shellPath("cava.conf")]
        stdout: SplitParser {
            onRead: line => {
                const v = line.split(";").slice(0, root.bars).map(x => Math.min(1, Number(x) / 1000))
                if (v.length === root.bars) root.values = v
            }
        }
        onExited: { root.values = Array(root.bars).fill(0); retry.start() }
    }
    // Retries, so it comes alive by itself once cava is installed
    Timer { id: retry; interval: 5000; onTriggered: proc.running = true }
}
