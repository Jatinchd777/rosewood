import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme
    property string text
    property string icon: ""
    property bool primary: false
    property bool danger: false

    readonly property bool filled: root.primary || root.danger
    readonly property color baseColor: root.danger ? root.theme.error : root.theme.primary
    readonly property color contentColor: root.filled ? (root.danger ? root.theme.on_error : root.theme.on_primary) : (hover.hovered ? root.theme.primary : root.theme.on_surface)

    signal clicked

    implicitWidth: content.implicitWidth + 30
    implicitHeight: 34
    radius: 9
    color: root.filled ? (mouse.pressed ? Qt.alpha(root.baseColor, 0.82) : (hover.hovered ? Qt.alpha(root.baseColor, 0.92) : root.baseColor)) : (hover.hovered ? Qt.alpha(root.theme.primary, 0.16) : Qt.alpha(root.theme.surface_container, 0.45))
    border.width: 1
    border.color: root.filled ? root.baseColor : (hover.hovered ? Qt.alpha(root.theme.primary, 0.4) : Qt.alpha(root.theme.surface_variant, 0.4))
    scale: mouse.pressed ? 0.97 : 1.0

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
        id: content

        anchors.centerIn: parent
        spacing: 7

        Text {
            visible: root.icon !== ""
            text: root.icon
            color: root.contentColor
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 12

            Behavior on color {
                ColorAnimation {
                    duration: 120
                }
            }
        }

        Text {
            text: root.text
            color: root.contentColor
            font.family: root.theme.fontFamily
            font.pixelSize: 11
            font.weight: Font.DemiBold

            Behavior on color {
                ColorAnimation {
                    duration: 120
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
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
