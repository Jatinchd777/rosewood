pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import "../components/"

PageContent {
    id: page

    property var settings

    readonly property var accentPresets: [
        {
            name: "Rosewood",
            value: "#d97757"
        },
        {
            name: "Amber",
            value: "#e0a458"
        },
        {
            name: "Sage",
            value: "#8fb996"
        },
        {
            name: "Sky",
            value: "#6fa8dc"
        },
        {
            name: "Violet",
            value: "#b18cff"
        }
    ]

    icon: "󰏘"
    title: "Theme"
    description: "Accent override and typography layered over the wallpaper palette."

    Rectangle {
        width: parent ? parent.width : 0
        height: preview.implicitHeight + 28
        radius: 12
        color: Qt.alpha(page.theme.surface_container, 0.5)
        border.width: 1
        border.color: Qt.alpha(page.theme.surface_variant, 0.45)

        RowLayout {
            id: preview

            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            spacing: 12

            Rectangle {
                Layout.preferredWidth: 34
                Layout.preferredHeight: 34
                radius: 10
                color: page.theme.primary

                Text {
                    anchors.centerIn: parent
                    text: "󰣇"
                    color: page.theme.on_primary
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 18
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 2

                Text {
                    Layout.fillWidth: true
                    text: page.settings.themeAccent === "" ? "Following wallpaper palette" : "Custom accent " + page.settings.themeAccent
                    color: page.theme.on_background
                    font.family: page.theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Text {
                    Layout.fillWidth: true
                    text: "12:30  ·  The quick brown fox  ·  0123456789"
                    color: page.theme.on_surface_variant
                    font.family: page.theme.fontFamily
                    font.pixelSize: 11
                    elide: Text.ElideRight
                }
            }

            Rectangle {
                Layout.preferredWidth: 44
                Layout.preferredHeight: 22
                radius: 11
                color: page.theme.primary

                Text {
                    anchors.centerIn: parent
                    text: "Aa"
                    color: page.theme.on_primary
                    font.family: page.theme.fontFamily
                    font.pixelSize: 10
                    font.weight: Font.Bold
                }
            }
        }
    }

    SectionTitle {
        theme: page.theme
        text: "ACCENT"
    }

    SettingGroup {
        theme: page.theme

        SettingText {
            theme: page.theme
            title: "Accent colour"
            description: "Hex colour such as #d97757, or leave empty to follow the wallust palette."
            divider: false
            value: page.settings.themeAccent
            placeholder: "#rrggbb"
            onEdited: text => {
                const value = text.trim();
                if (value === "")
                    page.settings.themeAccent = "";
                else if (/^#[0-9a-fA-F]{6}$/.test(value))
                    page.settings.themeAccent = value;
            }
        }

        Item {
            width: parent ? parent.width : 0
            height: presetColumn.implicitHeight + 24

            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                height: 1
                color: Qt.alpha(page.theme.surface_variant, 0.25)
            }

            ColumnLayout {
                id: presetColumn

                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                anchors.topMargin: 12
                spacing: 8

                Text {
                    Layout.fillWidth: true
                    text: "Presets"
                    color: page.theme.on_background
                    font.family: page.theme.fontFamily
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10

                    Rectangle {
                        id: autoChip

                        readonly property bool active: page.settings.themeAccent === ""

                        Layout.preferredHeight: 28
                        Layout.preferredWidth: autoLabel.implicitWidth + 28
                        radius: 8
                        color: autoChip.active ? Qt.alpha(page.theme.primary, 0.16) : (autoHover.hovered ? Qt.alpha(page.theme.surface_variant, 0.35) : Qt.alpha(page.theme.background, 0.3))
                        border.width: 1
                        border.color: autoChip.active ? Qt.alpha(page.theme.primary, 0.45) : Qt.alpha(page.theme.surface_variant, 0.35)

                        Behavior on color {
                            ColorAnimation {
                                duration: 120
                            }
                        }

                        Row {
                            anchors.centerIn: parent
                            spacing: 6

                            Text {
                                text: "󰸉"
                                color: autoChip.active ? page.theme.primary : page.theme.on_surface_variant
                                font.family: "JetBrains Mono Nerd Font"
                                font.pixelSize: 12
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Text {
                                id: autoLabel

                                text: "Wallpaper"
                                color: autoChip.active ? page.theme.on_background : page.theme.on_surface_variant
                                font.family: page.theme.fontFamily
                                font.pixelSize: 11
                                font.weight: autoChip.active ? Font.DemiBold : Font.Normal
                                anchors.verticalCenter: parent.verticalCenter
                            }
                        }

                        HoverHandler {
                            id: autoHover
                        }

                        MouseArea {
                            anchors.fill: parent
                            cursorShape: Qt.PointingHandCursor
                            onClicked: page.settings.themeAccent = ""
                        }
                    }

                    Repeater {
                        model: page.accentPresets

                        Rectangle {
                            id: swatch

                            required property var modelData
                            readonly property bool active: page.settings.themeAccent.toLowerCase() === modelData.value.toLowerCase()

                            Layout.preferredWidth: 28
                            Layout.preferredHeight: 28
                            Layout.alignment: Qt.AlignVCenter
                            radius: 14
                            color: modelData.value
                            border.width: swatch.active ? 2 : 1
                            border.color: swatch.active ? page.theme.on_background : Qt.alpha(page.theme.on_background, 0.15)
                            scale: swatchHover.hovered ? 1.12 : 1.0

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 120
                                    easing.type: Easing.OutCubic
                                }
                            }

                            HoverHandler {
                                id: swatchHover
                            }

                            MouseArea {
                                anchors.fill: parent
                                cursorShape: Qt.PointingHandCursor
                                onClicked: page.settings.themeAccent = swatch.modelData.value
                            }
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }
                }
            }
        }
    }

    InfoNote {
        theme: page.theme
        icon: "󰏘"
        text: "The accent is used for highlights across the pill, dashboard, launcher, settings window, and lock screen. Choose Wallpaper to restore wallpaper colours."
    }

    SectionTitle {
        theme: page.theme
        text: "TYPOGRAPHY"
    }

    SettingGroup {
        theme: page.theme

        SettingText {
            theme: page.theme
            title: "Font family"
            description: "Font used for text throughout the shell, dashboard, and settings window. Icons keep their Nerd Font."
            divider: false
            value: page.settings.themeFontFamily
            placeholder: "JetBrains Mono"
            onEdited: text => {
                const value = text.trim();
                if (value.length > 0)
                    page.settings.themeFontFamily = value;
            }
        }
    }

    InfoNote {
        theme: page.theme
        icon: "󰉼"
        text: "Wallpaper palette generation can be turned off on the Wallpaper page."
    }
}
