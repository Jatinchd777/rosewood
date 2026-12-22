import QtQuick
import Quickshell
import QtQuick.Layouts

Row {
    id: root
    spacing: 7
    anchors.horizontalCenterOffset: -5
    anchors.centerIn: parent

    property color accent: theme.primary
    property color textColor: theme.on_background
    property var settings

    readonly property bool showSeconds: root.settings ? root.settings.barShowSeconds : false

    readonly property string timeFormat: {
        const base = root.settings && root.settings.clockFormat === "24h" ? "HH:mm" : "hh:mm AP"
        if (!root.showSeconds)
            return base
        return root.settings && root.settings.clockFormat === "24h" ? "HH:mm:ss" : "hh:mm:ss AP"
    }

    property string statusIcon: {
        const hour = clock.date.getHours()

        if (hour >= 5 && hour < 12)
        return "󰖨"
        if (hour >= 12 && hour < 17)
        return "󰖙"
        if (hour >= 17 && hour < 20)
        return "󰖛"
        return "󰖔"
    }

    Text {
        text: root.statusIcon
        color: root.accent

        font.family: "JetBrains Mono Nerd Font"
        y:-1
        font.pixelSize: 15
        font.weight: Font.Medium
    }

    Text {
        text: Qt.formatDateTime(clock.date, root.timeFormat)
        color: root.textColor

        y: 3
        font.family: theme.fontFamily
        font.pixelSize: 11
        font.weight: Font.Medium
    }

    Behavior on opacity {
        NumberAnimation {
            duration: 500
        }
    }

    SystemClock {
        id: clock
        precision: root.showSeconds ? SystemClock.Seconds : SystemClock.Minutes
    }
}
