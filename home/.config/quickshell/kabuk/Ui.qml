pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Shared state of the quick toggles
Singleton {
    id: root
    property bool caffeine: false   // Bar.qml keeps the screen awake while true
    property bool powerOpen: false
    property bool dnd: false
    property bool nightLight: false

    function setDnd(on) { dnd = on }    // used by Notifs.qml
    function setNightLight(on) {
        nightLight = on
        Quickshell.execDetached(["noctalia", "msg", "config-set", "nightlight.force", on ? "true" : "false"])
    }
    function refresh() { nightGet.running = true }

    Process {
        id: nightGet
        running: true
        command: ["noctalia", "msg", "config-get", "nightlight.force"]
        stdout: StdioCollector { onStreamFinished: root.nightLight = text.trim() === "true" }
    }
}
