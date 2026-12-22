import QtQuick
import QtQuick.Layouts

// Ikon + istege bagli yazi
MouseArea {
    id: root
    property string icon
    property string label: ""
    property bool onBar: false      // follow the wallpaper brightness
    property color tint: onBar ? Theme.barText : Theme.text
    property int maxLabelWidth: 220

    implicitWidth: row.implicitWidth
    implicitHeight: 26
    hoverEnabled: true
    cursorShape: Qt.PointingHandCursor
    scale: pressed ? 0.9 : 1
    Behavior on scale { NumberAnimation { duration: 120 } }

    Rectangle {
        anchors { fill: parent; leftMargin: -7; rightMargin: -7; topMargin: -2; bottomMargin: -2 }
        radius: height / 2
        color: Qt.alpha(Theme.primary, root.containsMouse ? 0.2 : 0)
        Behavior on color { ColorAnimation { duration: 150 } }
    }

    RowLayout {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6
        Icon { text: root.icon; color: root.containsMouse ? (root.onBar ? Theme.barAccent : Theme.primary) : root.tint }
        Label {
            visible: text !== ""
            text: root.label
            color: root.onBar ? Theme.barText : Theme.text
            Layout.maximumWidth: root.maxLabelWidth
        }
    }
}
