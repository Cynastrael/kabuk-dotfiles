pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Apps pinned to the taskbar + which windows belong to which app
Singleton {
    id: root
    readonly property var pinned: s.pinned

    function has(id) { return pinned.includes(id) }
    function save(list) { s.pinned = list; file.writeAdapter() }
    function toggle(id) { save(has(id) ? pinned.filter(p => p !== id) : [...pinned, id]) }
    function move(id, by) {
        const l = [...pinned], i = l.indexOf(id), j = i + by
        if (i < 0 || j < 0 || j >= l.length) return
        l.splice(i, 1); l.splice(j, 0, id)
        save(l)
    }

    function entry(id) { DesktopEntries.applications.values; return DesktopEntries.byId(id) }
    function keyOf(top) { return DesktopEntries.heuristicLookup(top.appId)?.id ?? top.appId }
    function windows(id) { return ToplevelManager.toplevels.values.filter(t => keyOf(t) === id) }
    readonly property var running: {
        DesktopEntries.applications.values
        return [...new Set(ToplevelManager.toplevels.values.filter(t => t.appId).map(keyOf))]
    }

    function launch(app) {
        if (app) Quickshell.execDetached(["uwsm", "app", "--"].concat(app.runInTerminal ? ["kitty", "-e"] : [], app.command))
    }
    // Click: open it, focus it, or go to its next window
    function use(id) {
        const w = windows(id)
        if (!w.length) return launch(entry(id))
        const i = w.findIndex(t => t.activated)
        w[(i + 1) % w.length].activate()
    }

    FileView {
        id: file
        path: (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/kabuk/taskbar.json"
        watchChanges: true
        onFileChanged: reload()
        JsonAdapter {
            id: s
            property var pinned: ["firefox", "org.kde.dolphin", "kitty", "org.gnome.TextEditor"]
        }
    }
}
