import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd

// Login screen in the kabuk style. Runs as the "greeter" user under greetd
ShellRoot {
    id: root
    readonly property string data: Quickshell.env("KABUK_GREETER_DATA") || "/var/lib/kabuk-greeter"
    property bool awake: false        // false: just clock and wallpaper
    property bool busy: false
    property string secret: ""
    property string note: ""
    property bool failed: false
    property var sessions: []
    property int session: 0
    property int armed: -1

    // ---------- Settings and colors ----------
    FileView {
        path: Quickshell.shellPath("config.json")
        blockLoading: true
        JsonAdapter { id: conf; property string user: ""; property string name: ""; property string session: "hyprland-uwsm" }
    }
    FileView {
        path: root.data + "/colors.json"
        blockLoading: true
        JsonAdapter {
            id: c
            property string primary: "#a1cafd"
            property string primaryText: "#003259"
            property string tertiary: "#d7bee4"
            property string surface: "#111418"
            property string text: "#e1e2e8"
            property string textDim: "#c3c6cf"
            property string error: "#ffb4ab"
        }
    }
    readonly property color primary: c.primary
    readonly property color primaryText: c.primaryText
    readonly property color tertiary: c.tertiary
    readonly property color surface: Qt.tint(c.surface, Qt.alpha(c.primary, 0.12))
    readonly property color ink: c.text
    readonly property color dim: c.textDim
    readonly property color bad: c.error

    Process {
        running: true
        command: ["sh", "-c", 'for f in /usr/share/wayland-sessions/*.desktop; do printf "%s\\t%s\\t%s\\t%s\\n" "$(basename "$f" .desktop)" "$(sed -n "s/^Name=//p" "$f" | head -1)" "$(sed -n "s/^Exec=//p" "$f" | head -1)" "$(sed -n "s/^DesktopNames=//p" "$f" | head -1)"; done']
        stdout: StdioCollector {
            onStreamFinished: {
                root.sessions = text.split("\n").filter(l => l).map(l => {
                    const [id, name, exec, desktop] = l.split("\t")
                    return { id, name, exec: exec.replace(/%[a-zA-Z]/g, "").trim().split(/\s+/), desktop: (desktop || name).split(";")[0] }
                })
                root.session = Math.max(0, root.sessions.findIndex(s => s.id === conf.session))
            }
        }
    }

    // ---------- Login ----------
    function login(text) {
        if (busy || text === "") return
        busy = true; failed = false; note = ""; secret = text
        slow.restart()
        Greetd.createSession(conf.user)
    }
    function fail(message) {
        busy = false; secret = ""; failed = true; slow.stop()
        note = message
    }
    Timer { id: slow; interval: 4000; onTriggered: if (root.busy) root.note = "Still checking..." }
    Connections {
        target: Greetd
        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (responseRequired) { Greetd.respond(root.secret); root.secret = "" }
            else root.note = message
        }
        function onAuthFailure(message) { root.fail("Wrong password, try again") }
        function onError(error) { root.fail("Login problem: " + error) }
        function onReadyToLaunch() {
            const s = root.sessions[root.session] ?? { exec: ["uwsm", "start", "-e", "-D", "Hyprland", "hyprland.desktop"], desktop: "Hyprland" }
            leave.start()
            go.command = s.exec
            go.env = ["XDG_SESSION_TYPE=wayland", "XDG_SESSION_DESKTOP=" + s.desktop, "XDG_CURRENT_DESKTOP=" + s.desktop]
            go.start()
        }
    }
    Timer { id: go; property var command; property var env; interval: 350; onTriggered: Greetd.launch(command, env, true) }

    readonly property var power: [
        { icon: "bedtime", name: "Sleep", cmd: ["systemctl", "suspend"], confirm: false },
        { icon: "restart_alt", name: "Restart", cmd: ["systemctl", "reboot"], confirm: true },
        { icon: "power_settings_new", name: "Shut down", cmd: ["systemctl", "poweroff"], confirm: true }
    ]
    Timer { id: disarm; interval: 3000; onTriggered: root.armed = -1 }

    component T: Text {
        color: root.ink
        font { family: "Adwaita Sans"; pixelSize: 15; weight: Font.Medium }
        textFormat: Text.PlainText
    }
    component I: Text {
        property int size: 22
        color: root.ink
        font { family: "Material Symbols Rounded"; pixelSize: size; variableAxes: ({ FILL: 1 }) }
    }

    SystemClock { id: clock; precision: SystemClock.Minutes }

    FloatingWindow {
        id: win
        visible: true
        fullscreen: true
        color: "black"
        // Tells the start script that the screen really came up
        Component.onCompleted: Quickshell.execDetached(["sh", "-c", '[ -n "$KABUK_GREETER_READY" ] && : > "$KABUK_GREETER_READY"'])

        Rectangle {    // if there is no wallpaper
            anchors.fill: parent
            gradient: Gradient {
                GradientStop { position: 0; color: root.surface }
                GradientStop { position: 1; color: Qt.darker(root.primary, 4) }
            }
        }
        Image {
            id: wall
            anchors.fill: parent
            source: "file://" + root.data + "/wallpaper"
            sourceSize.width: 2560
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            opacity: status === Image.Ready ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 700 } }
            scale: root.awake ? 1.08 : 1
            Behavior on scale { NumberAnimation { duration: 900; easing.type: Easing.OutCubic } }
            layer.enabled: true
            layer.effect: MultiEffect {
                autoPaddingEnabled: false
                blurEnabled: true
                blurMax: 64
                blur: root.awake ? 1 : 0
                brightness: root.awake ? -0.16 : -0.04
                Behavior on blur { NumberAnimation { duration: 500 } }
                Behavior on brightness { NumberAnimation { duration: 500 } }
            }
        }

        MouseArea { anchors.fill: parent; onClicked: { root.awake = true; pass.forceActiveFocus() } }

        // ---------- Clock ----------
        Column {
            anchors.horizontalCenter: parent.horizontalCenter
            y: win.height * (root.awake ? 0.1 : 0.27)
            Behavior on y { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
            scale: root.awake ? 0.62 : 1
            transformOrigin: Item.Top
            Behavior on scale { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
            spacing: -6
            layer.enabled: true
            layer.effect: MultiEffect { shadowEnabled: true; shadowBlur: 1; shadowOpacity: 0.6; shadowColor: "black"; autoPaddingEnabled: true }
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                component Big: T { font { pixelSize: 210; weight: Font.Black } }
                Big { text: Qt.formatDateTime(clock.date, "HH"); color: root.primary }
                Big { text: ":"; color: root.dim }
                Big { text: Qt.formatDateTime(clock.date, "mm") }
            }
            T { anchors.horizontalCenter: parent.horizontalCenter; text: clock.date.toLocaleString(Qt.locale("en_US"), "dddd, d MMMM"); font.pixelSize: 36 }
        }
        T {
            anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: 110 }
            text: "Press any key"
            font.pixelSize: 19
            style: Text.Raised; styleColor: Qt.rgba(0, 0, 0, 0.5)
            opacity: root.awake ? 0 : 1
            Behavior on opacity { NumberAnimation { duration: 250 } }
        }

        // ---------- Login card ----------
        Rectangle {
            id: card
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.horizontalCenterOffset: shakeX
            property real shakeX: 0
            y: win.height * 0.42 + (root.awake ? 0 : 80)
            width: 480
            height: col.implicitHeight + 72
            radius: 40
            opacity: root.awake ? 1 : 0
            scale: root.awake ? 1 : 0.92
            Behavior on y { NumberAnimation { duration: 500; easing.type: Easing.OutCubic } }
            Behavior on opacity { NumberAnimation { duration: 300 } }
            Behavior on scale { NumberAnimation { duration: 500; easing.type: Easing.OutBack } }
            gradient: Gradient {
                GradientStop { position: 0; color: Qt.rgba(1, 1, 1, 0.17) }
                GradientStop { position: 0.4; color: Qt.rgba(1, 1, 1, 0.08) }
                GradientStop { position: 1; color: Qt.rgba(1, 1, 1, 0.12) }
            }
            border { width: 1.5; color: Qt.rgba(1, 1, 1, 0.32) }

            SequentialAnimation {
                id: shake
                running: root.failed
                NumberAnimation { target: card; property: "shakeX"; to: 18; duration: 50 }
                NumberAnimation { target: card; property: "shakeX"; to: -16; duration: 80 }
                NumberAnimation { target: card; property: "shakeX"; to: 10; duration: 80 }
                NumberAnimation { target: card; property: "shakeX"; to: -6; duration: 80 }
                NumberAnimation { target: card; property: "shakeX"; to: 0; duration: 60 }
            }

            Column {
                id: col
                anchors { left: parent.left; right: parent.right; margins: 40; verticalCenter: parent.verticalCenter }
                spacing: 16
                Rectangle {    // avatar
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 116; height: 116
                    radius: root.busy ? 38 : 58
                    Behavior on radius { NumberAnimation { duration: 300 } }
                    gradient: Gradient {
                        GradientStop { position: 0; color: root.primary }
                        GradientStop { position: 1; color: root.tertiary }
                    }
                    T { anchors.centerIn: parent; text: conf.name.charAt(0).toUpperCase(); color: root.primaryText; font { pixelSize: 58; weight: Font.Black } }
                }
                T {
                    anchors.horizontalCenter: parent.horizontalCenter
                    readonly property int h: clock.hours
                    text: (h < 5 ? "Good night" : h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening") + ", " + conf.name
                    font { pixelSize: 25; weight: Font.Bold }
                }
                Rectangle {
                    width: parent.width; height: 60; radius: 30
                    gradient: Gradient {
                        orientation: Gradient.Horizontal
                        GradientStop { position: 0; color: root.failed ? root.bad : root.primary }
                        GradientStop { position: 1; color: root.failed ? root.bad : root.tertiary }
                    }
                    Rectangle {
                        anchors { fill: parent; margins: 2 }
                        radius: 28; color: root.surface
                        I { id: lock; x: 20; anchors.verticalCenter: parent.verticalCenter; text: "lock"; color: root.failed ? root.bad : root.primary }
                        TextInput {
                            id: pass
                            anchors { left: lock.right; leftMargin: 14; right: enter.left; rightMargin: 10; verticalCenter: parent.verticalCenter }
                            focus: true
                            enabled: !root.busy
                            echoMode: TextInput.Password
                            passwordCharacter: "●"
                            color: root.ink
                            selectionColor: root.primary
                            clip: true
                            font { family: "Adwaita Sans"; pixelSize: 17; letterSpacing: text ? 3 : 0 }
                            onEnabledChanged: if (enabled) forceActiveFocus()
                            onTextChanged: if (text) { root.awake = true; root.failed = false; root.note = ""; idle.restart() }
                            onAccepted: { const t = text; text = ""; root.login(t) }
                            Keys.onPressed: e => {
                                if (e.key === Qt.Key_F1) { Qt.exit(3); e.accepted = true }    // Noctalia's login screen
                                else if (e.key === Qt.Key_Escape) { text = ""; root.armed = -1; root.awake = false; e.accepted = true }
                                else if (!root.awake) { root.awake = true; idle.restart(); if (e.text.trim() === "") e.accepted = true }
                            }
                            T { visible: pass.text === ""; text: root.busy ? "Checking..." : "Password"; color: root.dim; font.pixelSize: 17 }
                        }
                        Rectangle {
                            id: enter
                            anchors { right: parent.right; rightMargin: 7; verticalCenter: parent.verticalCenter }
                            width: 42; height: 42; radius: 21
                            color: root.primary
                            I {
                                anchors.centerIn: parent
                                text: root.busy ? "progress_activity" : "arrow_forward"; color: root.primaryText
                                RotationAnimation on rotation { running: root.busy; loops: Animation.Infinite; from: 0; to: 360; duration: 900; onStopped: enter.children[0].rotation = 0 }
                            }
                            MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: pass.accepted() }
                        }
                    }
                }
                T {
                    width: parent.width; height: 20
                    horizontalAlignment: Text.AlignHCenter
                    elide: Text.ElideRight
                    text: root.note
                    color: root.failed ? root.bad : root.dim
                    font.pixelSize: 14
                }
            }
        }
        Timer { id: idle; interval: 45000; onTriggered: if (!root.busy && pass.text === "") root.awake = false; else restart() }

        // ---------- Bottom row ----------
        component Glass: Rectangle {
            id: g
            property string icon
            property string label
            property bool hot: false
            signal clicked()
            width: r.implicitWidth + 34; height: 46; radius: 23
            color: hot ? root.bad : Qt.rgba(1, 1, 1, a.containsMouse ? 0.24 : 0.12)
            border { width: 1; color: Qt.rgba(1, 1, 1, 0.28) }
            Behavior on color { ColorAnimation { duration: 150 } }
            Row {
                id: r
                anchors.centerIn: parent
                spacing: 9
                I { text: g.icon; color: g.hot ? root.surface : root.ink; anchors.verticalCenter: parent.verticalCenter }
                T { text: g.label; color: g.hot ? root.surface : root.ink; anchors.verticalCenter: parent.verticalCenter }
            }
            MouseArea { id: a; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: g.clicked() }
        }
        Item {
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 36 }
            height: 46
            opacity: root.awake ? 1 : 0
            enabled: root.awake
            Behavior on opacity { NumberAnimation { duration: 300 } }
            Glass {
                visible: root.sessions.length > 0
                icon: "desktop_windows"
                label: root.sessions[root.session]?.name ?? ""
                onClicked: { root.session = (root.session + 1) % root.sessions.length; pass.forceActiveFocus() }
            }
            T { anchors.centerIn: parent; text: "F1: backup login screen"; color: root.dim; font.pixelSize: 13; opacity: 0.7 }
            Row {
                anchors.right: parent.right
                spacing: 12
                Repeater {
                    model: root.power
                    Glass {
                        required property var modelData
                        required property int index
                        icon: modelData.icon
                        hot: root.armed === index
                        label: hot ? "Press again" : modelData.name
                        onClicked: {
                            pass.forceActiveFocus()
                            if (modelData.confirm && root.armed !== index) { root.armed = index; disarm.restart(); return }
                            root.armed = -1
                            Quickshell.execDetached(modelData.cmd)
                        }
                    }
                }
            }
        }
        Rectangle { id: curtain; anchors.fill: parent; color: "black"; opacity: 0; NumberAnimation on opacity { id: leave; running: false; to: 1; duration: 320 } }
    }
}
