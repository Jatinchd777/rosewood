import QtQuick
import QtQuick.Layouts
import Quickshell

Item {
    id: glanceRoot
    width: parent ? parent.width : 350
    implicitHeight: mainLayout.implicitHeight + 24

    property var stateEngine
    property var manager

    readonly property string activeSummary: manager ? manager.latestSummary : ""
    readonly property string activeBody: manager ? manager.latestBody : ""
    readonly property string activeAppName: manager ? manager.latestAppName : ""
    readonly property int activeUrgency: manager ? manager.latestUrgency : 1
    readonly property var activeNotification: manager ? manager.latest : null
    readonly property bool urgent: activeUrgency === 2
    readonly property color accent: urgent ? theme.error : theme.primary

    Rectangle {
        anchors.fill: parent
        radius: 15
        color: toastMouse.containsMouse ? Qt.alpha(theme.surface_variant, 0.25) : "transparent"
        border.width: 1
        border.color: toastMouse.containsMouse ? Qt.alpha(glanceRoot.accent, 0.3) : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }

        Behavior on border.color {
            ColorAnimation {
                duration: 140
            }
        }
    }

    MouseArea {
        id: toastMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor

        onEntered: {
            if (glanceRoot.stateEngine)
                glanceRoot.stateEngine.pauseNotification();
        }

        onExited: {
            if (glanceRoot.stateEngine)
                glanceRoot.stateEngine.resumeNotification();
        }

        onClicked: {
            if (glanceRoot.manager)
                glanceRoot.manager.dismissLatest();
            if (glanceRoot.stateEngine)
                glanceRoot.stateEngine.showClock();
        }
    }

    RowLayout {
        id: mainLayout
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 12
        spacing: 12

        Rectangle {
            Layout.preferredWidth: 36
            Layout.preferredHeight: 36
            Layout.alignment: Qt.AlignTop
            radius: 10
            color: Qt.alpha(glanceRoot.accent, 0.14)
            border.width: 1
            border.color: Qt.alpha(glanceRoot.accent, 0.28)

            Text {
                anchors.centerIn: parent
                text: glanceRoot.urgent ? "󰀦" : "󰂚"
                color: glanceRoot.accent
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 17
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 4

            RowLayout {
                Layout.fillWidth: true
                spacing: 8

                Text {
                    text: glanceRoot.activeAppName.length > 0 ? glanceRoot.activeAppName.toUpperCase() : "NOTIFICATION"
                    font.family: theme.fontFamily
                    font.pixelSize: 9
                    font.bold: true
                    color: glanceRoot.urgent ? theme.error : Qt.alpha(theme.on_surface_variant, 0.85)
                    font.letterSpacing: 1.1
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Rectangle {
                    visible: glanceRoot.urgent
                    implicitWidth: urgentLabel.implicitWidth + 12
                    implicitHeight: 16
                    radius: 8
                    color: Qt.alpha(theme.error, 0.16)

                    Text {
                        id: urgentLabel
                        anchors.centerIn: parent
                        text: "URGENT"
                        font.family: theme.fontFamily
                        font.pixelSize: 8
                        font.weight: Font.Bold
                        font.letterSpacing: 0.7
                        color: theme.error
                    }
                }
            }

            Text {
                text: glanceRoot.activeSummary
                font.family: theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
                color: theme.on_background
                elide: Text.ElideRight
                maximumLineCount: 1
                Layout.fillWidth: true
            }

            Rectangle {
                visible: glanceRoot.activeBody.length > 0
                Layout.fillWidth: true
                Layout.topMargin: 1
                Layout.bottomMargin: 1
                height: 1
                color: Qt.alpha(theme.surface_variant, 0.4)
            }

            Text {
                visible: glanceRoot.activeBody.length > 0
                text: glanceRoot.activeBody
                font.family: theme.fontFamily
                font.pixelSize: 11
                color: theme.on_surface_variant
                wrapMode: Text.Wrap
                maximumLineCount: 3
                elide: Text.ElideRight
                lineHeight: 1.15
                Layout.fillWidth: true
            }
        }
    }
}
