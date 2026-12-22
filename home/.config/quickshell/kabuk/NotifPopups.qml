import QtQuick
import Quickshell
import Quickshell.Wayland

// Popups sliding in from the top right
PanelWindow {
    id: root
    visible: Notifs.popups.length > 0 || linger.running
    anchors { top: true; right: true; bottom: true }
    implicitWidth: 420
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region { item: list }
    WlrLayershell.namespace: "kabuk-notifs"
    WlrLayershell.layer: WlrLayer.Overlay

    // Stay long enough for the slide-out
    Timer { id: linger; interval: 500 }
    Connections { target: Notifs; function onPopupsChanged() { linger.restart() } }

    ListView {
        id: list
        x: 0
        y: Theme.barHeight + Theme.margin * 2
        width: 420 - Theme.sideMargin
        height: Math.min(contentHeight, root.height - y - 20)
        interactive: false
        spacing: 10
        model: ScriptModel { values: Notifs.popups }
        delegate: NotifCard {
            required property var modelData
            notif: modelData
            popup: true
            width: list.width
        }
        add: Transition {
            NumberAnimation { property: "x"; from: 420; to: 0; duration: 380; easing.type: Easing.OutBack; easing.overshoot: 0.8 }
            NumberAnimation { property: "opacity"; from: 0; to: 1; duration: 200 }
        }
        remove: Transition {
            NumberAnimation { property: "x"; to: 420; duration: 260; easing.type: Easing.InCubic }
            NumberAnimation { property: "opacity"; to: 0; duration: 260 }
        }
        displaced: Transition {
            NumberAnimation { property: "y"; duration: 280; easing.type: Easing.OutCubic }
            NumberAnimation { properties: "x"; to: 0; duration: 200 }
            NumberAnimation { properties: "opacity"; to: 1; duration: 200 }
        }
    }
}
