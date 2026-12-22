import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme
    property string icon
    property string title
    property bool checked

    signal toggled(bool checked)

    implicitWidth: 180
    implicitHeight: 58
    radius: 11
    color: root.checked ? (hover.hovered ? Qt.alpha(root.theme.primary, 0.17) : Qt.alpha(root.theme.primary, 0.12)) : (hover.hovered ? Qt.alpha(root.theme.surface_variant, 0.4) : Qt.alpha(root.theme.surface_container, 0.5))
    border.width: 1
    border.color: root.checked ? Qt.alpha(root.theme.primary, 0.42) : Qt.alpha(root.theme.surface_variant, 0.45)
    scale: mouse.pressed ? 0.98 : 1.0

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
        anchors.fill: parent
        anchors.leftMargin: 12
        anchors.rightMargin: 12
        spacing: 10

        Rectangle {
            Layout.preferredWidth: 28
            Layout.preferredHeight: 28
            Layout.alignment: Qt.AlignVCenter
            radius: 8
            color: root.checked ? root.theme.primary : Qt.alpha(root.theme.surface_variant, 0.4)

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }

            Text {
                anchors.centerIn: parent
                text: root.icon
                color: root.checked ? root.theme.on_primary : root.theme.on_surface_variant
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 15

                Behavior on color {
                    ColorAnimation {
                        duration: 140
                    }
                }
            }
        }

        Text {
            Layout.fillWidth: true
            text: root.title
            color: root.checked ? root.theme.on_background : root.theme.on_surface
            font.family: root.theme.fontFamily
            font.pixelSize: 12
            font.weight: Font.DemiBold
            elide: Text.ElideRight

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
        }

        Rectangle {
            id: track

            Layout.preferredWidth: 32
            Layout.preferredHeight: 18
            Layout.alignment: Qt.AlignVCenter
            radius: 9
            color: root.checked ? root.theme.primary : Qt.alpha(root.theme.background, 0.55)
            border.width: 1
            border.color: root.checked ? root.theme.primary : Qt.alpha(root.theme.surface_variant, 0.6)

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

            Rectangle {
                width: 12
                height: 12
                radius: 6
                y: 2
                x: root.checked ? track.width - width - 3 : 3
                color: root.checked ? root.theme.on_primary : root.theme.on_surface_variant

                Behavior on x {
                    NumberAnimation {
                        duration: 160
                        easing.type: Easing.OutCubic
                    }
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
        onClicked: root.toggled(!root.checked)
    }
}
