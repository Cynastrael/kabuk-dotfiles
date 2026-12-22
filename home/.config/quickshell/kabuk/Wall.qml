pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Current wallpaper and the list for the picker
Singleton {
    id: root
    readonly property string path: s.path
    readonly property string live: s.live          // video file, or ""
    readonly property bool topBright: s.topLight > 140
    readonly property bool clockBright: s.clockLight > 140
    property var list: []                          // [{path, thumb, kind}]
    property bool loading: lister.running
    property string scheme: "wallpaper"            // "wallpaper" or a fixed palette name

    function load() { lister.running = true; schemeGet.running = true }
    function apply(file) { Quickshell.execDetached([Quickshell.shellPath("wall.sh"), "apply", file]) }
    function setScheme(name) {
        scheme = name
        Quickshell.execDetached(["noctalia", "msg", "color-scheme-set"].concat(name === "wallpaper" ? ["wallpaper", "m3-tonal-spot"] : ["builtin", name]))
    }

    FileView {
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/kabuk/wallpaper.json"
        watchChanges: true
        onFileChanged: reload()
        JsonAdapter {
            id: s
            property string path: ""
            property string live: ""
            property int topLight: 0
            property int clockLight: 0
        }
    }
    Process {
        id: lister
        command: [Quickshell.shellPath("wall.sh"), "list"]
        stdout: StdioCollector {
            onStreamFinished: root.list = text.split("\n").filter(l => l).map(l => {
                const [path, thumb, kind] = l.split("\t")
                return { path, thumb, kind }
            })
        }
    }
    Process {
        id: schemeGet
        command: ["noctalia", "msg", "color-scheme-get"]
        stdout: StdioCollector { onStreamFinished: { const m = text.trim().match(/^(\S+)\s+(.*)$/); if (m) root.scheme = m[1] === "wallpaper" ? "wallpaper" : m[2] } }
    }
}
