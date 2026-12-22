import QtQuick
import QtQuick.Layouts
import Quickshell

Card {
    id: root
    property date today: clock.date
    property int offset: 0    // months away from now
    readonly property date first: new Date(today.getFullYear(), today.getMonth() + offset, 1)
    readonly property int lead: (first.getDay() + 6) % 7    // Monday first
    implicitHeight: col.implicitHeight + 32

    SystemClock { id: clock; precision: SystemClock.Hours }
    WheelHandler { onWheel: e => root.offset += e.angleDelta.y > 0 ? -1 : 1 }

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
        spacing: 8
        RowLayout {
            Layout.leftMargin: 8
            Layout.rightMargin: 8
            spacing: 16
            Label {
                text: root.first.toLocaleString(Qt.locale("en_US"), "MMMM yyyy")
                font { pixelSize: 17; weight: Font.Bold }
                color: Theme.primary
                Layout.fillWidth: true
            }
            BarButton { icon: "today"; visible: root.offset !== 0; onClicked: root.offset = 0 }
            BarButton { icon: "chevron_left"; onClicked: root.offset-- }
            BarButton { icon: "chevron_right"; onClicked: root.offset++ }
        }
        Grid {
            id: days
            Layout.fillWidth: true
            columns: 7
            readonly property real cell: width / 7
            Repeater {
                model: ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"]
                Label {
                    required property string modelData
                    width: days.cell; height: 26
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData; color: Theme.textDim; font.pixelSize: 12
                }
            }
            Repeater {
                model: 42
                Item {
                    required property int index
                    readonly property date day: new Date(root.first.getFullYear(), root.first.getMonth(), 1 + index - root.lead)
                    readonly property bool now: day.toDateString() === root.today.toDateString()
                    width: days.cell; height: 34
                    Rectangle { anchors.centerIn: parent; width: 32; height: 32; radius: 16; color: Theme.primary; visible: parent.now }
                    Label {
                        anchors.centerIn: parent
                        text: parent.day.getDate()
                        style: Text.Normal
                        color: parent.now ? Theme.primaryText : Theme.text
                        opacity: parent.day.getMonth() === root.first.getMonth() ? 1 : 0.3
                        font.weight: parent.now ? Font.Bold : Font.Medium
                    }
                }
            }
        }
    }
}
