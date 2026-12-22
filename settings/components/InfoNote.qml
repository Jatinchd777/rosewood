import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property var theme
    property string text
    property string icon: "󰋽"

    width: parent ? parent.width : implicitWidth
    height: note.implicitHeight + 24
    radius: 12
    color: Qt.alpha(root.theme.surface_container, 0.45)
    border.width: 1
    border.color: Qt.alpha(root.theme.surface_variant, 0.45)

    Rectangle {
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: 10
        anchors.bottomMargin: 10
        width: 3
        radius: 2
        color: root.theme.primary
    }

    RowLayout {
        id: note

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.topMargin: 12
        spacing: 10

        Text {
            Layout.alignment: Qt.AlignTop
            text: root.icon
            color: root.theme.primary
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 14
        }

        Text {
            Layout.fillWidth: true
            text: root.text
            color: root.theme.on_surface_variant
            font.family: root.theme.fontFamily
            font.pixelSize: 11
            lineHeight: 1.3
            wrapMode: Text.WordWrap
        }
    }
}
