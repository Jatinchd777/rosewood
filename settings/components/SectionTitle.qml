import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property var theme
    property string text

    width: parent ? parent.width : implicitWidth
    height: 32

    RowLayout {
        anchors.fill: parent
        anchors.topMargin: 8
        anchors.bottomMargin: 4
        spacing: 10

        Text {
            text: root.text
            color: root.theme.primary
            font.family: root.theme.fontFamily
            font.pixelSize: 10
            font.weight: Font.Bold
            font.letterSpacing: 1.8
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 1
            color: Qt.alpha(root.theme.surface_variant, 0.22)
        }
    }
}
