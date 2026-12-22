pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications

// Notification server. "history" stays until cleared, "popups" are on screen now
Singleton {
    id: root
    readonly property var history: [...server.trackedNotifications.values].reverse()
    property var popups: []
    property var times: ({})    // id -> arrival time

    function hide(n) {
        if (!popups.includes(n)) return
        popups = popups.filter(p => p !== n)
        if (n.transient) n.expire()
    }
    function clear() { for (const n of [...server.trackedNotifications.values]) n.dismiss() }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        actionsSupported: true
        imageSupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true
            if (n.lastGeneration) return
            root.times[n.id] = new Date()
            n.closed.connect(() => { root.popups = root.popups.filter(p => p !== n) })
            if (!Ui.dnd || n.urgency === NotificationUrgency.Critical)
                root.popups = [n, ...root.popups.filter(p => p !== n)].slice(0, 5)
            const all = trackedNotifications.values
            if (all.length > 50) all[0].dismiss()
        }
    }
}
