import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// Lock, sleep, log out, restart, shut down. The last three need a second press
PanelWindow {
    id: root
    readonly property bool open: Ui.powerOpen
    property int current: 0
    property int armed: -1    // waiting for the second press
    readonly property var actions: [
        { icon: "lock", name: "Lock", key: "L", cmd: "lock", confirm: false },
        { icon: "bedtime", name: "Sleep", key: "S", cmd: "lock-and-suspend", confirm: false },
        { icon: "logout", name: "Log out", key: "O", cmd: "logout", confirm: true },
        { icon: "restart_alt", name: "Restart", key: "R", cmd: "reboot", confirm: true },
        { icon: "power_settings_new", name: "Shut down", key: "P", cmd: "shutdown", confirm: true }
    ]
    function run(cmd) { Quickshell.execDetached(["noctalia", "msg", "session", cmd]) }
    function press(i) {
        current = i
        const a = actions[i]
        if (a.confirm && armed !== i) { armed = i; disarm.restart(); return }
        Ui.powerOpen = false
        run(a.cmd)
    }
    function move(d) { armed = -1; current = (current + d + actions.length) % actions.length }
    onOpenChanged: { armed = -1; if (open) { current = 0; uptime.reload(); keys.forceActiveFocus() } }
    Timer { id: disarm; interval: 3000; onTriggered: root.armed = -1 }

    visible: open || stage.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "kabuk-power"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    FileView { id: uptime; path: "/proc/uptime" }
    readonly property string upText: {
        const m = Math.floor(Number(uptime.text().split(" ")[0] || 0) / 60), h = Math.floor(m / 60)
        return "Up " + (h ? h + " h " : "") + (m % 60) + " min"
    }

    // Whole screen goes dark and blurred
    Rectangle { anchors.fill: parent; color: Qt.alpha(Theme.surface, 0.5); opacity: stage.opacity }
    MouseArea { anchors.fill: parent; onClicked: Ui.powerOpen = false }
    Item {
        id: keys
        focus: true
        Keys.onPressed: e => {
            e.accepted = true
            if (e.isAutoRepeat) return    // holding a key must not confirm
            if (e.key === Qt.Key_Escape) { if (root.armed >= 0) root.armed = -1; else Ui.powerOpen = false }
            else if (e.key === Qt.Key_Left) root.move(-1)
            else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) root.move(1)
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) root.press(root.current)
            else {
                const i = root.actions.findIndex(a => a.key === e.text.toUpperCase())
                if (i >= 0) root.press(i)
            }
        }
    }

    Column {
        id: stage
        anchors.centerIn: parent
        spacing: 44
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.9
        Behavior on opacity { NumberAnimation { duration: 220 } }
        Behavior on scale { NumberAnimation { duration: 340; easing.type: Easing.OutBack } }

        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 4
            SystemClock { id: clock; precision: SystemClock.Minutes }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDateTime(clock.date, "HH:mm"); font { pixelSize: 96; weight: Font.Black } color: Theme.primary }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Leaving already?"; font { pixelSize: 24; weight: Font.DemiBold } }
            Label { anchors.horizontalCenter: parent.horizontalCenter; text: root.upText; color: Theme.textDim }
        }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 20
            Repeater {
                model: root.actions
                Rectangle {
                    id: tile
                    required property var modelData
                    required property int index
                    readonly property bool on: root.current === index
                    readonly property bool hot: root.armed === index
                    readonly property color ink: hot ? Theme.surface : on ? Theme.primaryText : Theme.text
                    width: 168; height: 190
                    radius: on ? 34 : 54
                    color: hot ? Theme.error : on ? Theme.primary : Qt.alpha(Theme.surface, 0.72)
                    border { width: 1; color: Qt.alpha(modelData.cmd === "shutdown" ? Theme.error : Theme.primary, 0.4) }
                    scale: area.pressed ? 0.95 : on ? 1.06 : 1
                    Behavior on radius { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    Behavior on color { ColorAnimation { duration: 180 } }
                    Behavior on scale { NumberAnimation { duration: 240; easing.type: Easing.OutBack } }

                    Column {
                        anchors.centerIn: parent
                        spacing: 12
                        Icon { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData.icon; size: 60; color: tile.ink; style: Text.Normal }
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: tile.hot ? "Press again" : tile.modelData.name; font { pixelSize: 17; weight: Font.Bold } color: tile.ink; style: Text.Normal }
                        Label { anchors.horizontalCenter: parent.horizontalCenter; text: tile.modelData.key; font.pixelSize: 12; color: tile.ink; opacity: 0.6; style: Text.Normal }
                    }
                    // Time left to confirm
                    Rectangle {
                        anchors { bottom: parent.bottom; bottomMargin: 14; horizontalCenter: parent.horizontalCenter }
                        height: 4; radius: 2; color: tile.ink
                        visible: tile.hot
                        width: 0
                        NumberAnimation on width { running: tile.hot; from: 100; to: 0; duration: disarm.interval }
                    }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onPositionChanged: if (!tile.on) { root.armed = -1; root.current = tile.index }
                        onClicked: root.press(tile.index)
                    }
                }
            }
        }
        Label { anchors.horizontalCenter: parent.horizontalCenter; text: "Arrows and Enter, or the letter on each button  ·  Esc to cancel"; color: Theme.textDim; font.pixelSize: 13 }
    }
}
