import QtQuick

Text {
    color: Theme.text
    font.family: Theme.font
    font.pixelSize: Theme.fontSize
    font.weight: Font.Medium
    elide: Text.ElideRight
    textFormat: Text.PlainText
    style: Text.Raised
    styleColor: Qt.rgba(0, 0, 0, color.hslLightness > 0.5 ? 0.45 : 0)
    verticalAlignment: Text.AlignVCenter
}
