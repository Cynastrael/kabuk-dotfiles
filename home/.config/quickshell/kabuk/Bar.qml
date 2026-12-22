import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Hyprland
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.SystemTray
import Quickshell.Wayland

PanelWindow {
    id: bar
    required property var modelData
    signal launcherRequested()
    signal panelRequested()
    signal notifsRequested()

    screen: modelData
    anchors { top: true; left: true; right: true }
    implicitHeight: Theme.barHeight + Theme.margin
    color: "transparent"
    WlrLayershell.namespace: "kabuk-bar"

    IdleInhibitor { window: bar; enabled: Ui.caffeine }
    Component.onCompleted: Hyprland.refreshToplevels()

    // Adaciklarin arasi tiklamayi alttaki pencereye gecirsin
    mask: Region {
        Region { item: left }
        Region { item: center }
        Region { item: right }
    }

    // ---------- SOL ----------
    Island {
        id: left
        anchors { left: parent.left; leftMargin: Theme.sideMargin; bottom: parent.bottom }

        BarButton {
            onBar: true; icon: "search"; tint: Theme.barAccent; onClicked: bar.launcherRequested() }
        Workspaces {}
        Label {
            readonly property string title: ToplevelManager.activeToplevel?.title ?? ""
            text: title
            visible: title !== ""
            color: Theme.barDim
            Layout.maximumWidth: 380
        }
    }

    // ---------- ORTA ----------
    Island {
        id: center
        anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom }
        hpad: 18
        clickable: true
        onClicked: bar.panelRequested()

        SystemClock { id: clock; precision: SystemClock.Minutes }
        Visualizer { count: 10; mirrored: true; centered: true; gap: 3; minBar: 4; implicitWidth: 57; implicitHeight: 24; from: Theme.barAccent2; to: Theme.barAccent }
        Label {
            text: Qt.formatDateTime(clock.date, "HH:mm")
            font.pixelSize: Theme.fontSize + 3
            font.weight: Font.Black
            color: Theme.barAccent
        }
        Label { text: clock.date.toLocaleString(Qt.locale("en_US"), "ddd, d MMM"); color: Theme.barText }
        Visualizer { count: 10; centered: true; from: Theme.barAccent; to: Theme.barAccent2; gap: 3; minBar: 4; implicitWidth: 57; implicitHeight: 24 }
    }

    // ---------- SAG ----------
    Island {
        id: right
        anchors { right: parent.right; rightMargin: Theme.sideMargin; bottom: parent.bottom }

        MediaChip {}

        Ring { icon: "memory"; value: Stats.cpu; tint: Theme.barAccent; ink: Theme.barText }
        Ring { icon: "memory_alt"; value: Stats.ram; ink: Theme.barText; tint: Theme.barAccent2 }

        // Sistem tepsisi
        Repeater {
            model: SystemTray.items
            MouseArea {
                id: tray
                required property var modelData
                implicitWidth: 18
                implicitHeight: 18
                cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton
                onClicked: e => {
                    if (e.button === Qt.RightButton || modelData.onlyMenu) menu.open()
                    else modelData.activate()
                }
                Image {
                    anchors.fill: parent
                    source: tray.modelData.icon
                    sourceSize { width: 36; height: 36 }
                }
                QsMenuAnchor {
                    id: menu
                    menu: tray.modelData.menu
                    anchor.item: tray
                    anchor.edges: Edges.Bottom
                    anchor.gravity: Edges.Bottom
                }
            }
        }

        // Ses: tikla = sustur, tekerlek = ac/kis
        BarButton {
            onBar: true;
            readonly property var audio: Pipewire.defaultAudioSink?.audio ?? null
            readonly property real vol: audio?.volume ?? 0
            PwObjectTracker { objects: [Pipewire.defaultAudioSink] }
            icon: !audio || audio.muted ? "volume_off" : vol < 0.5 ? "volume_down" : "volume_up"
            tint: audio?.muted ? Theme.barError : Theme.barText
            label: Math.round(vol * 100) + "%"
            onClicked: if (audio) audio.muted = !audio.muted
            onWheel: e => {
                if (audio) audio.volume = Math.max(0, Math.min(1, vol + (e.angleDelta.y > 0 ? 0.05 : -0.05)))
            }
        }

        // Ag
        BarButton {
            onBar: true;
            readonly property var devs: Networking.devices.values.filter(d => d.connected)
            icon: devs.some(d => d.type === DeviceType.Wired) ? "lan"
                : devs.some(d => d.type === DeviceType.Wifi) ? "wifi" : "wifi_off"
            onClicked: bar.panelRequested()
        }

        // Bildirimler: tikla = liste, sag tik = rahatsiz etme
        BarButton {
            onBar: true;
            icon: Ui.dnd ? "notifications_off" : Notifs.history.length ? "notifications_unread" : "notifications"
            tint: Ui.dnd ? Theme.barDim : Notifs.history.length ? Theme.barAccent : Theme.barText
            label: Notifs.history.length ? String(Notifs.history.length) : ""
            acceptedButtons: Qt.LeftButton | Qt.RightButton
            onClicked: e => e.button === Qt.RightButton ? Ui.setDnd(!Ui.dnd) : bar.notifsRequested()
        }

        // Guc menusu
        BarButton {
            onBar: true;
            icon: "power_settings_new"
            tint: Theme.barError
            onClicked: Ui.powerOpen = true
        }
    }
}
