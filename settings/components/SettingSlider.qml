import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Item {
    id: root

    property var theme
    property string title
    property string description
    property real from: 0
    property real to: 100
    property real stepSize: 1
    property real value: 0
    property int decimals: 0
    property string suffix: ""
    property string valueText: ""
    property bool divider: true

    signal moved(real value)

    function stepped(v) {
        if (root.stepSize <= 0)
            return v;
        const steps = Math.round((v - root.from) / root.stepSize);
        return Math.min(root.to, Math.max(root.from, root.from + steps * root.stepSize));
    }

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
        spacing: 3

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                Layout.fillWidth: true
                text: root.title
                color: root.theme.on_background
                font.family: root.theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Rectangle {
                Layout.alignment: Qt.AlignVCenter
                implicitWidth: valueLabel.implicitWidth + 16
                implicitHeight: 22
                radius: 6
                color: Qt.alpha(root.theme.primary, 0.12)

                Text {
                    id: valueLabel

                    anchors.centerIn: parent
                    text: root.valueText !== "" ? root.valueText : Number(root.value).toFixed(root.decimals) + root.suffix
                    color: root.theme.primary
                    font.family: root.theme.fontFamily
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }
            }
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

        Slider {
            id: slider

            Layout.fillWidth: true
            Layout.topMargin: 1
            topPadding: 8
            bottomPadding: 8
            from: root.from
            to: root.to
            stepSize: root.stepSize
            snapMode: Slider.SnapAlways
            value: root.value

            onMoved: root.moved(root.stepped(value))

            background: Rectangle {
                x: slider.leftPadding
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                width: slider.availableWidth
                height: 4
                radius: 2
                color: Qt.alpha(root.theme.surface_variant, 0.45)

                Rectangle {
                    width: slider.visualPosition * parent.width
                    height: parent.height
                    radius: 2
                    color: root.theme.primary
                }
            }

            handle: Rectangle {
                x: slider.leftPadding + slider.visualPosition * (slider.availableWidth - width)
                y: slider.topPadding + slider.availableHeight / 2 - height / 2
                implicitWidth: 14
                implicitHeight: 14
                radius: 7
                color: root.theme.primary
                border.width: 2
                border.color: root.theme.background
            }
        }
    }
}
