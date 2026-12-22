import QtQuick
import QtQuick.Shapes

// Clear glass: faint body, bright rim, light that follows "glow" (x, or -1)
Item {
    id: root
    property real radius: 28
    property real glow: -1

    Rectangle {    // body
        anchors.fill: parent
        radius: root.radius
        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.20) }
            GradientStop { position: 0.35; color: Qt.rgba(1, 1, 1, 0.07) }
            GradientStop { position: 0.8; color: Qt.rgba(1, 1, 1, 0.06) }
            GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.15) }
        }
    }
    Shape {    // light under the pointer
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        opacity: root.glow >= 0 ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 250 } }
        ShapePath {
            strokeColor: "transparent"
            fillGradient: RadialGradient {
                centerX: root.glow; centerY: root.height * 0.2; centerRadius: 130
                focalX: centerX; focalY: centerY
                GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.24) }
                GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0) }
            }
            PathRectangle { width: root.width; height: root.height; radius: root.radius }
        }
    }
    component Ring: Shape {    // outline filled with a diagonal gradient
        id: ring
        property real inset: 0
        property real thick: 1.5
        property var stops
        property real strength: 1
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        ShapePath {
            strokeColor: "transparent"
            fillRule: ShapePath.OddEvenFill
            fillGradient: LinearGradient {
                x1: 0; y1: 0; x2: root.width; y2: root.height
                GradientStop { position: 0.0; color: Qt.rgba(1, 1, 1, 0.85 * ring.strength) }
                GradientStop { position: 0.3; color: Qt.rgba(1, 1, 1, 0.25 * ring.strength) }
                GradientStop { position: 0.7; color: Qt.rgba(1, 1, 1, 0.18 * ring.strength) }
                GradientStop { position: 1.0; color: Qt.rgba(1, 1, 1, 0.75 * ring.strength) }
            }
            PathRectangle { x: ring.inset; y: ring.inset; width: root.width - 2 * ring.inset; height: root.height - 2 * ring.inset; radius: root.radius - ring.inset }
            PathRectangle { x: ring.inset + ring.thick; y: ring.inset + ring.thick; width: root.width - 2 * (ring.inset + ring.thick); height: root.height - 2 * (ring.inset + ring.thick); radius: root.radius - ring.inset - ring.thick }
        }
    }
    Ring {}
    Ring { inset: 3; thick: 3; strength: 0.16 }    // soft second edge, looks like thickness
}
