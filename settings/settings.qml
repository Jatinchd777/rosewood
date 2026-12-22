pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "./core/Logic/"
import "./components/"
import "./pages/"

FloatingWindow {
    id: window

    visible: true
    title: "Rosewood Settings"
    color: "transparent"
    implicitWidth: 1020
    implicitHeight: 720
    minimumSize.width: 860
    minimumSize.height: 560

    ThemeEngine {
        id: colors
        accentOverride: store.themeAccent
        fontFamily: store.themeFontFamily
    }

    RosewoodSettings {
        id: store
        writeable: true
    }

    property int currentPage: 0
    property bool confirmReset: false

    readonly property var pages: [
        {
            icon: "󰕮",
            label: "Dashboard",
            section: "SHELL"
        },
        {
            icon: "󰍹",
            label: "Bar",
            section: "SHELL"
        },
        {
            icon: "󰀻",
            label: "Launcher",
            section: "SHELL"
        },
        {
            icon: "󰸉",
            label: "Wallpaper",
            section: "SHELL"
        },
        {
            icon: "󰂚",
            label: "Notifications",
            section: "SHELL"
        },
        {
            icon: "󰌾",
            label: "Lock Screen",
            section: "SHELL"
        },
        {
            icon: "󰒓",
            label: "Controls",
            section: "SYSTEM"
        },
        {
            icon: "󰅍",
            label: "Clipboard",
            section: "SYSTEM"
        },
        {
            icon: "󰐥",
            label: "Power Menu",
            section: "SYSTEM"
        },
        {
            icon: "󰏘",
            label: "Theme",
            section: "SYSTEM"
        }
    ]

    readonly property string statusText: store.parseError !== "" ? "Invalid JSON" : (store.pendingSave ? "Saving…" : "Saved")

    readonly property color statusColor: store.parseError !== "" ? colors.error : (store.pendingSave ? colors.on_surface_variant : colors.primary)
    // // Wayland clients cannot float, place, or raise themselves. Hyprland owns
    // that, so reapply the floating geometry whenever the window is shown.
    readonly property string placeScript: (Quickshell.env("HOME") || "") + "/.config/quickshell/settings/place.sh"

    function placeSelf(): void {
        if (window.visible)
            Quickshell.execDetached(["bash", window.placeScript]);
    }

    function showAndFocus(): void {
        window.visible = true;
        window.resetPages();
        placeTimer.restart();
    }

    function resetPages(): void {
        for (let i = 0; i < pagesStack.children.length; i++) {
            const page = pagesStack.children[i];
            if (page.scrollToTop)
                page.scrollToTop();
        }
    }

    Timer {
        id: placeTimer
        interval: 100
        onTriggered: window.placeSelf()
    }

    IpcHandler {
        target: "settings"

        function open(): void {
            window.showAndFocus();
        }

        function hide(): void {
            window.visible = false;
        }

        function toggle(): void {
            if (window.visible)
                window.visible = false;
            else
                window.showAndFocus();
        }

        function page(index: int): void {
            if (index >= 0 && index < window.pages.length)
                window.currentPage = index;
        }

        function reset(): void {
            store.resetDefaults();
        }
    }

    Shortcut {
        sequence: "Ctrl+Q"
        onActivated: Qt.quit()
    }

    Shortcut {
        sequence: "Escape"
        enabled: window.confirmReset
        onActivated: window.confirmReset = false
    }

    onClosed: Qt.quit()

    // Same surface treatment as the top pill: the palette background at the
    // shared bar opacity, so the desktop shows through the settings window at
    // exactly the same strength as the rest of rosewood.
    Rectangle {
        id: surface

        anchors.fill: parent
        radius: 20
        color: Qt.alpha(colors.background, store.backgroundOpacity)
        border.width: 1
        border.color: Qt.alpha(colors.surface_variant, 0.35)

        Behavior on color {
            ColorAnimation {
                duration: 200
            }
        }

        RowLayout {
            anchors.fill: parent
            anchors.margins: 1
            spacing: 0

            Item {
                Layout.preferredWidth: 224
                Layout.fillHeight: true

                Rectangle {
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    width: 1
                    color: Qt.alpha(colors.surface_variant, 0.25)
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 16
                    anchors.rightMargin: 16
                    anchors.topMargin: 18
                    anchors.bottomMargin: 16
                    spacing: 4

                    RowLayout {
                        Layout.fillWidth: true
                        Layout.bottomMargin: 20
                        spacing: 12

                        Rectangle {
                            Layout.preferredWidth: 38
                            Layout.preferredHeight: 38
                            radius: 11
                            color: colors.primary

                            Text {
                                anchors.centerIn: parent
                                text: "󰣇"
                                color: colors.on_primary
                                font.family: "JetBrains Mono Nerd Font"
                                font.pixelSize: 21
                            }
                        }

                        ColumnLayout {
                            spacing: 0

                            Text {
                                text: "rosewood"
                                color: colors.on_background
                                font.family: colors.fontFamily
                                font.pixelSize: 16
                                font.weight: Font.Bold
                                font.letterSpacing: -0.3
                            }

                            Text {
                                text: "settings"
                                color: colors.on_surface_variant
                                font.family: colors.fontFamily
                                font.pixelSize: 10
                                font.letterSpacing: 1.4
                            }
                        }
                    }

                    Flickable {
                        id: navFlick

                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        contentWidth: width
                        contentHeight: navColumn.implicitHeight
                        boundsBehavior: Flickable.StopAtBounds
                        interactive: contentHeight > height

                        ScrollBar.vertical: ScrollBar {
                            id: navScroll

                            policy: navFlick.contentHeight > navFlick.height ? ScrollBar.AsNeeded : ScrollBar.AlwaysOff
                            width: 4

                            contentItem: Rectangle {
                                implicitWidth: 4
                                radius: 2
                                color: Qt.alpha(colors.primary, 0.45)
                                visible: navScroll.size < 1.0
                            }
                        }

                        ColumnLayout {
                            id: navColumn

                            width: navFlick.width - 6
                            spacing: 2

                            Repeater {
                                model: window.pages

                                ColumnLayout {
                                    id: navItem

                                    required property var modelData
                                    required property int index

                                    Layout.fillWidth: true
                                    spacing: 2

                                    Text {
                                        visible: navItem.index === 0 || window.pages[navItem.index - 1].section !== navItem.modelData.section
                                        Layout.topMargin: navItem.index === 0 ? 0 : 10
                                        Layout.leftMargin: 12
                                        Layout.bottomMargin: 3
                                        text: navItem.modelData.section
                                        color: Qt.alpha(colors.on_surface_variant, 0.55)
                                        font.family: colors.fontFamily
                                        font.pixelSize: 9
                                        font.weight: Font.Bold
                                        font.letterSpacing: 1.5
                                    }

                                    SidebarButton {
                                        Layout.fillWidth: true
                                        theme: colors
                                        icon: navItem.modelData.icon
                                        label: navItem.modelData.label
                                        active: window.currentPage === navItem.index
                                        onClicked: window.currentPage = navItem.index
                                    }
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 30
                        radius: 8
                        color: Qt.alpha(colors.surface_container, 0.45)
                        border.width: 1
                        border.color: Qt.alpha(colors.surface_variant, 0.4)

                        Row {
                            anchors.centerIn: parent
                            spacing: 7

                            Rectangle {
                                width: 6
                                height: 6
                                radius: 3
                                anchors.verticalCenter: parent.verticalCenter
                                color: window.statusColor

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 160
                                    }
                                }
                            }

                            Text {
                                text: window.statusText
                                color: window.statusColor
                                font.family: colors.fontFamily
                                font.pixelSize: 10
                                font.weight: Font.DemiBold

                                Behavior on color {
                                    ColorAnimation {
                                        duration: 160
                                    }
                                }
                            }
                        }

                        HoverHandler {
                            id: statusHover
                        }

                        ToolTip.visible: statusHover.hovered
                        ToolTip.delay: 400
                        ToolTip.text: store.parseError !== "" ? store.parseError : store.path
                    }

                    Text {
                        Layout.fillWidth: true
                        Layout.topMargin: 2
                        text: "settings.json"
                        color: Qt.alpha(colors.on_surface_variant, 0.7)
                        font.family: colors.fontFamily
                        font.pixelSize: 10
                        elide: Text.ElideMiddle

                        HoverHandler {
                            id: pathHover
                        }

                        ToolTip.visible: pathHover.hovered
                        ToolTip.delay: 400
                        ToolTip.text: store.path
                    }

                    ActionButton {
                        Layout.fillWidth: true
                        Layout.topMargin: 6
                        theme: colors
                        icon: "󰑐"
                        text: "Reset defaults"
                        onClicked: window.confirmReset = true
                    }

                    ActionButton {
                        Layout.fillWidth: true
                        theme: colors
                        icon: "󰅖"
                        text: "Close"
                        onClicked: Qt.quit()
                    }
                }
            }

            StackLayout {
                id: pagesStack

                Layout.fillWidth: true
                Layout.fillHeight: true
                currentIndex: window.currentPage
                onCurrentIndexChanged: window.resetPages()

                DashboardPage {
                    theme: colors
                    settings: store
                }

                BarPage {
                    theme: colors
                    settings: store
                }

                LauncherPage {
                    theme: colors
                    settings: store
                }

                WallpaperPage {
                    theme: colors
                    settings: store
                }

                NotificationsPage {
                    theme: colors
                    settings: store
                }

                LockPage {
                    theme: colors
                    settings: store
                }

                ControlsPage {
                    theme: colors
                    settings: store
                }

                ClipboardPage {
                    theme: colors
                    settings: store
                }

                PowerPage {
                    theme: colors
                    settings: store
                }

                ThemePage {
                    theme: colors
                    settings: store
                }
            }
        }

        Rectangle {
            anchors.fill: parent
            z: 100
            visible: opacity > 0
            opacity: window.confirmReset ? 1 : 0
            radius: surface.radius
            color: Qt.alpha("#000000", 0.45)

            Behavior on opacity {
                NumberAnimation {
                    duration: 160
                    easing.type: Easing.OutCubic
                }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: window.confirmReset = false
            }

            Rectangle {
                id: resetDialog

                anchors.centerIn: parent
                width: 400
                height: resetLayout.implicitHeight + 40
                radius: 14
                color: Qt.alpha(colors.background, 0.96)
                border.width: 1
                border.color: Qt.alpha(colors.surface_variant, 0.4)
                opacity: window.confirmReset ? 1 : 0
                scale: window.confirmReset ? 1 : 0.96

                Behavior on opacity {
                    NumberAnimation {
                        duration: 160
                        easing.type: Easing.OutCubic
                    }
                }

                Behavior on scale {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }
                }

                MouseArea {
                    anchors.fill: parent
                }

                ColumnLayout {
                    id: resetLayout

                    anchors.fill: parent
                    anchors.margins: 20
                    spacing: 10

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12

                        Rectangle {
                            Layout.preferredWidth: 34
                            Layout.preferredHeight: 34
                            radius: 10
                            color: Qt.alpha(colors.error, 0.16)

                            Text {
                                anchors.centerIn: parent
                                text: "󰀪"
                                color: colors.error
                                font.family: "JetBrains Mono Nerd Font"
                                font.pixelSize: 17
                            }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 1

                            Text {
                                Layout.fillWidth: true
                                text: "Reset settings?"
                                color: colors.on_background
                                font.family: colors.fontFamily
                                font.pixelSize: 17
                                font.weight: Font.Bold
                            }

                            Text {
                                Layout.fillWidth: true
                                text: "All values return to their defaults. This cannot be undone."
                                color: colors.on_surface_variant
                                font.family: colors.fontFamily
                                font.pixelSize: 11
                                lineHeight: 1.25
                                wrapMode: Text.WordWrap
                            }
                        }
                    }

                    RowLayout {
                        Layout.alignment: Qt.AlignRight
                        Layout.topMargin: 8
                        spacing: 8

                        ActionButton {
                            theme: colors
                            text: "Cancel"
                            onClicked: window.confirmReset = false
                        }

                        ActionButton {
                            theme: colors
                            text: "Reset defaults"
                            icon: "󰑐"
                            danger: true
                            onClicked: {
                                store.resetDefaults();
                                window.confirmReset = false;
                            }
                        }
                    }
                }
            }
        }
    }
}
