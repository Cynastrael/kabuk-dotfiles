import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import Quickshell.Networking
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import Quickshell.Wayland

PanelWindow {
    id: root
    property bool open: false
    property int page: 0    // 0 = main, 1 = Wi-Fi, 2 = Bluetooth, 3 = notifications
    function toggle() { open = !open }
    function toggleNotifs() { if (open && page === 3) open = false; else { open = true; page = 3 } }
    onOpenChanged: if (open) { page = 0; calendar.offset = 0; Ui.refresh(); keys.forceActiveFocus() }

    visible: open || card.opacity > 0
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.namespace: "kabuk-panel"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    readonly property var sink: Pipewire.defaultAudioSink?.audio ?? null
    readonly property var mic: Pipewire.defaultAudioSource?.audio ?? null
    PwObjectTracker { objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource] }

    readonly property var wifi: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: Networking.devices.values.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property var btDevice: Bluetooth.devices.values.find(d => d.connected) ?? null
    readonly property var gadgets: UPower.devices.values.filter(d => d.isPresent && d.type !== UPowerDeviceType.LinePower && d.model !== "")

    MouseArea { anchors.fill: parent; onClicked: root.open = false }
    Item { id: keys; focus: true; Keys.onEscapePressed: root.page ? root.page = 0 : root.open = false }

    Rectangle {
        id: card
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.open ? Theme.barHeight + Theme.margin * 2 : -60
        width: 860
        height: content.implicitHeight + 40
        radius: 30
        color: Qt.alpha(Theme.surface, 0.72)
        border { width: 1; color: Qt.alpha(Theme.primary, 0.35) }
        opacity: root.open ? 1 : 0
        scale: root.open ? 1 : 0.92
        transformOrigin: Item.Top
        Behavior on y { NumberAnimation { duration: 340; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: 180 } }
        Behavior on scale { NumberAnimation { duration: 340; easing.type: Easing.OutBack } }

        MouseArea { anchors.fill: parent }

        RowLayout {
            id: content
            anchors { left: parent.left; right: parent.right; top: parent.top; margins: 20 }
            spacing: 20

            // ===== LEFT =====
            StackLayout {
                currentIndex: root.page
                Layout.preferredWidth: 400
                Layout.fillWidth: true
                Layout.fillHeight: true

                ColumnLayout {
                    spacing: 14
                    GridLayout {
                        columns: 2
                        columnSpacing: 12
                        rowSpacing: 12
                        uniformCellWidths: true
                        Toggle {
                            icon: on ? "wifi" : "wifi_off"; title: "Wi-Fi"; more: true
                            on: Networking.wifiEnabled
                            status: !on ? "Off" : root.wifi?.networks.values.find(n => n.connected)?.name ?? (root.wired ? "Using cable" : "Not connected")
                            onToggled: Networking.wifiEnabled = !Networking.wifiEnabled
                            onMoreClicked: root.page = 1
                        }
                        Toggle {
                            icon: on ? "bluetooth" : "bluetooth_disabled"; title: "Bluetooth"; more: true
                            on: Bluetooth.defaultAdapter?.enabled ?? false
                            status: !on ? "Off" : root.btDevice?.name ?? "No device"
                            onToggled: if (Bluetooth.defaultAdapter) Bluetooth.defaultAdapter.enabled = !on
                            onMoreClicked: root.page = 2
                        }
                        Toggle {
                            icon: on ? "notifications_off" : "notifications"; title: "Do not disturb"
                            on: Ui.dnd; status: on ? "On" : "Off"
                            onToggled: Ui.setDnd(!on)
                        }
                        Toggle {
                            icon: "nightlight"; title: "Night light"
                            on: Ui.nightLight; status: on ? "On" : "Off"
                            onToggled: Ui.setNightLight(!on)
                        }
                        Toggle {
                            icon: "coffee"; title: "Caffeine"
                            on: Ui.caffeine; status: on ? "Screen stays on" : "Off"
                            onToggled: Ui.caffeine = !on
                        }
                        Toggle {
                            // Click cycles: saver -> balanced -> performance
                            readonly property int p: PowerProfiles.profile
                            icon: p === PowerProfile.Performance ? "bolt" : p === PowerProfile.PowerSaver ? "eco" : "balance"
                            title: "Power mode"
                            on: p !== PowerProfile.Balanced
                            status: p === PowerProfile.Performance ? "Performance" : p === PowerProfile.PowerSaver ? "Power saver" : "Balanced"
                            onToggled: PowerProfiles.profile = p === PowerProfile.PowerSaver ? PowerProfile.Balanced
                                : p === PowerProfile.Balanced && PowerProfiles.hasPerformanceProfile ? PowerProfile.Performance : PowerProfile.PowerSaver
                        }
                    }
                    FatSlider {
                        icon: root.sink?.muted ? "volume_off" : "volume_up"
                        value: root.sink?.volume ?? 0
                        tint: root.sink?.muted ? Theme.textDim : Theme.primary
                        onMoved: v => { if (root.sink) root.sink.volume = v }
                        onIconClicked: if (root.sink) root.sink.muted = !root.sink.muted
                    }
                    FatSlider {
                        visible: root.mic !== null
                        icon: root.mic?.muted ? "mic_off" : "mic"
                        value: root.mic?.volume ?? 0
                        tint: root.mic?.muted ? Theme.textDim : Theme.tertiary
                        onMoved: v => { if (root.mic) root.mic.volume = v }
                        onIconClicked: if (root.mic) root.mic.muted = !root.mic.muted
                    }
                    Item { Layout.fillHeight: true }
                    Card {
                        Layout.fillWidth: true
                        implicitHeight: 64
                        RowLayout {
                            anchors { fill: parent; leftMargin: 16; rightMargin: 18 }
                            spacing: 9
                            Ring { icon: "memory"; value: Stats.cpu }
                            Label { text: "CPU " + Math.round(Stats.cpu * 100) + "%" }
                            Ring { icon: "memory_alt"; value: Stats.ram; tint: Theme.tertiary }
                            Label { text: "RAM " + Math.round(Stats.ram * 100) + "%" }
                            Repeater {
                                model: root.gadgets.slice(0, 1)
                                RowLayout {
                                    required property var modelData
                                    spacing: 9
                                    Ring { icon: modelData.type === UPowerDeviceType.Mouse ? "mouse" : modelData.type === UPowerDeviceType.Keyboard ? "keyboard" : "battery_full"; value: modelData.percentage; tint: Theme.secondary }
                                    Label { text: Math.round(modelData.percentage * 100) + "%" }
                                }
                            }
                            Item { Layout.fillWidth: true }
                            BarButton { icon: "settings"; onClicked: { root.open = false; Quickshell.execDetached(["noctalia", "msg", "settings-toggle"]) } }
                            Item { implicitWidth: 2 }
                            BarButton { icon: "power_settings_new"; tint: Theme.error; onClicked: { root.open = false; Ui.powerOpen = true } }
                        }
                    }
                }
                WifiPage { shown: root.open && root.page === 1; onBack: root.page = 0 }
                BluetoothPage { shown: root.open && root.page === 2; onBack: root.page = 0 }
                NotifPage { onBack: root.page = 0 }
            }

            // ===== RIGHT =====
            ColumnLayout {
                Layout.preferredWidth: 400
                Layout.fillWidth: true
                Layout.alignment: Qt.AlignTop
                spacing: 14
                MediaCard { Layout.fillWidth: true }
                Calendar { id: calendar; Layout.fillWidth: true }
            }
        }
    }
}
