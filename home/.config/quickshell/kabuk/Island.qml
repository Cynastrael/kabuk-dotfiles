import QtQuick
import QtQuick.Layouts

// Yuzen cam adacik; icine konanlar yan yana dizilir
Rectangle {
    id: root
    default property alias content: row.data
    property int hpad: 14
    property bool clickable: false
    signal clicked()

    implicitWidth: row.implicitWidth + hpad * 2
    implicitHeight: Theme.barHeight
    radius: Theme.radius
    color: Theme.barTransparent ? "transparent" : Qt.alpha(Theme.surface, Theme.glass)
    border.width: Theme.barTransparent ? 0 : 1
    border.color: Qt.alpha(Theme.text, 0.12)
    clip: true

    Behavior on implicitWidth { NumberAnimation { duration: Theme.animMs; easing.type: Easing.OutCubic } }
    Behavior on color { ColorAnimation { duration: Theme.animMs } }

    Rectangle {
        anchors { fill: parent; margins: 2 }
        radius: height / 2
        color: Qt.alpha(Theme.primary, press.containsMouse ? 0.16 : 0)
        Behavior on color { ColorAnimation { duration: 150 } }
    }
    MouseArea {
        id: press
        anchors.fill: parent
        enabled: root.clickable
        hoverEnabled: true
        cursorShape: root.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: root.clicked()
    }

    RowLayout {
        id: row
        anchors.verticalCenter: parent.verticalCenter
        x: root.hpad
        spacing: 12
    }
}
