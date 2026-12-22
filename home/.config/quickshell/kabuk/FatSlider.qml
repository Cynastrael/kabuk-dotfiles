import QtQuick
import QtQuick.Layouts

// Thick slider; click the icon for iconClicked
Rectangle {
    id: root
    property string icon
    property real value: 0
    property color tint: Theme.primary
    signal moved(real v)
    signal iconClicked()

    Layout.fillWidth: true
    implicitHeight: 44
    radius: 22
    color: Qt.alpha(Theme.text, 0.08)

    Rectangle {
        height: parent.height
        width: parent.height + (parent.width - parent.height) * Math.min(1, root.value)
        radius: parent.radius
        color: root.tint
        Behavior on width { enabled: !drag.pressed; NumberAnimation { duration: 160; easing.type: Easing.OutCubic } }
        Behavior on color { ColorAnimation { duration: 200 } }
    }
    MouseArea {
        id: drag
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        function send(x) { root.moved(Math.max(0, Math.min(1, (x - height / 2) / (width - height)))) }
        onPressed: e => send(e.x)
        onPositionChanged: e => send(e.x)
        onWheel: e => root.moved(Math.max(0, Math.min(1, root.value + (e.angleDelta.y > 0 ? 0.05 : -0.05))))
    }
    MouseArea {
        width: 44; height: 44
        cursorShape: Qt.PointingHandCursor
        onClicked: root.iconClicked()
        Icon { anchors.centerIn: parent; text: root.icon; size: 22; color: Theme.primaryText; style: Text.Normal }
    }
    Label {
        anchors { right: parent.right; rightMargin: 16; verticalCenter: parent.verticalCenter }
        text: Math.round(root.value * 100) + "%"
        color: root.value > 0.85 ? Theme.primaryText : Theme.text
        style: Text.Normal
        font.weight: Font.DemiBold
    }
}
