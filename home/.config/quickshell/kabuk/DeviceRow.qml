import QtQuick
import QtQuick.Layouts

// One line of the Wi-Fi / Bluetooth lists
Rectangle {
    id: root
    property string icon
    property string title
    property string status
    property bool active: false
    signal clicked()
    height: 54
    radius: 18
    color: active ? Qt.alpha(Theme.primary, 0.25) : Qt.alpha(Theme.text, area.containsMouse ? 0.12 : 0.05)
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
    RowLayout {
        anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
        spacing: 14
        Icon { text: root.icon; color: root.active ? Theme.primary : Theme.text }
        Label { text: root.title; Layout.fillWidth: true }
        Label { text: root.status; color: Theme.textDim; font.pixelSize: 12 }
    }
}
