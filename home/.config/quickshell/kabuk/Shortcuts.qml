import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

// All keyboard shortcuts, read live from Hyprland (binds.lua descriptions)
PanelWindow {
    id: root
    property bool open: false
    property var groups: []
    function toggle() { open = !open }
    onOpenChanged: if (open) { binds.running = true; search.text = ""; search.forceActiveFocus() }

    visible: open || card.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "kabuk-shortcuts"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property var order: ["Apps and menus", "Windows", "Move windows", "Workspaces", "Capture and tools", "Sound and media"]
    readonly property var icons: ({ "Apps and menus": "apps", "Windows": "select_window", "Move windows": "open_with", "Workspaces": "grid_view",
                                    "Capture and tools": "screenshot_region", "Sound and media": "volume_up" })
    readonly property var names: ({ Left: "←", Right: "→", Up: "↑", Down: "↓", Return: "Enter", Escape: "Esc", period: ".", Minus: "−", Plus: "+",
        "mouse:272": "Left click", "mouse:273": "Right click", mouse_up: "Wheel", mouse_down: "Wheel", Print: "Print Screen",
        XF86AudioRaiseVolume: "Volume +", XF86AudioLowerVolume: "Volume −", XF86AudioMute: "Mute", XF86AudioMicMute: "Mic mute",
        XF86AudioPlay: "Play", XF86AudioPause: "Pause", XF86AudioNext: "Next", XF86AudioPrev: "Previous",
        XF86MonBrightnessUp: "Brightness +", XF86MonBrightnessDown: "Brightness −", XF86Calculator: "Calculator" })
    function keyName(b) {
        if (b.keycode >= 10 && b.keycode <= 19) return String((b.keycode - 9) % 10)
        if (b.keycode === 82) return "Num −"
        if (b.keycode === 86) return "Num +"
        return names[b.key] ?? (b.key || "Key " + b.keycode)
    }
    function mods(m) { return [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]].filter(x => m & x[0]).map(x => x[1]) }

    // Same description + same modifiers = one combo with several keys
    function parse(json) {
        const out = {}
        for (const b of JSON.parse(json)) {
            const cut = b.description.indexOf(": ")
            const cat = cut > 0 ? b.description.slice(0, cut) : "Other"
            const text = cut > 0 ? b.description.slice(cut + 2) : b.description || "Custom: " + b.dispatcher.replace(/^HL\.Dispatcher\((.*)\)$/, "$1")
            if (!out[cat]) out[cat] = []
            const g = out[cat]
            let row = b.description ? g.find(r => r.text === text) : null
            if (!row) g.push(row = { text, combos: [] })
            let c = row.combos.find(x => x.mask === b.modmask)
            if (!c) row.combos.push(c = { mask: b.modmask, mods: mods(b.modmask), keys: [] })
            const k = keyName(b)
            if (!c.keys.includes(k)) c.keys.push(k)
        }
        const rank = c => order.includes(c) ? order.indexOf(c) : 99
        return Object.keys(out).sort((a, b) => rank(a) - rank(b)).map(name => ({ name, rows: out[name] }))
    }
    // Filter, then share the groups over 3 columns by length
    readonly property var columns: {
        const q = search.text.trim().toLowerCase()
        const cols = [[], [], []], size = [0, 0, 0]
        for (const g of groups) {
            const rows = g.rows.filter(r => !q || (g.name + " " + r.text + " " + r.combos.map(c => c.mods.concat(c.keys).join(" ")).join(" ")).toLowerCase().includes(q))
            if (!rows.length) continue
            const i = size.indexOf(Math.min(...size))
            cols[i].push({ name: g.name, rows })
            size[i] += rows.reduce((n, r) => n + r.combos.length, 0) + 2
        }
        return cols
    }
    Process {
        id: binds
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector { onStreamFinished: root.groups = root.parse(text) }
    }

    component Cap: Rectangle {
        property alias text: capText.text
        property bool mod: false
        implicitWidth: Math.max(26, capText.implicitWidth + 14)
        implicitHeight: 26
        radius: 8
        color: mod ? Qt.alpha(Theme.primary, 0.22) : Qt.alpha(Theme.text, 0.14)
        border { width: 1; color: Qt.alpha(mod ? Theme.primary : Theme.text, 0.25) }
        Label { id: capText; anchors.centerIn: parent; font { pixelSize: 12; weight: Font.DemiBold } color: parent.mod ? Theme.primary : Theme.text; style: Text.Normal }
    }

    Rectangle { anchors.fill: parent; color: "black"; opacity: card.opacity * 0.25 }
    MouseArea { anchors.fill: parent; onClicked: root.open = false }

    Rectangle {
        id: card
        anchors.centerIn: parent
        anchors.verticalCenterOffset: root.open ? 10 : 60
        width: Math.min(1560, parent.width - 80)
        height: Math.min(parent.height - 140, flick.contentHeight + 130)
        radius: 30
        color: Qt.alpha(Theme.surface, 0.78)
        border { width: 1; color: Qt.alpha(Theme.primary, 0.35) }
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.94
        Behavior on anchors.verticalCenterOffset { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
        Behavior on height { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
        MouseArea { anchors.fill: parent }

        RowLayout {
            id: head
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 26 }
            spacing: 14
            Icon { text: "keyboard"; size: 32; color: Theme.primary }
            Label { text: "Keyboard shortcuts"; font { pixelSize: 24; weight: Font.Black } }
            Label { text: "Super is the Windows key"; color: Theme.textDim; font.pixelSize: 13; Layout.fillWidth: true }
            Rectangle {
                implicitWidth: 340; implicitHeight: 46; radius: 23
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.primary }
                    GradientStop { position: 1; color: Theme.tertiary }
                }
                Rectangle {
                    anchors { fill: parent; margins: 2 }
                    radius: 21; color: Theme.surface
                    Icon { id: glass; x: 14; anchors.verticalCenter: parent.verticalCenter; text: "search"; color: Theme.primary }
                    TextInput {
                        id: search
                        anchors { left: glass.right; leftMargin: 10; right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
                        color: Theme.text; selectionColor: Theme.primary; clip: true
                        font { family: Theme.font; pixelSize: 15 }
                        Keys.onEscapePressed: text ? text = "" : root.open = false
                        Label { visible: search.text === ""; text: "Search shortcuts..."; color: Theme.textDim; font.pixelSize: 15 }
                    }
                }
            }
        }

        Flickable {
            id: flick
            anchors { left: parent.left; right: parent.right; top: head.bottom; bottom: parent.bottom; margins: 26; topMargin: 20 }
            contentHeight: cols.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            RowLayout {
                id: cols
                width: flick.width
                spacing: 18
                uniformCellSizes: true
                Repeater {
                    model: root.columns
                    ColumnLayout {
                        id: column
                        required property var modelData
                        Layout.alignment: Qt.AlignTop
                        Layout.fillWidth: true
                        spacing: 18
                        Repeater {
                            model: column.modelData
                            Card {
                                id: group
                                required property var modelData
                                Layout.fillWidth: true
                                implicitHeight: body.implicitHeight + 32
                                ColumnLayout {
                                    id: body
                                    anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
                                    spacing: 9
                                    RowLayout {
                                        spacing: 10
                                        Layout.bottomMargin: 4
                                        Icon { text: root.icons[group.modelData.name] ?? "keyboard"; color: Theme.primary; size: 22 }
                                        Label { text: group.modelData.name; color: Theme.primary; font { pixelSize: 16; weight: Font.Bold } }
                                    }
                                    Repeater {
                                        model: group.modelData.rows
                                        RowLayout {
                                            id: line
                                            required property var modelData
                                            Layout.fillWidth: true
                                            spacing: 12
                                            Label { text: line.modelData.text; Layout.fillWidth: true; Layout.alignment: Qt.AlignTop; Layout.topMargin: 4; wrapMode: Text.Wrap; font.pixelSize: 13 }
                                            Column {
                                                spacing: 5
                                                Repeater {
                                                    model: line.modelData.combos
                                                    Row {
                                                        id: combo
                                                        required property var modelData
                                                        anchors.right: parent?.right
                                                        spacing: 4
                                                        Repeater { model: combo.modelData.mods; Cap { required property string modelData; text: modelData; mod: true } }
                                                        Repeater { model: combo.modelData.keys; Cap { required property string modelData; text: modelData } }
                                                    }
                                                }
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
        Label { anchors.centerIn: parent; visible: root.groups.length > 0 && root.columns.every(c => c.length === 0); text: "No shortcut found"; color: Theme.textDim }
    }
}
