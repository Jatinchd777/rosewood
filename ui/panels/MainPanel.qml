import Quickshell
import QtQuick
import "../../core/Logic/"
import "../../ui/global/"
import "../../core/Managers/"
import "../../core/Shortcuts/"
import "../global/appLauncher/"

PanelWindow {
    id: root

    property var stateEngine
    property var settings
    property bool isFullyLoaded: false

    // The hover dashboard reports its animated size back to the window so the
    // panel can stay small (instead of a 1200x1200 transparent surface).
    property int hoverWidth: 550
    property int hoverHeight: 250
    property bool hoverLoaded: false
    property bool wallpaperLoaded: false
    property bool appLauncherLoaded: false

    ThemeEngine {
        id: theme
        accentOverride: root.settings ? root.settings.themeAccent : ""
        fontFamily: root.settings ? root.settings.themeFontFamily : "JetBrains Mono"
    }

    // Shared with WallpaperFx so both read the same live palette.
    property alias themeEngine: theme

    NotificationManager {
        id: notificationMgr
        stateEngine: root.stateEngine
        settings: root.settings
    }

    mask: Region { item: maskTarget }

    implicitWidth: 1010
    implicitHeight: 600
    exclusiveZone: root.settings ? root.settings.exclusiveZone : 26
    color: "transparent"

    screen: {
        const screens = Quickshell.screens
        if (!root.settings || !root.settings.barScreen || screens.length === 0)
            return screens.length > 0 ? screens[0] : null
        const match = screens.find(s => s.name === root.settings.barScreen)
        return match ?? screens[0]
    }

    anchors {
        top: true
    }
    margins { top: root.settings ? root.settings.marginTop : 5 }

    Component.onCompleted: {
        isFullyLoaded = true
    }

    readonly property var stateRegistry: {
        "clock":         { w: 115, h: 30,  r: 15, modal: false },
        "volume":        { w: 280, h: 30,  r: 15, modal: false },
        "brightness":    { w: 280, h: 30,  r: 15, modal: false },
        "workspace":     { w: 210, h: 30,  r: 15, modal: false },
        "powermenu":     { w: 400, h: 120, r: 20, modal: true },
        "notifications": { w: 400, h: 80,  r: 20, modal: true },
        "wallpaper":     { w: 1000, h: 500, r: 20, modal: true },
        "clipboard":     { w: 550, h: 400, r: 20, modal: true },
        "appLauncher":   { w: 650, h: 500, r: 20, modal: true }
    }

    focusable: stateEngine ? stateRegistry[stateEngine.state]?.modal ?? false : false

    function getLayoutValue(state, key) {
        if (pill.state === "hover") {
            if (key === "w") return root.hoverWidth
            if (key === "h") return root.hoverHeight
            return 20
        }
        if (pill.state === "notifications") {
            if (key === "w")
                return root.settings ? root.settings.notificationWidth : 400
            if (key === "h") {
                return notifWidget.implicitHeight > 80 ? notifWidget.implicitHeight + 10 : 80
            }
        }
        if (pill.state === "clock" && key === "w")
            return root.settings && root.settings.barShowSeconds ? 145 : 115
        if (state === "appLauncher") {
            if (key === "w")
                return root.settings ? root.settings.launcherWidth : 650
            if (key === "h")
                return root.settings ? root.settings.launcherHeight : 500
        }
        if (state === "powermenu" && key === "w") {
            const actionCount = powerMenu ? powerMenu.actions.length : 4
            return Math.max(400, 80 + actionCount * 70)
        }

        const cfg = stateRegistry[state] || stateRegistry["clock"]
        return cfg[key]
    }

    Connections {
        target: root.stateEngine

        function onStateChanged() {
            if (!root.stateEngine)
                return

            if (root.stateEngine.state === "wallpaper")
                root.wallpaperLoaded = true
            else if (root.stateEngine.state === "appLauncher")
                root.appLauncherLoaded = true
        }
    }

    WorkspaceManager {
        id: workspace
        onWorkspaceChanged: {
            if (stateEngine) stateEngine.showWorkspace()
        }
    }

    BrightnessManager {
        id: brightnessManager
        stateEngine: root.stateEngine
    }

    ShortcutManager { id: hotkeys; stateEngine: root.stateEngine }
    IpcManager { id: ipcBridge; stateEngine: root.stateEngine; colorsEngine: theme }

    Item {
        id: maskTarget
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: root.settings ? root.settings.barOffsetX : 0
        anchors.top: parent.top

        width: root.getLayoutValue(pill.state, "w")
        height: root.getLayoutValue(pill.state, "h")
    }

    Rectangle {
        id: pill
        color: Qt.alpha(theme.background, root.settings ? root.settings.backgroundOpacity : 0.65)

        anchors.horizontalCenter: parent.horizontalCenter
        anchors.horizontalCenterOffset: root.settings ? root.settings.barOffsetX : 0
        anchors.top: parent.top

        property bool hoverActive: false
        readonly property bool hoverEnabled: root.settings ? root.settings.barHoverEnabled : true
        readonly property real animationSpeed: root.settings ? root.settings.barAnimationSpeed : 1.0

        function updateHoverState(isHovered) {
            if (!isHovered || !pill.hoverEnabled) {
                hoverDelayTimer.stop()
                pill.hoverActive = false
                return
            }
            const delay = root.settings ? root.settings.barHoverDelay : 0
            if (delay <= 0) {
                hoverDelayTimer.stop()
                pill.hoverActive = true
            } else {
                hoverDelayTimer.restart()
            }
        }

        onHoverActiveChanged: {
            if (root.stateEngine)
                root.stateEngine.panelHovered = pill.hoverActive && pill.hoverEnabled
        }

        onHoverEnabledChanged: pill.updateHoverState(hover.hovered)

        Connections {
            target: root.settings

            function onBarHoverDelayChanged() {
                pill.updateHoverState(hover.hovered)
            }
        }

        Timer {
            id: hoverDelayTimer
            interval: root.settings ? root.settings.barHoverDelay : 0
            repeat: false
            onTriggered: pill.hoverActive = true
        }

        HoverHandler {
            id: hover
            onHoveredChanged: pill.updateHoverState(hovered)
        }

        property string state: {
            const currentState = stateEngine ? stateEngine.state : "clock"
            const isModal = stateRegistry[currentState]?.modal ?? false
            return (pill.hoverActive && pill.hoverEnabled && !isModal) ? "hover" : currentState
        }

        onStateChanged: {
            if (state === "hover")
                root.hoverLoaded = true
        }

        width: root.getLayoutValue(state, "w")
        height: root.getLayoutValue(state, "h")
        radius: root.getLayoutValue(state, "r")

        readonly property bool animationsEnabled: root.isFullyLoaded
            && !(root.settings ? root.settings.barReduceMotion : false)

        Behavior on width {
            enabled: pill.animationsEnabled
            NumberAnimation {
                duration: Math.round(750 * pill.animationSpeed)
                easing.type: Easing.OutQuint
            }
        }

        Behavior on height {
            enabled: pill.animationsEnabled

            NumberAnimation {
                duration: Math.round(550 * pill.animationSpeed)
                easing.type: Easing.OutQuint
            }
        }

        Behavior on radius {
            enabled: pill.animationsEnabled

            NumberAnimation {
                duration: Math.round(500 * pill.animationSpeed)
                easing.type: Easing.OutQuint
            }
        }

        Behavior on color {
            enabled: pill.animationsEnabled

            ColorAnimation {
                duration: Math.round(500 * pill.animationSpeed)
                easing.type: Easing.Linear
            }
        }

        Item {
            anchors.fill: parent
            anchors.margins: 5

            Clock { visible: pill.state === "clock"; settings: root.settings }
            Workspace {
                visible: pill.state === "workspace"
                count: root.settings ? root.settings.workspaceCount : 10
            }
            VolumeBar {
                visible: pill.state === "volume"
                settings: root.settings
            }
            BrightnessBar { visible: pill.state === "brightness" }

            Loader {
                id: hoverLoader
                anchors.fill: parent
                active: root.hoverLoaded
                visible: pill.state === "hover"
                sourceComponent: Component {
                    HoverDashboard {
                        isOpen: pill.state === "hover"
                        notificationManager: notificationMgr
                        settings: root.settings
                        defaultTab: root.settings ? root.settings.defaultDashboardTab : 0
                        onLayoutChanged: (w, h) => {
                            root.hoverWidth = w
                            root.hoverHeight = h
                        }
                    }
                }
            }

            PowerMenu {
                id: powerMenu
                visible: pill.state === "powermenu"
                settings: root.settings
            }
            Notifications {
                id: notifWidget
                visible: pill.state === "notifications"
                stateEngine: root.stateEngine
                manager: notificationMgr
            }

            Loader {
                anchors.fill: parent
                active: root.wallpaperLoaded
                visible: pill.state === "wallpaper"
                sourceComponent: Component {
                    WallpaperPicker {
                        stateEngine: root.stateEngine
                        themeEngine: theme
                        settings: root.settings
                    }
                }
            }

            Loader {
                anchors.fill: parent
                active: root.appLauncherLoaded
                visible: pill.state === "appLauncher"
                sourceComponent: Component {
                    AppLauncher {
                        stateEngine: root.stateEngine
                        columns: root.settings ? root.settings.launcherColumns : 2
                        maxResults: root.settings ? root.settings.launcherMaxResults : 50
                        iconSize: root.settings ? root.settings.launcherIconSize : 32
                        shellCommand: root.settings ? root.settings.launcherShell : "zsh"
                        calcPrefix: root.settings ? root.settings.launcherCalcPrefix : "="
                        cmdPrefix: root.settings ? root.settings.launcherCmdPrefix : ":"
                        excludeApps: root.settings ? root.settings.launcherExcludeApps : ""
                        favorites: root.settings ? root.settings.launcherFavorites : ""
                        onRequestClose: root.stateEngine.showClock()
                    }
                }

                onLoaded: {
                    if (item && item.prepare)
                        item.prepare()
                }
            }

            Clipboard {
                visible: pill.state === "clipboard"
                stateEngine: root.stateEngine
                settings: root.settings
            }
        }
    }
}
