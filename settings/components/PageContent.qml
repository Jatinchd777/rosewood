import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

// Shared page frame: header with icon and title, scrollable content below.
Item {
    id: page

    property var theme
    property string icon: ""
    property string title
    property string description
    default property alias content: contentColumn.data

    opacity: StackLayout.isCurrentItem ? 1 : 0

    Behavior on opacity {
        NumberAnimation {
            duration: 180
            easing.type: Easing.OutCubic
        }
    }

    function scrollToTop(): void {
        flick.contentY = 0;
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 30
        anchors.rightMargin: 24
        anchors.topMargin: 26
        anchors.bottomMargin: 22
        spacing: 0

        RowLayout {
            Layout.fillWidth: true
            Layout.bottomMargin: 16
            spacing: 14

            Rectangle {
                visible: page.icon !== ""
                Layout.preferredWidth: 40
                Layout.preferredHeight: 40
                Layout.alignment: Qt.AlignVCenter
                radius: 11
                color: Qt.alpha(page.theme.primary, 0.14)
                border.width: 1
                border.color: Qt.alpha(page.theme.primary, 0.22)

                Text {
                    anchors.centerIn: parent
                    text: page.icon
                    color: page.theme.primary
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 20
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: page.title
                    color: page.theme.on_background
                    font.family: page.theme.fontFamily
                    font.pixelSize: 23
                    font.weight: Font.Bold
                    font.letterSpacing: -0.2
                    elide: Text.ElideRight
                }

                Text {
                    Layout.fillWidth: true
                    text: page.description
                    color: page.theme.on_surface_variant
                    font.family: page.theme.fontFamily
                    font.pixelSize: 12
                    lineHeight: 1.25
                    wrapMode: Text.WordWrap
                }
            }
        }

        Flickable {
            id: flick

            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: contentColumn.height + 16
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded

                contentItem: Rectangle {
                    implicitWidth: 4
                    radius: 2
                    color: Qt.alpha(page.theme.primary, 0.38)
                }

                background: Rectangle {
                    color: "transparent"
                }
            }

            Column {
                id: contentColumn
                width: Math.min(flick.width - 12, 760)
                spacing: 8
            }
        }
    }
}
