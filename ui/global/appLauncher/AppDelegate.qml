import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Widgets

Item {
    id: delegateRoot
    width: Math.floor(launcherRoot.absoluteGridWidth / Math.max(1, launcherRoot.columns))
    height: Math.max(52, launcherRoot.iconSize + 20)

    required property var modelData
    required property int index

    readonly property bool isCurrent: delegateRoot.GridView.isCurrentItem
    readonly property bool isHovered: hoverArea.containsMouse

    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        radius: 8
        color: delegateRoot.isCurrent ? colorAccent : (delegateRoot.isHovered ? Qt.alpha(theme.surface_variant, 0.35) : "transparent")
        border.color: delegateRoot.isCurrent ? colorAccent : (delegateRoot.isHovered ? Qt.alpha(colorAccent, 0.28) : "transparent")
        border.width: 1
        scale: hoverArea.pressed ? 0.97 : 1.0

        Behavior on color {
            ColorAnimation {
                duration: 120
            }
        }

        Behavior on border.color {
            ColorAnimation {
                duration: 120
            }
        }

        Behavior on scale {
            NumberAnimation {
                duration: 90
                easing.type: Easing.OutCubic
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 8
            spacing: 12

            IconImage {
                id: appIcon
                Layout.preferredWidth: launcherRoot.iconSize
                Layout.preferredHeight: launcherRoot.iconSize

                source: Quickshell.iconPath(delegateRoot.modelData.icon ? delegateRoot.modelData.icon : "application-x-executable", "application-x-executable")

                asynchronous: true
            }

            Text {
                text: delegateRoot.modelData.name
                color: delegateRoot.isCurrent ? theme.on_primary : theme.on_surface
                font.family: theme.fontFamily
                font.pixelSize: 13
                font.weight: delegateRoot.isCurrent ? Font.DemiBold : Font.Normal
                Layout.fillWidth: true
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
        }
    }

    MouseArea {
        id: hoverArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: launcherRoot.launch(delegateRoot.modelData)
        onEntered: delegateRoot.GridView.view.currentIndex = delegateRoot.index
    }
}
