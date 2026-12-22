import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Item {
    id: root

    property var theme
    property string title
    property string description
    property string value
    property string placeholder: ""
    property bool divider: true

    signal edited(string text)

    width: parent ? parent.width : 0
    height: layout.implicitHeight + 24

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

    ColumnLayout {
        id: layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.leftMargin: 14
        anchors.rightMargin: 14
        anchors.topMargin: 12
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

        TextField {
            id: field

            Layout.fillWidth: true
            Layout.topMargin: 5
            text: root.value
            placeholderText: root.placeholder
            placeholderTextColor: Qt.alpha(root.theme.on_surface_variant, 0.5)
            color: root.theme.on_background
            selectionColor: root.theme.primary
            selectedTextColor: root.theme.on_primary
            font.family: root.theme.fontFamily
            font.pixelSize: 12
            leftPadding: 10
            rightPadding: 10
            topPadding: 7
            bottomPadding: 7
            selectByMouse: true

            onTextEdited: root.edited(text)

            background: Rectangle {
                radius: 8
                color: Qt.alpha(root.theme.background, 0.45)
                border.width: 1
                border.color: field.activeFocus ? root.theme.primary : Qt.alpha(root.theme.surface_variant, 0.55)

                Behavior on border.color {
                    ColorAnimation {
                        duration: 120
                    }
                }
            }
        }
    }
}
