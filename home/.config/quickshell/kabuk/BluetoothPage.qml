import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth

ColumnLayout {
    id: root
    property bool shown: false
    signal back()
    readonly property var adapter: Bluetooth.defaultAdapter
    // Unnamed devices only report their address: hide them
    readonly property var list: Bluetooth.devices.values.filter(d => d.paired || d.deviceName !== "")
        .sort((a, b) => b.connected - a.connected || b.paired - a.paired || a.name.localeCompare(b.name))
    spacing: 10
    onShownChanged: if (!shown && adapter?.discovering) adapter.discovering = false

    RowLayout {
        spacing: 14
        Layout.leftMargin: 8
        Layout.rightMargin: 8
        BarButton { icon: "arrow_back"; onClicked: root.back() }
        Label { text: "Bluetooth"; font { pixelSize: 17; weight: Font.Bold } Layout.fillWidth: true }
        BarButton {
            visible: root.adapter?.enabled ?? false
            icon: root.adapter?.discovering ? "stop" : "search"
            label: root.adapter?.discovering ? "Searching..." : "Find devices"
            onClicked: root.adapter.discovering = !root.adapter.discovering
        }
    }
    ListView {
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 6
        model: root.list
        delegate: DeviceRow {
            required property var modelData
            width: ListView.view.width
            icon: /head|audio/.test(modelData.icon) ? "headphones" : /gaming/.test(modelData.icon) ? "sports_esports"
                : /mouse/.test(modelData.icon) ? "mouse" : /keyboard/.test(modelData.icon) ? "keyboard"
                : /phone/.test(modelData.icon) ? "smartphone" : "bluetooth"
            title: modelData.name
            active: modelData.connected
            status: modelData.pairing || modelData.state === BluetoothDeviceState.Connecting ? "Connecting..."
                  : modelData.connected ? (modelData.batteryAvailable ? Math.round(modelData.battery * 100) + "%" : "Connected")
                  : modelData.paired ? "Paired" : "New"
            onClicked: {
                if (modelData.connected) modelData.disconnect()
                else if (modelData.paired) modelData.connect()
                else { modelData.trusted = true; modelData.pair() }
            }
        }
        Label { anchors.centerIn: parent; visible: root.list.length === 0; color: Theme.textDim; text: root.adapter?.enabled ? "No devices yet" : "Bluetooth is off" }
    }
}
