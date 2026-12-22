pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Tum gorunum ayarlari burada
Singleton {
    // --- Olculer ---
    readonly property int barHeight: 38
    readonly property int margin: 8        // ekran kenarina bosluk
    readonly property int sideMargin: 12
    readonly property int radius: 19
    readonly property int spacing: 8
    readonly property real glass: 0.65     // 0 = saydam, 1 = opak
    readonly property bool barTransparent: true  // false = cam adaciklar geri gelir
    readonly property int fontSize: 14
    readonly property string font: "Adwaita Sans"
    readonly property string iconFont: "Material Symbols Rounded"
    readonly property int animMs: 260

    // --- Renkler (duvar kagidindan) ---
    readonly property color primary: c.primary
    readonly property color primaryText: c.primaryText
    readonly property color secondary: c.secondary
    readonly property color tertiary: c.tertiary
    // Koyu zemine hafif vurgu rengi karistir ki adaciklar belli olsun
    readonly property color surface: Qt.tint(c.surface, Qt.alpha(c.primary, 0.12))
    readonly property color text: c.text
    readonly property color textDim: c.textDim
    readonly property color outline: c.outline
    readonly property color error: c.error

    // --- Bar / desktop ink: dark on bright wallpapers ---
    readonly property bool barBright: barTransparent && Wall.topBright
    readonly property color barText: barBright ? "#14171c" : text
    readonly property color barDim: barBright ? "#3a3f47" : textDim
    readonly property color barAccent: barBright ? c.primaryText : primary
    readonly property color barAccent2: barBright ? "#4a3557" : tertiary
    readonly property color barError: barBright ? "#a3201a" : error

    FileView {
        path: Quickshell.shellPath("colors.json")
        watchChanges: true
        onFileChanged: reload()
        onLoaded: Quickshell.execDetached([Quickshell.shellPath("wall.sh"), "sync"])    // login screen colors

        JsonAdapter {
            id: c
            property string primary: "#a1cafd"
            property string primaryText: "#003259"
            property string secondary: "#bbc7db"
            property string tertiary: "#d7bee4"
            property string surface: "#111418"
            property string text: "#e1e2e8"
            property string textDim: "#c3c6cf"
            property string outline: "#43474e"
            property string error: "#ffb4ab"
        }
    }
}
