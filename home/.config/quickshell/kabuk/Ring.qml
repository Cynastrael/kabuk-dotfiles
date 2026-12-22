import QtQuick
import QtQuick.Shapes

// Circular gauge with an icon inside
Item {
    id: root
    property real value: 0
    property string icon
    property color tint: Theme.primary
    property color ink: Theme.text
    implicitWidth: 28
    implicitHeight: 28
    Behavior on value { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }

    component Arc: ShapePath {
        property real sweep: 360
        strokeWidth: 3
        fillColor: "transparent"
        capStyle: ShapePath.RoundCap
        PathAngleArc { centerX: 14; centerY: 14; radiusX: 12; radiusY: 12; startAngle: -90; sweepAngle: sweep }
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        Arc { strokeColor: Qt.alpha(root.ink, 0.18) }
        Arc { strokeColor: root.value > 0.85 ? Theme.error : root.tint; sweep: 360 * Math.max(0.01, root.value) }
    }
    Icon { anchors.centerIn: parent; text: root.icon; size: 14; color: root.ink }
}
