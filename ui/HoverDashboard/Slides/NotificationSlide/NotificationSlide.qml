import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell

Item {
    id: root
    implicitWidth: 350
    implicitHeight: 450

    property var manager

    property color accent: theme.primary

    function clearAll() {
        if (root.manager)
            root.manager.clearAll();
    }

    function dismissAt(index) {
        if (root.manager)
            root.manager.dismissAt(index);
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            // Text {
            //     text: "Notifications"
            //     color: theme.on_background
            //     font.family: theme.fontFamily
            //     font.pixelSize: 13
            //     font.weight: Font.DemiBold
            // }
            //
            // Rectangle {
            //     implicitWidth: notifCountLabel.implicitWidth + 14
            //     implicitHeight: 20
            //     radius: 6
            //     color: Qt.alpha(theme.surface_variant, 0.35)
            //
            //     Text {
            //         id: notifCountLabel
            //         anchors.centerIn: parent
            //         text: root.manager ? root.manager.count : 0
            //         color: theme.on_surface_variant
            //         font.family: theme.fontFamily
            //         font.pixelSize: 10
            //         font.weight: Font.DemiBold
            //     }
            // }

            Item {
                Layout.fillWidth: true
            }

            Rectangle {
                id: clearButton

                readonly property bool canClear: root.manager && root.manager.count > 0

                implicitWidth: clearRow.implicitWidth + 20
                implicitHeight: 28
                radius: 8
                opacity: canClear ? 1.0 : 0.45
                color: canClear && clearMouse.containsMouse ? Qt.alpha(theme.error, 0.14) : Qt.alpha(theme.surface, 0.4)
                border.width: 1
                border.color: canClear && clearMouse.containsMouse ? Qt.alpha(theme.error, 0.35) : Qt.alpha(theme.surface_variant, 0.35)
                scale: clearMouse.pressed ? 0.96 : 1.0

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
                    id: clearRow
                    anchors.centerIn: parent
                    spacing: 5

                    Text {
                        text: "󰎟"
                        color: clearButton.canClear ? theme.on_surface : theme.on_surface_variant
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: 12
                    }

                    Text {
                        text: "Clear all"
                        color: clearButton.canClear ? theme.on_surface : theme.on_surface_variant
                        font.family: theme.fontFamily
                        font.pixelSize: 10
                        font.weight: Font.DemiBold
                    }
                }

                MouseArea {
                    id: clearMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (clearButton.canClear)
                            root.clearAll();
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors.centerIn: parent
                visible: !root.manager || root.manager.count === 0
                spacing: 8

                Rectangle {
                    Layout.alignment: Qt.AlignCenter
                    width: 56
                    height: 56
                    radius: 16
                    color: Qt.alpha(theme.surface, 0.4)
                    border.width: 1
                    border.color: Qt.alpha(theme.surface_variant, 0.3)

                    Text {
                        anchors.centerIn: parent
                        text: "󰂛"
                        font.family: "JetBrains Mono Nerd Font"
                        font.weight: Font.DemiBold
                        font.pixelSize: 26
                        color: Qt.alpha(theme.on_surface_variant, 0.5)
                    }
                }

                Text {
                    text: "No notifications"
                    font.family: theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: theme.on_surface
                    Layout.alignment: Qt.AlignCenter
                }

                Text {
                    text: "New notifications will appear here."
                    font.family: theme.fontFamily
                    font.pixelSize: 11
                    color: theme.on_surface_variant
                    Layout.alignment: Qt.AlignCenter
                }
            }

            ListView {
                id: notificationListView
                anchors.fill: parent
                model: root.manager ? root.manager.history : null
                spacing: 8
                clip: true
                visible: !!(root.manager && root.manager.count > 0)

                delegate: Rectangle {
                    id: notifCard
                    width: notificationListView.width
                    height: model.isExpanded ? cardLayout.implicitHeight + 20 : 70
                    color: cardHover.hovered ? Qt.alpha(theme.surface_variant, 0.4) : Qt.alpha(theme.surface, 0.4)
                    radius: 10
                    border.color: cardHover.hovered ? Qt.alpha(accent, 0.4) : Qt.alpha(theme.surface_variant, 0.35)
                    border.width: 1
                    clip: true

                    Behavior on height {
                        NumberAnimation {
                            duration: 350
                            easing.type: Easing.OutQuint
                        }
                    }

                    Behavior on color {
                        ColorAnimation {
                            duration: 150
                        }
                    }

                    Behavior on border.color {
                        ColorAnimation {
                            duration: 150
                        }
                    }

                    HoverHandler {
                        id: cardHover
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            if (root.manager)
                                root.manager.history.setProperty(index, "isExpanded", !model.isExpanded);
                        }
                    }

                    RowLayout {
                        id: cardLayout
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 10
                        spacing: 12

                        Rectangle {
                            width: 4
                            Layout.fillHeight: true
                            radius: 2
                            color: model.notifUrgency === 2 ? theme.error : accent
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 8

                                Text {
                                    text: model.notifSummary
                                    font.family: theme.fontFamily
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: theme.on_surface
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: model.notifAppName
                                    font.family: theme.fontFamily
                                    font.pixelSize: 10
                                    color: theme.on_surface_variant
                                }
                            }

                            Text {
                                text: model.notifBody
                                font.family: theme.fontFamily
                                font.pixelSize: 11
                                color: theme.on_surface_variant
                                Layout.fillWidth: true
                                wrapMode: Text.WordWrap
                                maximumLineCount: model.isExpanded ? 100 : 2
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            width: 26
                            height: 26
                            radius: 8
                            Layout.alignment: Qt.AlignVCenter
                            color: deleteMouse.containsMouse ? Qt.alpha(theme.error, 0.14) : "transparent"

                            Behavior on color {
                                ColorAnimation {
                                    duration: 120
                                }
                            }

                            Text {
                                anchors.centerIn: parent
                                text: "󰅖"
                                font.family: "JetBrains Mono Nerd Font"
                                font.pixelSize: 13
                                color: deleteMouse.containsMouse ? theme.error : theme.on_surface_variant

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 120
                                    }
                                }
                            }

                            MouseArea {
                                id: deleteMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: Qt.PointingHandCursor
                                onClicked: root.dismissAt(index)
                            }
                        }
                    }
                }
            }
        }
    }
}
