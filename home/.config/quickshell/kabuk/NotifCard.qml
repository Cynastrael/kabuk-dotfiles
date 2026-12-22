import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Notifications
import Quickshell.Widgets

// One notification; used for popups and in the panel
Rectangle {
    id: root
    required property var notif
    property bool popup: false
    readonly property bool critical: notif?.urgency === NotificationUrgency.Critical
    readonly property color accent: critical ? Theme.error : Theme.primary
    readonly property var defaultAction: notif?.actions.find(a => a.identifier === "default") ?? null
    readonly property var buttons: (notif?.actions ?? []).filter(a => a.identifier !== "default" && a.text !== "")

    function iconSource(name) {
        if (!name) return ""
        return /^(\/|file:|image:)/.test(name) ? (name[0] === "/" ? "file://" + name : name) : Quickshell.iconPath(name, true)
    }
    function plain(s) {
        return (s ?? "").replace(/<br\s*\/?>/gi, "\n").replace(/<[^>]*>/g, "")
            .replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"').replace(/&#39;|&apos;/g, "'").replace(/&amp;/g, "&")
    }
    readonly property string picture: iconSource(notif?.image) || iconSource(notif?.appIcon) || iconSource(notif?.desktopEntry)

    implicitHeight: col.implicitHeight + 28
    radius: 22
    color: popup ? Qt.alpha(Theme.surface, 0.72) : Qt.alpha(Theme.text, 0.06)
    border { width: 1; color: Qt.alpha(accent, popup || critical ? 0.45 : 0.12) }

    HoverHandler { id: hover }
    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            if (root.defaultAction) root.defaultAction.invoke()
            else if (root.popup) Notifs.hide(root.notif)
        }
    }

    ColumnLayout {
        id: col
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 14 }
        spacing: 10
        RowLayout {
            spacing: 14
            ClippingRectangle {
                Layout.alignment: Qt.AlignTop
                implicitWidth: 46; implicitHeight: 46; radius: 15
                color: Qt.alpha(root.accent, 0.2)
                Icon { anchors.centerIn: parent; visible: root.picture === ""; text: root.critical ? "priority_high" : "notifications"; color: root.accent; size: 24 }
                Image {
                    anchors { fill: parent; margins: root.notif?.image ? 0 : 7 }
                    source: root.picture
                    sourceSize { width: 92; height: 92 }
                    fillMode: root.notif?.image ? Image.PreserveAspectCrop : Image.PreserveAspectFit
                    asynchronous: true
                }
            }
            ColumnLayout {
                spacing: 2
                RowLayout {
                    spacing: 8
                    Label { text: root.notif?.appName || "Notification"; color: root.accent; font { pixelSize: 12; weight: Font.DemiBold } Layout.fillWidth: true }
                    Label {
                        readonly property var t: Notifs.times[root.notif?.id]
                        text: t ? Qt.formatDateTime(t, "HH:mm") : ""
                        color: Theme.textDim; font.pixelSize: 12
                    }
                    MouseArea {
                        implicitWidth: 20; implicitHeight: 20
                        cursorShape: Qt.PointingHandCursor
                        onClicked: root.notif.dismiss()
                        Icon { anchors.centerIn: parent; text: "close"; size: 16; color: Theme.textDim }
                    }
                }
                Label { text: root.plain(root.notif?.summary); font { pixelSize: 15; weight: Font.Bold } Layout.fillWidth: true }
                Label {
                    text: root.plain(root.notif?.body)
                    visible: text !== ""
                    color: Theme.textDim
                    wrapMode: Text.Wrap
                    maximumLineCount: root.popup && !hover.hovered ? 3 : 8
                    Layout.fillWidth: true
                }
            }
        }
        RowLayout {
            visible: root.buttons.length > 0
            spacing: 8
            Repeater {
                model: root.buttons.slice(0, 3)
                Rectangle {
                    id: button
                    required property var modelData
                    Layout.fillWidth: true
                    implicitHeight: 34; radius: 17
                    color: Qt.alpha(root.accent, press.containsMouse ? 0.4 : 0.2)
                    Label { anchors { fill: parent; leftMargin: 10; rightMargin: 10 } horizontalAlignment: Text.AlignHCenter; text: button.modelData.text; font.pixelSize: 13 }
                    MouseArea { id: press; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: button.modelData.invoke() }
                }
            }
        }
    }

    // Time left; hovering pauses it. Critical ones wait for you
    Rectangle {
        id: timeLeft
        property real remaining: 1
        visible: root.popup && !root.critical
        anchors { bottom: parent.bottom; bottomMargin: 5; horizontalCenter: parent.horizontalCenter }
        width: (root.width - 60) * remaining
        height: 3; radius: 2
        color: Qt.alpha(root.accent, 0.7)
        NumberAnimation on remaining {
            running: root.popup && !root.critical
            paused: running && hover.hovered
            from: 1; to: 0; duration: 6000
            onFinished: Notifs.hide(root.notif)
        }
    }
}
