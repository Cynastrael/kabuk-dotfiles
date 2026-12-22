import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Wayland

// Pill at the bottom when volume or mic changes
PanelWindow {
    id: root
    property bool quiet: false    // set while the control panel is open
    property bool isMic: false
    property bool ready: false
    readonly property var sink: Pipewire.defaultAudioSink?.audio ?? null
    readonly property var mic: Pipewire.defaultAudioSource?.audio ?? null
    readonly property var audio: isMic ? mic : sink
    readonly property bool muted: audio?.muted ?? false
    readonly property real level: audio?.volume ?? 0
    readonly property color accent: muted ? Theme.error : isMic ? Theme.tertiary : Theme.primary

    function show(micChanged) {
        if (!ready || quiet) return
        isMic = micChanged
        hold.restart()
    }
    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }
    Timer { interval: 2000; running: true; onTriggered: root.ready = true }    // ignore startup values
    Timer { id: hold; interval: 1600 }
    Connections { target: root.sink; function onVolumesChanged() { root.show(false) } function onMutedChanged() { root.show(false) } }
    Connections { target: root.mic; function onVolumesChanged() { root.show(true) } function onMutedChanged() { root.show(true) } }

    visible: hold.running || pill.opacity > 0
    anchors.bottom: true
    margins.bottom: 100
    implicitWidth: 400
    implicitHeight: 110
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    mask: Region {}
    WlrLayershell.namespace: "kabuk-osd"
    WlrLayershell.layer: WlrLayer.Overlay

    Rectangle {
        id: pill
        anchors.horizontalCenter: parent.horizontalCenter
        y: hold.running ? 20 : 50
        width: 360; height: 64; radius: 32
        color: Qt.alpha(Theme.surface, 0.72)
        border { width: 1; color: Qt.alpha(root.accent, 0.45) }
        opacity: hold.running ? 1 : 0
        scale: hold.running ? 1 : 0.85
        Behavior on y { NumberAnimation { duration: 300; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 200 } }
        Behavior on scale { NumberAnimation { duration: 300; easing.type: Easing.OutBack } }

        Rectangle {
            id: bubble
            x: 10; anchors.verticalCenter: parent.verticalCenter
            width: 44; height: 44
            radius: root.muted ? 14 : 22
            color: root.accent
            Behavior on radius { NumberAnimation { duration: 200 } }
            Icon {
                anchors.centerIn: parent
                text: root.isMic ? (root.muted ? "mic_off" : "mic") : root.muted ? "volume_off" : root.level < 0.5 ? "volume_down" : "volume_up"
                size: 24; color: Theme.primaryText; style: Text.Normal
            }
        }
        Rectangle {
            id: track
            anchors { left: bubble.right; leftMargin: 16; right: percent.left; rightMargin: 12; verticalCenter: parent.verticalCenter }
            height: 10; radius: 5
            color: Qt.alpha(Theme.text, 0.15)
            Rectangle {
                height: parent.height; radius: 5
                width: parent.width * Math.min(1, root.level)
                opacity: root.muted ? 0.4 : 1
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: root.accent }
                    GradientStop { position: 1; color: root.muted || root.isMic ? root.accent : Theme.tertiary }
                }
                Behavior on width { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            }
        }
        Label {
            id: percent
            anchors { right: parent.right; rightMargin: 20; verticalCenter: parent.verticalCenter }
            width: 44
            horizontalAlignment: Text.AlignRight
            text: root.muted ? "Mute" : Math.round(root.level * 100) + "%"
            font.weight: Font.Bold
        }
    }
}
