import QtQuick
import Quickshell
import Quickshell.Wayland

// Right click menu of a taskbar icon
PanelWindow {
    id: root
    property bool open: false
    property string app: ""
    property real at: 0
    function show(id, x) { app = id; at = x; open = true }
    readonly property var entry: app ? Pins.entry(app) : null
    readonly property var wins: app ? Pins.windows(app) : []
    readonly property bool pinned: Pins.has(app)
    readonly property int place: Pins.pinned.indexOf(app)
    readonly property var rows: [
        ...wins.slice(0, 6).map(w => ({ icon: "select_window", text: w.title || "Window", run: () => w.activate() })),
        ...(entry ? [{ icon: "add", text: wins.length ? "New window" : "Open", run: () => Pins.launch(entry) }] : []),
        ...(place > 0 ? [{ icon: "arrow_back", text: "Move left", stay: true, run: () => Pins.move(app, -1) }] : []),
        ...(pinned && place < Pins.pinned.length - 1 ? [{ icon: "arrow_forward", text: "Move right", stay: true, run: () => Pins.move(app, 1) }] : []),
        ...(entry || pinned ? [{ icon: pinned ? "keep_off" : "keep", text: pinned ? "Unpin from taskbar" : "Pin to taskbar", run: () => Pins.toggle(app) }] : []),
        ...(wins.length ? [{ icon: "close", text: wins.length > 1 ? "Close all windows" : "Close window", bad: true, run: () => { for (const w of wins) w.close() } }] : [])
    ]

    visible: open || card.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "kabuk-taskbarmenu"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea { anchors.fill: parent; acceptedButtons: Qt.AllButtons; onPressed: root.open = false }
    Item { focus: true; Keys.onEscapePressed: root.open = false }

    Rectangle {
        id: card
        width: 260
        height: col.implicitHeight + 16
        x: Math.max(12, Math.min(root.width - width - 12, root.at - width / 2))
        y: root.height - height - 92 + (root.open ? 0 : 16)
        radius: 22
        color: Qt.alpha(Theme.surface, 0.72)
        border { width: 1; color: Qt.rgba(1, 1, 1, 0.22) }
        opacity: root.open ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 140 } }
        Behavior on y { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
        Column {
            id: col
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 8 }
            Label { text: root.entry?.name ?? root.app; width: parent.width; height: 34; leftPadding: 12; color: Theme.primary; font.weight: Font.Bold }
            Repeater {
                model: root.rows
                Rectangle {
                    id: line
                    required property var modelData
                    readonly property color ink: modelData.bad ? Theme.error : Theme.text
                    width: col.width; height: 38; radius: 14
                    color: Qt.alpha(ink, area.containsMouse ? 0.14 : 0)
                    Icon { id: glyph; x: 12; anchors.verticalCenter: parent.verticalCenter; text: line.modelData.icon; size: 18; color: line.ink }
                    Label { anchors { left: glyph.right; leftMargin: 12; right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter } text: line.modelData.text; color: line.ink; font.pixelSize: 13 }
                    MouseArea {
                        id: area
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: { const m = line.modelData; if (!m.stay) root.open = false; m.run() }
                    }
                }
            }
        }
    }
}
