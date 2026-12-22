import QtQuick
import QtQuick.Effects
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets

ClippingRectangle {
    id: root
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    readonly property bool has: player !== null && player.trackTitle !== ""
    readonly property string art: has ? player.trackArtUrl : ""
    function time(s) { s = Math.max(0, Math.floor(s)); return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0") }

    implicitHeight: 176
    radius: 22
    color: Qt.alpha(Theme.text, 0.06)
    border { width: 1; color: Qt.alpha(Theme.text, 0.08) }

    // Players don't announce position changes, ask once a second
    Timer { running: root.visible && root.has && root.player.isPlaying; interval: 1000; repeat: true; onTriggered: root.player.positionChanged() }

    Image {
        anchors.fill: parent
        source: root.art
        sourceSize { width: 128; height: 128 }
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: 0.45
        layer.enabled: root.art !== ""
        layer.effect: MultiEffect { blurEnabled: true; blur: 1; blurMax: 48; autoPaddingEnabled: false }
    }
    Visualizer {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom }
        height: 90; count: 40; gap: 5; opacity: 0.22
    }
    RowLayout {
        anchors { fill: parent; margins: 18 }
        spacing: 18
        ClippingRectangle {
            implicitWidth: 140; implicitHeight: 140; radius: 18
            color: Qt.alpha(Theme.primary, 0.2)
            Icon { anchors.centerIn: parent; text: root.has ? "music_note" : "music_off"; size: 52; color: Theme.primary }
            Image { anchors.fill: parent; source: root.art; sourceSize { width: 280; height: 280 } fillMode: Image.PreserveAspectCrop; asynchronous: true }
        }
        ColumnLayout {
            spacing: 4
            Label { text: root.has ? root.player.trackTitle : "Nothing playing"; font { pixelSize: 18; weight: Font.Bold } Layout.fillWidth: true }
            Label { text: root.has ? root.player.trackArtist : "Your music goes here"; color: Theme.textDim; Layout.fillWidth: true }
            Item { Layout.fillHeight: true }
            // Progress
            Rectangle {
                id: track
                visible: root.has && root.player.lengthSupported && root.player.length > 0
                Layout.fillWidth: true
                implicitHeight: 6; radius: 3
                color: Qt.alpha(Theme.text, 0.2)
                Rectangle { height: 6; radius: 3; color: Theme.primary; width: track.visible ? parent.width * Math.min(1, root.player.position / root.player.length) : 0 }
                MouseArea {
                    anchors { fill: parent; margins: -8 }
                    cursorShape: Qt.PointingHandCursor
                    onClicked: e => { if (root.player.canSeek) root.player.position = Math.max(0, Math.min(1, (e.x - 8) / track.width)) * root.player.length }
                }
            }
            RowLayout {
                visible: root.has
                spacing: 18
                Label { text: track.visible ? root.time(root.player.position) : ""; color: Theme.textDim; font.pixelSize: 12 }
                Item { Layout.fillWidth: true }
                BarButton { icon: "skip_previous"; enabled: root.player?.canGoPrevious ?? false; opacity: enabled ? 1 : 0.4; onClicked: root.player.previous() }
                Rectangle {
                    implicitWidth: 44; implicitHeight: 44
                    radius: root.player?.isPlaying ? 14 : 22
                    color: Theme.primary
                    Behavior on radius { NumberAnimation { duration: 200 } }
                    Icon { anchors.centerIn: parent; text: root.player?.isPlaying ? "pause" : "play_arrow"; size: 26; color: Theme.primaryText; style: Text.Normal }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: root.player.togglePlaying() }
                }
                BarButton { icon: "skip_next"; enabled: root.player?.canGoNext ?? false; opacity: enabled ? 1 : 0.4; onClicked: root.player.next() }
                Item { Layout.fillWidth: true }
                Label { text: track.visible ? root.time(root.player.length) : ""; color: Theme.textDim; font.pixelSize: 12 }
            }
        }
    }
}
