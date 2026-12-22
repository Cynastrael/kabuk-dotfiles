import QtQuick

// Bars moving with sound
Item {
    id: root
    property int count: Cava.bars
    property bool mirrored: false
    property bool centered: false      // grow from the middle instead of the bottom
    property real gap: 4
    property real minBar: 0
    property color from: Theme.primary
    property color to: Theme.tertiary
    readonly property real barWidth: (width - gap * (count - 1)) / count

    Repeater {
        model: root.count
        Rectangle {
            required property int index
            readonly property int slot: root.mirrored ? root.count - 1 - index : index
            readonly property int step: Math.floor(Cava.bars / root.count)
            readonly property real level: {
                let m = 0
                for (let i = 0; i < step; i++) m = Math.max(m, Cava.values[slot * step + i] ?? 0)
                return m
            }
            readonly property real mix: index / Math.max(1, root.count - 1)
            x: index * (root.barWidth + root.gap)
            width: root.barWidth
            height: Math.max(root.minBar, level * root.height)
            y: root.centered ? (root.height - height) / 2 : root.height - height
            radius: Math.min(width, height) / 2
            color: Qt.rgba(root.from.r + (root.to.r - root.from.r) * mix,
                           root.from.g + (root.to.g - root.from.g) * mix,
                           root.from.b + (root.to.b - root.from.b) * mix, 1)
        }
    }
}
