pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts

Item {
    id: root

    property var theme
    property string title
    property string description
    property var options: []
    property var values: []
    property var currentValue
    property bool divider: true

    signal selected(var value)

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
            Layout.alignment: Qt.AlignVCenter
            implicitWidth: optionRow.implicitWidth + 6
            implicitHeight: 32
            radius: 9
            color: Qt.alpha(root.theme.background, 0.42)
            border.width: 1
            border.color: Qt.alpha(root.theme.surface_variant, 0.45)

            Row {
                id: optionRow

                anchors.centerIn: parent
                spacing: 2

                Repeater {
                    model: root.options.length

                    Rectangle {
                        id: option

                        required property int index

                        readonly property bool isCurrent: root.values[index] === root.currentValue

                        width: optionLabel.implicitWidth + 20
                        height: 26
                        radius: 7
                        color: option.isCurrent ? root.theme.primary : (optionHover.hovered ? Qt.alpha(root.theme.primary, 0.12) : "transparent")
                        border.width: 1
                        border.color: option.isCurrent ? root.theme.primary : "transparent"

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }

                        Text {
                            id: optionLabel

                            anchors.centerIn: parent
                            text: root.options[option.index]
                            color: option.isCurrent ? root.theme.on_primary : root.theme.on_surface_variant
                            font.family: root.theme.fontFamily
                            font.pixelSize: 11
                            font.weight: option.isCurrent ? Font.DemiBold : Font.Normal
                        }

                        HoverHandler {
                            id: optionHover
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.selected(root.values[option.index])
                        }
                    }
                }
            }
        }
    }
}
