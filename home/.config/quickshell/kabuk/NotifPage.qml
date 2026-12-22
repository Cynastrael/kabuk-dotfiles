import QtQuick
import QtQuick.Layouts
import Quickshell

ColumnLayout {
    id: root
    signal back()
    spacing: 10
    RowLayout {
        spacing: 14
        Layout.leftMargin: 8
        Layout.rightMargin: 8
        BarButton { icon: "arrow_back"; onClicked: root.back() }
        Label { text: "Notifications"; font { pixelSize: 17; weight: Font.Bold } Layout.fillWidth: true }
        BarButton { visible: Notifs.history.length > 0; icon: "clear_all"; label: "Clear all"; onClicked: Notifs.clear() }
    }
    ListView {
        id: list
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true
        spacing: 8
        model: ScriptModel { values: Notifs.history }
        delegate: NotifCard {
            required property var modelData
            notif: modelData
            width: list.width
        }
        remove: Transition { NumberAnimation { properties: "opacity"; to: 0; duration: 180 } }
        displaced: Transition { NumberAnimation { property: "y"; duration: 220; easing.type: Easing.OutCubic } }
        Column {
            anchors.centerIn: parent
            visible: list.count === 0
            spacing: 8
            Icon { anchors.horizontalCenter: parent.horizontalCenter; text: "notifications_off"; size: 44; color: Theme.primary }
            Label { text: "All caught up"; color: Theme.textDim }
        }
    }
}
