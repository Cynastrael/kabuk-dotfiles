import QtQuick
import QtQuick.Layouts
import Quickshell.Networking

ColumnLayout {
    id: root
    property bool shown: false
    signal back()
    readonly property var device: Networking.devices.values.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var list: (device?.networks.values ?? []).filter(n => n.name !== "")
        .sort((a, b) => b.connected - a.connected || b.known - a.known || b.signalStrength - a.signalStrength)
    property var asking: null    // network waiting for a password
    spacing: 10
    onShownChanged: asking = null

    Binding { target: root.device; when: root.device !== null; property: "scannerEnabled"; value: root.shown }

    RowLayout {
        spacing: 14
        Layout.leftMargin: 8
        BarButton { icon: "arrow_back"; onClicked: root.back() }
        Label { text: "Wi-Fi"; font { pixelSize: 17; weight: Font.Bold } Layout.fillWidth: true }
    }
    Rectangle {
        visible: root.asking !== null
        Layout.fillWidth: true
        implicitHeight: 48; radius: 24
        color: Qt.alpha(Theme.text, 0.08)
        border { width: 2; color: Theme.primary }
        TextInput {
            id: psk
            anchors { fill: parent; leftMargin: 20; rightMargin: 20 }
            verticalAlignment: TextInput.AlignVCenter
            echoMode: TextInput.Password
            color: Theme.text
            clip: true
            font { family: Theme.font; pixelSize: 15 }
            onVisibleChanged: { text = ""; if (visible) forceActiveFocus() }
            onAccepted: { root.asking.connectWithPsk(text); root.asking = null }
            Keys.onEscapePressed: root.asking = null
            Label { anchors.verticalCenter: parent.verticalCenter; visible: psk.text === ""; text: "Password for " + (root.asking?.name ?? ""); color: Theme.textDim }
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
            icon: modelData.signalStrength > 0.6 ? "wifi" : modelData.signalStrength > 0.3 ? "wifi_2_bar" : "wifi_1_bar"
            title: modelData.name
            active: modelData.connected
            status: modelData.stateChanging ? "Working..." : modelData.connected ? "Connected" : modelData.known ? "Saved"
                  : modelData.security === WifiSecurityType.Open ? "Open" : "Locked"
            onClicked: {
                if (modelData.connected) modelData.disconnect()
                else if (modelData.known || modelData.security === WifiSecurityType.Open) modelData.connect()
                else root.asking = modelData
            }
        }
        Label { anchors.centerIn: parent; visible: root.list.length === 0; color: Theme.textDim; text: Networking.wifiEnabled ? "Searching..." : "Wi-Fi is off" }
    }
}
