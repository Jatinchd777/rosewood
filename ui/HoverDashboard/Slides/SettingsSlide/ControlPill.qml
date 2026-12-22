import QtQuick
import QtQuick.Layouts

// Shared pill used by the quick controls on the dashboard Settings tab.
// Handles hover, press, active colouring, and icon/text typography.
Rectangle {
    id: root

    width: 120
    height: 40
    radius: height / 2

    property string icon
    property string label
    property bool active: false
    property color accent: theme.primary
    property color activeColor: accent
    property color activeContentColor: theme.on_primary
    property color inactiveContentColor: theme.on_surface_variant

    signal clicked(var mouse)
    signal doubleClicked(var mouse)

    color: root.active ? root.activeColor : (hover.hovered ? Qt.alpha(theme.surface_variant, 0.45) : Qt.alpha(theme.surface, 0.4))
    border.width: 1
    border.color: root.active ? root.activeColor : (hover.hovered ? Qt.alpha(theme.primary, 0.35) : Qt.alpha(theme.surface_variant, 0.4))
    scale: mouse.pressed ? 0.97 : 1.0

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

    Behavior on scale {
        NumberAnimation {
            duration: 90
            easing.type: Easing.OutCubic
        }
    }

    RowLayout {
        anchors.centerIn: parent
        spacing: 6

        Text {
            text: root.icon
            color: root.active ? root.activeContentColor : (hover.hovered ? theme.on_background : root.inactiveContentColor)
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 14

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
        }

        Text {
            text: root.label
            color: root.active ? root.activeContentColor : (hover.hovered ? theme.on_background : root.inactiveContentColor)
            font.family: theme.fontFamily
            font.pixelSize: 12
            font.weight: Font.Bold
            font.letterSpacing: 0.2

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
        }
    }

    HoverHandler {
        id: hover
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        cursorShape: Qt.PointingHandCursor
        onClicked: event => root.clicked(event)
        onDoubleClicked: event => root.doubleClicked(event)
    }
}
