import QtQuick

Row {
    id: navBar
    property int activeTab: 0
    signal tabChanged(int tab)

    anchors.top: parent.top
    anchors.topMargin: 12
    anchors.horizontalCenter: parent.horizontalCenter
    spacing: 18

    property color accent: theme.primary

    component NavButton: Item {
        id: navButton

        property string icon
        property int tabIndex
        width: 32
        height: 32

        readonly property bool isActive: navBar.activeTab === navButton.tabIndex

        Rectangle {
            anchors.fill: parent
            radius: 10
            color: navButton.isActive ? Qt.alpha(navBar.accent, 0.16) : (navHover.hovered ? Qt.alpha(theme.surface_variant, 0.35) : "transparent")
            scale: navMouse.pressed ? 0.94 : (navHover.hovered ? 1.05 : 1.0)

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }

            Behavior on scale {
                NumberAnimation {
                    duration: 120
                    easing.type: Easing.OutCubic
                }
            }
        }

        Text {
            text: navButton.icon
            font.pixelSize: 15
            font.family: "JetBrains Mono Nerd Font"
            color: navButton.isActive ? navBar.accent : (navHover.hovered ? theme.on_surface : Qt.alpha(theme.on_surface_variant, 0.55))
            anchors.centerIn: parent

            Behavior on color {
                ColorAnimation {
                    duration: 140
                }
            }
        }

        HoverHandler {
            id: navHover
        }

        MouseArea {
            id: navMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: navBar.tabChanged(navButton.tabIndex)
        }
    }

    NavButton {
        icon: "󰕮"
        tabIndex: 0
    }
    NavButton {
        icon: "󰎆"
        tabIndex: 1
    }
    NavButton {
        icon: ""
        tabIndex: 2
    }
    NavButton {
        icon: ""
        tabIndex: 3
    }
}
