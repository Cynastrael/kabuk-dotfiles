import QtQuick
import QtQuick.Effects
import QtMultimedia
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland

// Sits on the wallpaper, behind windows: big clock + sound bars
PanelWindow {
    required property var modelData
    screen: modelData
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}    // clicks pass through
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "kabuk-desktop"

    // Live wallpaper: video drawn over the still one; rests while something is fullscreen
    VideoOutput {
        id: video
        anchors.fill: parent
        fillMode: VideoOutput.PreserveAspectCrop
        visible: Wall.live !== ""
    }
    MediaPlayer {
        id: player
        readonly property bool shouldPlay: Wall.live !== "" && !(Hyprland.focusedWorkspace?.hasFullscreen ?? false)
        source: Wall.live ? "file://" + Wall.live : ""
        videoOutput: video
        loops: MediaPlayer.Infinite
        onShouldPlayChanged: shouldPlay ? play() : pause()
        onSourceChanged: if (shouldPlay) play(); else stop()
        Component.onCompleted: if (shouldPlay) play()
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    Column {
        anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: parent.height * 0.14 }
        spacing: -8
        layer.enabled: true
        layer.effect: MultiEffect { shadowEnabled: true; shadowBlur: 1; shadowOpacity: Wall.clockBright ? 0.15 : 0.5; shadowColor: "black"; autoPaddingEnabled: true }

        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            component Big: Label { font.pixelSize: 170; font.weight: Font.Black; style: Text.Normal }
            Big { text: Qt.formatDateTime(clock.date, "HH"); color: Wall.clockBright ? Theme.primaryText : Theme.primary }
            Big { text: ":"; color: Wall.clockBright ? "#3a3f47" : Theme.textDim }
            Big { text: Qt.formatDateTime(clock.date, "mm"); color: Wall.clockBright ? "#14171c" : Theme.text }
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: clock.date.toLocaleString(Qt.locale("en_US"), "dddd, d MMMM")
            font.pixelSize: 30
            color: Wall.clockBright ? "#14171c" : Theme.text
            style: Text.Normal
        }
    }

    Visualizer {
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; leftMargin: 24; rightMargin: 24 }
        height: parent.height * 0.28
        gap: 8
        opacity: Cava.active ? 0.8 : 0
        Behavior on opacity { NumberAnimation { duration: 600 } }
    }
}
