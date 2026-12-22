import QtQuick

Rectangle {
    id: root
    property string text
    property string icon: ""
    property color dot: "transparent"
    property bool on: false
    signal clicked()
    implicitWidth: row.implicitWidth + 28
    implicitHeight: 36
    radius: on ? 12 : 18
    color: on ? Theme.primary : Qt.alpha(Theme.text, area.containsMouse ? 0.16 : 0.08)
    Behavior on radius { NumberAnimation { duration: 200 } }
    Behavior on color { ColorAnimation { duration: 200 } }
    Row {
        id: row
        anchors.centerIn: parent
        spacing: 8
        Rectangle { visible: root.dot.a > 0; width: 14; height: 14; radius: 7; color: root.dot; border { width: 1; color: Qt.alpha("black", 0.3) } anchors.verticalCenter: parent.verticalCenter }
        Icon { visible: root.icon !== ""; text: root.icon; size: 18; color: label.color; style: Text.Normal; anchors.verticalCenter: parent.verticalCenter }
        Label { id: label; visible: text !== ""; text: root.text; color: root.on ? Theme.primaryText : Theme.text; style: Text.Normal; font.pixelSize: 13; anchors.verticalCenter: parent.verticalCenter }
    }
    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.clicked() }
}
