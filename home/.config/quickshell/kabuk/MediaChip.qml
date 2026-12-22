import QtQuick
import QtQuick.Layouts
import Quickshell.Services.Mpris
import Quickshell.Widgets

// Cover + title. Click: play/pause, right click: next
MouseArea {
    id: root
    readonly property var player: Mpris.players.values.find(p => p.isPlaying) ?? Mpris.players.values[0] ?? null
    visible: player !== null && player.trackTitle !== ""
    implicitWidth: row.implicitWidth
    implicitHeight: 28
    cursorShape: Qt.PointingHandCursor
    acceptedButtons: Qt.LeftButton | Qt.RightButton
    onClicked: e => e.button === Qt.RightButton ? player.next() : player.togglePlaying()

    RowLayout {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 8
        ClippingRectangle {
            implicitWidth: 28; implicitHeight: 28; radius: 9
            color: Qt.alpha(Theme.primary, 0.25)
            Icon { anchors.centerIn: parent; text: "music_note"; size: 16; color: Theme.barAccent }
            Image {
                anchors.fill: parent
                source: root.player?.trackArtUrl ?? ""
                sourceSize { width: 64; height: 64 }
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
            }
        }
        Label { text: root.player?.trackTitle ?? ""; color: Theme.barText; Layout.maximumWidth: 200 }
        Label { text: root.player?.trackArtist ?? ""; visible: text !== ""; color: Theme.barDim; Layout.maximumWidth: 120 }
        Icon { text: root.player?.isPlaying ? "pause" : "play_arrow"; color: Theme.barAccent }
    }
}
