import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property var theme
    property string title
    property string description
    property bool checked
    property bool divider: true

    signal toggled(bool checked)

    width: parent ? parent.width : 0
    height: layout.implicitHeight + 24

    Rectangle {
        anchors.fill: parent
        anchors.margins: 4
        radius: 8
        color: hover.hovered ? Qt.alpha(root.theme.primary, 0.06) : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: 120
            }
        }
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        height: 1
        color: Qt.alpha(root.theme.surface_variant, 0.25)
        visible: root.divider
    }

    RowLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.topMargin: 12
        spacing: 14

        ColumnLayout {
            Layout.fillWidth: true
            spacing: 2

            Text {
                Layout.fillWidth: true
                text: root.title
                color: root.theme.on_background
                font.family: root.theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Text {
                Layout.fillWidth: true
                visible: text !== ""
                text: root.description
                color: root.theme.on_surface_variant
                font.family: root.theme.fontFamily
                font.pixelSize: 11
                lineHeight: 1.25
                wrapMode: Text.WordWrap
            }
        }

        Rectangle {
            id: track

            Layout.alignment: Qt.AlignVCenter
            implicitWidth: 40
            implicitHeight: 22
            radius: 11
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
                width: 16
                height: 16
                radius: 8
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
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        onClicked: root.toggled(!root.checked)
    }
}
