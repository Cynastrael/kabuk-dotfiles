import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Floating glass taskbar: apps button, pinned apps, then other open apps
PanelWindow {
    id: root
    required property var modelData
    signal launcherRequested()
    signal menuRequested(string app, real x)

    readonly property int slot: 58
    readonly property int icon: 44
    readonly property int barH: 68
    readonly property int gap: 10          // to the screen edge
    readonly property int room: 76         // above the bar, for grown icons and names
    readonly property var extra: Pins.running.filter(id => !Pins.has(id))
    readonly property var items: ["@apps", ...Pins.pinned, ...(extra.length ? ["@line", ...extra] : [])]
    function slotOf(id) { return id === "@line" ? 16 : slot }
    readonly property real baseWidth: items.reduce((n, id) => n + slotOf(id), 0)
    // Center of an item while nothing is grown (keeps the wave steady)
    function baseCenter(i) {
        let x = (width - baseWidth) / 2
        for (let k = 0; k < i; k++) x += slotOf(items[k])
        return x + slotOf(items[i]) / 2
    }

    screen: modelData
    anchors { bottom: true; left: true; right: true }
    implicitHeight: barH + gap + room
    exclusionMode: ExclusionMode.Ignore

    // Shown on an empty workspace; otherwise it hides until the mouse touches the bottom edge
    property bool menuOpen: false
    readonly property var space: Hyprland.monitorFor(screen)?.activeWorkspace ?? null
    readonly property bool empty: (space?.toplevels.values.length ?? 0) === 0
    readonly property bool shown: empty || mouse.hovered || menuOpen || linger.running
    property real slide: shown ? 0 : barH + gap + 6
    Behavior on slide { NumberAnimation { duration: 320; easing.type: root.shown ? Easing.OutCubic : Easing.InCubic } }
    Timer { id: linger; interval: 450 }

    color: "transparent"
    mask: Region { item: zone }
    WlrLayershell.namespace: "kabuk-taskbar"

    // Everything lives in here, so one handler sees the mouse over all of it
    Item {
    id: zone
    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
    width: root.shown ? glass.width : Math.max(900, glass.width)
    height: root.shown ? root.barH + root.gap : 3
    HoverHandler { id: mouse; onHoveredChanged: if (!hovered) linger.restart() }

    LiquidGlass {
        id: glass
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: root.gap - root.slide }
        width: row.width + 24
        height: root.barH
        radius: 26
        glow: mouse.hovered ? mouse.point.position.x - x : -1
    }

    Row {
        id: row
        anchors { horizontalCenter: parent.horizontalCenter; bottom: glass.bottom }
        height: root.barH
        Repeater {
            model: ScriptModel { values: root.items }
            Item {
                id: item
                required property string modelData
                required property int index
                readonly property bool line: modelData === "@line"
                readonly property bool apps: modelData === "@apps"
                readonly property var entry: line || apps ? null : Pins.entry(modelData)
                readonly property var wins: line || apps ? [] : Pins.windows(modelData)
                readonly property bool active: wins.some(w => w.activated)
                readonly property real near: {
                    if (!mouse.hovered || line) return 0
                    const px = zone.x + mouse.point.position.x
                    const d = Math.abs(px - root.baseCenter(index)) / 120
                    return d < 1 ? (1 + Math.cos(Math.PI * d)) / 2 : 0
                }
                property real grow: 1 + 0.32 * near
                Behavior on grow { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

                width: line ? 16 : root.slot + root.icon * (grow - 1)
                height: root.barH

                Rectangle { visible: item.line; anchors.centerIn: parent; width: 1.5; height: 34; radius: 1; color: Qt.rgba(1, 1, 1, 0.35) }

                Item {
                    id: pic
                    visible: !item.line
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 14 }
                    width: root.icon; height: root.icon
                    transformOrigin: Item.Bottom
                    scale: item.grow * (area.pressed ? 0.88 : 1)
                    Behavior on scale { enabled: area.pressed; NumberAnimation { duration: 90 } }
                    transform: Translate { id: hop }

                    Image {
                        visible: !item.apps
                        anchors.fill: parent
                        source: item.apps || item.line ? "" : Quickshell.iconPath(item.entry?.icon || item.modelData, "application-x-executable")
                        sourceSize { width: 128; height: 128 }
                    }
                    Rectangle {
                        visible: item.apps
                        anchors { fill: parent; margins: 2 }
                        radius: 13
                        gradient: Gradient {
                            GradientStop { position: 0; color: Theme.primary }
                            GradientStop { position: 1; color: Theme.tertiary }
                        }
                        Icon { anchors.centerIn: parent; text: "apps"; size: 28; color: Theme.primaryText; style: Text.Normal }
                    }
                }
                SequentialAnimation {    // little jump when an app is started
                    id: jump
                    NumberAnimation { target: hop; property: "y"; to: -22; duration: 190; easing.type: Easing.OutQuad }
                    NumberAnimation { target: hop; property: "y"; to: 0; duration: 420; easing.type: Easing.OutBounce }
                }
                Row {    // one dot per window, the active app gets a long one
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 5 }
                    spacing: 3
                    Repeater {
                        model: Math.min(3, item.wins.length)
                        Rectangle {
                            required property int index
                            width: item.active && index === 0 ? 16 : 5
                            height: 5; radius: 2.5
                            color: item.active ? Theme.primary : Qt.rgba(1, 1, 1, 0.8)
                            border { width: 0.5; color: Qt.rgba(0, 0, 0, 0.35) }
                            Behavior on width { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
                        }
                    }
                }
                Rectangle {    // name
                    visible: opacity > 0
                    opacity: area.containsMouse ? 1 : 0
                    Behavior on opacity { NumberAnimation { duration: 140 } }
                    anchors { horizontalCenter: parent.horizontalCenter; bottom: pic.bottom; bottomMargin: root.icon * item.grow + 12 }
                    width: name.implicitWidth + 24; height: 30; radius: 15
                    color: Qt.alpha(Theme.surface, 0.85)
                    border { width: 1; color: Qt.rgba(1, 1, 1, 0.25) }
                    Label { id: name; anchors.centerIn: parent; text: item.apps ? "Apps" : item.entry?.name ?? item.modelData; font.pixelSize: 13 }
                }
                MouseArea {
                    id: area
                    anchors.fill: parent
                    enabled: !item.line
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    onClicked: e => {
                        if (item.apps) return root.launcherRequested()
                        if (e.button === Qt.RightButton) return root.menuRequested(item.modelData, item.mapToItem(null, item.width / 2, 0).x)
                        if (e.button === Qt.MiddleButton) { jump.restart(); return Pins.launch(item.entry) }
                        if (!item.wins.length) jump.restart()
                        Pins.use(item.modelData)
                    }
                }
            }
        }
    }
}
}
