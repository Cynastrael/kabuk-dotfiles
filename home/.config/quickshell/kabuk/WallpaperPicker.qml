import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets

PanelWindow {
    id: root
    property bool open: false
    property string kind: "all"
    readonly property var items: kind === "all" ? Wall.list : Wall.list.filter(w => w.kind === kind)
    function toggle() { open = !open }
    function jump() {
        const i = items.findIndex(w => w.path === Wall.path)
        strip.currentIndex = Math.max(0, i)
    }
    function pick(i) { if (items[i]) Wall.apply(items[i].path) }
    onOpenChanged: if (open) { Wall.load(); keys.forceActiveFocus(); Qt.callLater(jump) }
    onItemsChanged: Qt.callLater(jump)

    visible: open || sheet.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "kabuk-wallpaper"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    MouseArea { anchors.fill: parent; onClicked: root.open = false }
    Item {
        id: keys
        focus: true
        Keys.onEscapePressed: root.open = false
        Keys.onLeftPressed: strip.decrementCurrentIndex()
        Keys.onRightPressed: strip.incrementCurrentIndex()
        Keys.onReturnPressed: root.pick(strip.currentIndex)
        Keys.onEnterPressed: root.pick(strip.currentIndex)
    }

    Rectangle {
        id: sheet
        anchors { left: parent.left; right: parent.right; leftMargin: 40; rightMargin: 40 }
        height: 500
        y: parent.height - (root.open ? height + 30 : height - 80)
        radius: 34
        color: Qt.alpha(Theme.surface, 0.72)
        border { width: 1; color: Qt.alpha(Theme.primary, 0.35) }
        opacity: root.open ? 1 : 0
        Behavior on y { NumberAnimation { duration: 380; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200 } }
        MouseArea { anchors.fill: parent; onWheel: e => e.angleDelta.y > 0 ? strip.decrementCurrentIndex() : strip.incrementCurrentIndex() }

        RowLayout {
            id: top
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 24 }
            spacing: 8
            Icon { text: "wallpaper"; size: 26; color: Theme.primary }
            Label { text: "Wallpapers"; font { pixelSize: 20; weight: Font.Bold } Layout.rightMargin: 12 }
            Repeater {
                model: [["all", "All"], ["pictures", "Pictures"], ["live", "Live"], ["cachyos", "CachyOS"]]
                Chip { required property var modelData; text: modelData[1]; on: root.kind === modelData[0]; onClicked: root.kind = modelData[0] }
            }
            Chip { icon: "shuffle"; text: "Random"; onClicked: { strip.currentIndex = Math.floor(Math.random() * root.items.length); root.pick(strip.currentIndex) } }
            Item { Layout.fillWidth: true }
            Label { text: "Colors"; color: Theme.textDim; Layout.rightMargin: 4 }
            Chip { icon: "palette"; text: "From wallpaper"; on: Wall.scheme === "wallpaper"; onClicked: Wall.setScheme("wallpaper") }
            Repeater {
                model: [["Catppuccin", "#cba6f7"], ["Tokyo-Night", "#7aa2f7"], ["Dracula", "#ff79c6"], ["Gruvbox", "#fabd2f"], ["Nord", "#88c0d0"], ["Kanagawa", "#e6c384"]]
                Chip { required property var modelData; text: modelData[0].replace("-", " "); dot: modelData[1]; on: Wall.scheme === modelData[0]; onClicked: Wall.setScheme(modelData[0]) }
            }
        }

        // Slanted cards; the middle one opens up
        ListView {
            id: strip
            anchors { left: parent.left; right: parent.right; top: top.bottom; topMargin: 22; leftMargin: 2; rightMargin: 2 }
            height: 340
            orientation: ListView.Horizontal
            clip: true
            spacing: 12
            model: root.items
            highlightRangeMode: ListView.ApplyRange
            preferredHighlightBegin: width / 2 - 290
            preferredHighlightEnd: width / 2 + 290
            highlightMoveDuration: 320
            // room at both ends so the first and last can be centered too
            header: Item { width: strip.width / 2 - 290; height: 1 }
            footer: Item { width: strip.width / 2 - 290; height: 1 }
            cacheBuffer: 600
            boundsBehavior: Flickable.StopAtBounds

            delegate: Item {
                id: slot
                required property var modelData
                required property int index
                readonly property bool current: ListView.isCurrentItem
                readonly property bool used: modelData.path === Wall.path
                width: current ? 580 : 130
                height: strip.height
                Behavior on width { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }

                ClippingRectangle {
                    anchors { fill: parent; topMargin: slot.current ? 4 : 24; bottomMargin: slot.current ? 4 : 24 }
                    Behavior on anchors.topMargin { NumberAnimation { duration: 320 } }
                    Behavior on anchors.bottomMargin { NumberAnimation { duration: 320 } }
                    radius: 22
                    color: Qt.alpha(Theme.text, 0.08)
                    border { width: slot.used ? 3 : slot.current ? 2 : 0; color: slot.used ? Theme.tertiary : Theme.primary }
                    transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -0.1, 0, slot.height * 0.05, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                    Image {
                        anchors.centerIn: parent
                        width: 600; height: parent.height
                        source: "file://" + slot.modelData.thumb
                        fillMode: Image.PreserveAspectCrop
                        asynchronous: true
                        opacity: slot.current || hover.containsMouse ? 1 : 0.6
                        Behavior on opacity { NumberAnimation { duration: 200 } }
                    }
                    Rectangle {
                        visible: slot.modelData.kind === "live"
                        x: 14; y: 14; width: 32; height: 32; radius: 16
                        color: Qt.alpha(Theme.surface, 0.8)
                        Icon { anchors.centerIn: parent; text: "play_arrow"; size: 20; color: Theme.primary }
                    }
                }
                MouseArea {
                    id: hover
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: slot.current ? root.pick(slot.index) : strip.currentIndex = slot.index
                    onWheel: e => e.angleDelta.y > 0 ? strip.decrementCurrentIndex() : strip.incrementCurrentIndex()
                }
            }
            Label { anchors.centerIn: parent; visible: root.items.length === 0; text: Wall.loading ? "Loading..." : "Nothing here"; color: Theme.textDim }
        }

        RowLayout {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 24; bottomMargin: 18 }
            Label { text: "Arrows or wheel to browse  ·  Enter or click to apply  ·  Esc to close"; color: Theme.textDim; font.pixelSize: 12; Layout.fillWidth: true }
            Label {
                readonly property var it: root.items[strip.currentIndex]
                text: it ? it.path.split("/").pop() + "   " + (strip.currentIndex + 1) + " / " + root.items.length : ""
                font.pixelSize: 12
            }
        }
    }
}
