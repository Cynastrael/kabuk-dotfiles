import QtQuick
import Quickshell.Hyprland

Row {
    spacing: 6
    Repeater {
        model: Hyprland.workspaces.values.filter(w => w.id > 0)
        Rectangle {
            id: dot
            required property var modelData
            readonly property bool busy: modelData.toplevels.values.length > 0

            width: modelData.focused ? 34 : 12
            height: 12
            radius: 6
            color: modelData.urgent ? Theme.barError
                 : modelData.focused ? Theme.barAccent
                 : Qt.alpha(Theme.barText, area.containsMouse ? 0.7 : busy ? 0.5 : 0.2)

            Behavior on width { NumberAnimation { duration: Theme.animMs; easing.type: Easing.OutBack } }
            Behavior on color { ColorAnimation { duration: Theme.animMs } }

            MouseArea {
                id: area
                anchors { fill: parent; margins: -3 }
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: dot.modelData.activate()
            }
        }
    }
}
