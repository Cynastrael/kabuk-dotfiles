import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import Quickshell.Wayland

PanelWindow {
    id: root
    property bool open: false
    signal wallpapersRequested()
    signal shortcutsRequested()
    function toggle() { open = !open }

    visible: open || card.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "kabuk-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    onOpenChanged: if (open) { search.text = ""; grid.currentIndex = 0; wall.running = true; search.forceActiveFocus() }

    // Turkce harfleri de esitle: "ı/İ/ş" -> "i/i/s"
    function norm(s) {
        return (s ?? "").replace(/[ıİ]/g, "i").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "")
    }
    function score(app, q) {
        const n = norm(app.name)
        if (n.startsWith(q)) return 3
        if (n.includes(q)) return 2
        return norm(app.genericName + " " + app.keywords.join(" ")).includes(q) ? 1 : 0
    }
    readonly property var results: {
        const q = norm(search.text.trim())
        const apps = DesktopEntries.applications.values.filter(a => !a.noDisplay)
        const byName = (a, b) => a.name.localeCompare(b.name)
        if (q === "") return apps.sort(byName)
        return apps.map(a => ({ a, s: score(a, q) })).filter(x => x.s > 0)
                   .sort((x, y) => y.s - x.s || byName(x.a, y.a)).map(x => x.a)
    }
    function launch(app) {
        if (!app) return
        Pins.launch(app)
        open = false
    }

    property string wallpaper: ""
    Process {
        id: wall
        running: true
        command: ["noctalia", "msg", "wallpaper-get"]
        stdout: StdioCollector { onStreamFinished: root.wallpaper = text.trim() }
    }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    readonly property string greeting: {
        const h = clock.hours
        return h < 5 ? "Good night" : h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening"
    }
    readonly property string user: {
        const u = Quickshell.env("USER") ?? ""
        return u.charAt(0).toUpperCase() + u.slice(1)
    }
    function noctalia(...args) {
        open = false
        Quickshell.execDetached(["noctalia", "msg", ...args])
    }

    Rectangle { anchors.fill: parent; color: "black"; opacity: card.opacity * 0.25 }
    MouseArea { anchors.fill: parent; onClicked: root.open = false }

    ClippingRectangle {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        y: (parent.height - 720) / 2 + (root.open ? 0 : 60)
        width: 780
        height: body.implicitHeight
        radius: 30
        color: Qt.alpha(Theme.surface, 0.72)
        border { width: 1; color: Qt.alpha(Theme.primary, 0.35) }
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.9

        Behavior on y { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
        Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }

        MouseArea { anchors.fill: parent }

        ColumnLayout {
            id: body
            width: parent.width
            spacing: 0

            // ----- Banner -----
            Item {
                Layout.fillWidth: true
                implicitHeight: 210

                Image {
                    anchors.fill: parent
                    source: root.wallpaper ? "file://" + root.wallpaper : ""
                    sourceSize.width: 1560
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                }
                Rectangle {
                    anchors.fill: parent
                    gradient: Gradient {
                        GradientStop { position: 0; color: Qt.alpha(Theme.surface, 0.15) }
                        GradientStop { position: 1; color: Qt.alpha(Theme.surface, 0.85) }
                    }
                }
                Visualizer {
                    anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
                    height: 110; count: 40; gap: 6; opacity: 0.35
                }
                Column {
                    anchors { left: parent.left; leftMargin: 32; verticalCenter: parent.verticalCenter; verticalCenterOffset: -14 }
                    Label { text: Qt.formatDateTime(clock.date, "HH:mm"); font.pixelSize: 58; font.weight: Font.Black; color: Theme.primary }
                    Label { text: root.greeting + ", " + root.user; font.pixelSize: 20; font.weight: Font.DemiBold }
                }
                Label {
                    anchors { right: parent.right; top: parent.top; margins: 28 }
                    text: clock.date.toLocaleString(Qt.locale("en_US"), "dddd, d MMMM")
                }
            }

            // ----- Search (gradient ring, overlaps the banner) -----
            Rectangle {
                Layout.fillWidth: true
                Layout.leftMargin: 28
                Layout.rightMargin: 28
                Layout.topMargin: -28
                implicitHeight: 56
                radius: 28
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: Theme.primary }
                    GradientStop { position: 1; color: Theme.tertiary }
                }
                Rectangle {
                    anchors { fill: parent; margins: 2 }
                    radius: 26
                    color: Theme.surface

                    Icon { id: glyph; text: "search"; size: 24; color: Theme.primary; x: 18; anchors.verticalCenter: parent.verticalCenter }
                    TextInput {
                        id: search
                        anchors { left: glyph.right; right: counter.left; margins: 12; verticalCenter: parent.verticalCenter }
                        color: Theme.text
                        selectionColor: Theme.primary
                        selectedTextColor: Theme.primaryText
                        font { family: Theme.font; pixelSize: 18 }
                        clip: true
                        onTextChanged: grid.currentIndex = 0
                        Keys.onEscapePressed: root.open = false
                        Keys.onDownPressed: grid.moveCurrentIndexDown()
                        Keys.onUpPressed: grid.moveCurrentIndexUp()
                        Keys.onLeftPressed: grid.moveCurrentIndexLeft()
                        Keys.onRightPressed: grid.moveCurrentIndexRight()
                        Keys.onTabPressed: grid.moveCurrentIndexRight()
                        onAccepted: root.launch(root.results[grid.currentIndex])
                        Label { visible: search.text === ""; text: "Search apps..."; color: Theme.textDim; font.pixelSize: 18 }
                    }
                    Rectangle {
                        id: counter
                        anchors { right: parent.right; rightMargin: 12; verticalCenter: parent.verticalCenter }
                        width: countText.implicitWidth + 20; height: 28; radius: 14
                        color: Qt.alpha(Theme.primary, 0.18)
                        Label { id: countText; anchors.centerIn: parent; text: root.results.length + (root.results.length === 1 ? " app" : " apps"); color: Theme.primary; font.pixelSize: 12 }
                    }
                }
            }

            // ----- App grid -----
            GridView {
                id: grid
                Layout.fillWidth: true
                Layout.margins: 20
                Layout.bottomMargin: 8
                implicitHeight: Math.min(3, Math.max(1, Math.ceil(count / 6))) * cellHeight
                cellWidth: Math.floor(width / 6)
                cellHeight: 120
                model: root.results
                clip: true
                boundsBehavior: Flickable.StopAtBounds
                highlightMoveDuration: 160
                highlight: Item {
                    Rectangle {
                        anchors { fill: parent; margins: 5 }
                        radius: 20
                        color: Qt.alpha(Theme.primary, 0.2)
                        border { width: 1; color: Qt.alpha(Theme.primary, 0.5) }
                    }
                }
                delegate: MouseArea {
                    id: entry
                    required property var modelData
                    required property int index
                    width: grid.cellWidth
                    height: grid.cellHeight
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onPositionChanged: grid.currentIndex = index
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    onClicked: e => e.button === Qt.RightButton ? Pins.toggle(modelData.id) : root.launch(modelData)
                    Column {
                        anchors.centerIn: parent
                        spacing: 10
                        Image {
                            anchors.horizontalCenter: parent.horizontalCenter
                            width: 52; height: 52
                            sourceSize { width: 104; height: 104 }
                            source: Quickshell.iconPath(entry.modelData.icon, "application-x-executable")
                            scale: entry.GridView.isCurrentItem ? 1.12 : 1
                            Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack } }
                        }
                        Rectangle {    // pinned mark
                            visible: Pins.has(entry.modelData.id)
                            parent: entry
                            anchors { right: parent.right; top: parent.top; margins: 12 }
                            width: 22; height: 22; radius: 11
                            color: Theme.primary
                            Icon { anchors.centerIn: parent; text: "keep"; size: 14; color: Theme.primaryText; style: Text.Normal }
                        }
                        Label { width: entry.width - 20; horizontalAlignment: Text.AlignHCenter; text: entry.modelData.name; font.pixelSize: 13 }
                    }
                }
                Label { anchors.centerIn: parent; visible: grid.count === 0; text: "No results"; color: Theme.textDim }
            }

            // ----- Footer -----
            RowLayout {
                Layout.fillWidth: true
                Layout.margins: 28
                Layout.topMargin: 6
                Layout.bottomMargin: 20
                spacing: 24
                Label { text: "Enter to open  ·  Right click to pin to the taskbar  ·  Esc to close"; color: Theme.textDim; font.pixelSize: 12; Layout.fillWidth: true }
                BarButton { icon: "keyboard"; onClicked: { root.open = false; root.shortcutsRequested() } }
                BarButton { icon: "wallpaper"; onClicked: { root.open = false; root.wallpapersRequested() } }
                BarButton { icon: "settings"; onClicked: root.noctalia("settings-toggle") }
                BarButton { icon: "lock"; onClicked: root.noctalia("session", "lock") }
                BarButton { icon: "power_settings_new"; tint: Theme.error; onClicked: { root.open = false; Ui.powerOpen = true } }
            }
        }
    }
}
