import QtQuick

// Material Symbols ikonu: Icon { text: "volume_up" }
Text {
    property int size: 20
    property bool fill: true
    color: Theme.text
    font.family: Theme.iconFont
    font.pixelSize: size
    font.variableAxes: ({ "FILL": fill ? 1 : 0 })
    style: Text.Raised
    styleColor: Qt.rgba(0, 0, 0, color.hslLightness > 0.5 ? 0.45 : 0)
    verticalAlignment: Text.AlignVCenter
    Behavior on color { ColorAnimation { duration: Theme.animMs } }
}
