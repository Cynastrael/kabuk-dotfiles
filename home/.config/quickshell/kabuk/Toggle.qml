import QtQuick
import QtQuick.Layouts

// Quick toggle tile. "more" shows an arrow that opens a list
Rectangle {
    id: root
    property string icon
    property string title
    property string status
    property bool on: false
    property bool more: false
    signal toggled()
    signal moreClicked()
    readonly property color ink: on ? Theme.primaryText : Theme.text

    Layout.fillWidth: true
    implicitHeight: 62
    radius: on ? 22 : 31
    color: on ? Theme.primary : Qt.alpha(Theme.text, area.containsMouse ? 0.14 : 0.08)
    scale: area.pressed ? 0.96 : 1
    Behavior on radius { NumberAnimation { duration: 200 } }
    Behavior on color { ColorAnimation { duration: 200 } }
    Behavior on scale { NumberAnimation { duration: 120 } }

    MouseArea { id: area; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: root.toggled() }
    RowLayout {
        anchors { fill: parent; leftMargin: 16; rightMargin: root.more ? 6 : 14 }
        spacing: 12
        Icon { text: root.icon; size: 24; color: root.ink; style: Text.Normal }
        ColumnLayout {
            spacing: 0
            Label { text: root.title; color: root.ink; style: Text.Normal; font.weight: Font.DemiBold; Layout.fillWidth: true }
            Label { text: root.status; color: root.ink; style: Text.Normal; opacity: 0.75; font.pixelSize: 12; Layout.fillWidth: true }
        }
        MouseArea {
            visible: root.more
            implicitWidth: 34
            implicitHeight: 44
            cursorShape: Qt.PointingHandCursor
            onClicked: root.moreClicked()
            Icon { anchors.centerIn: parent; text: "chevron_right"; size: 22; color: root.ink; style: Text.Normal }
        }
    }
}
