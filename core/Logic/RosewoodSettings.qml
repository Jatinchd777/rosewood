import QtQuick
import Quickshell
import Quickshell.Io

// Shared user settings store. The main shell instantiates this read-only and
// reacts to file changes; settings/settings.qml instantiates it writeable and
// saves through the same FileView. Keeping the schema here means there is only
// one place that knows how settings.json maps to QML properties.
Item {
    id: root

    property bool writeable: false

    readonly property string home: Quickshell.env("HOME") || ""
    property string path: home + "/.config/quickshell/settings.json"

    // Dashboard
    property string clockFormat: "12h"
    property bool showSeconds: true
    property bool showDate: true
    property string dateFormat: "long"
    property string customDateFormat: "yyyy-MM-dd"
    property string weatherLocation: "Chandigarh"
    property string weatherUnit: "metric"
    property bool showWeather: true
    property int weatherRefresh: 30
    property int defaultDashboardTab: 0
    property bool showCpu: true
    property bool showRam: true
    property bool showPing: true
    property bool showBattery: true
    property bool showWifi: true
    property bool showUser: true
    property bool showHost: true
    property string pingTarget: "1.1.1.1"
    property int pingInterval: 5
    property int cpuInterval: 1
    property int ramInterval: 3
    property bool mediaMarquee: true
    property real mediaVolumeStep: 0.05

    // Bar
    property int marginTop: 5
    property int exclusiveZone: 26
    property real backgroundOpacity: 0.65
    property int statusDuration: 1000
    property int workspaceCount: 10
    property string barScreen: ""
    property int barOffsetX: 0
    property bool barShowSeconds: false
    property bool barHoverEnabled: true
    property bool barReduceMotion: false
    property int barHoverDelay: 0
    property real barAnimationSpeed: 1.0

    // Launcher
    property int launcherColumns: 2
    property int launcherMaxResults: 50
    property int launcherIconSize: 32
    property string launcherShell: "zsh"
    property string launcherCalcPrefix: "="
    property string launcherCmdPrefix: ":"
    property string launcherExcludeApps: ""
    property int launcherWidth: 650
    property int launcherHeight: 500
    property string launcherFavorites: ""

    // Wallpaper
    property string wallpaperDirectory: "~/Pictures/wallpapers"
    property real wallpaperTransition: 0.75
    property string wallpaperTransitionType: "random"
    property string wallpaperResize: "crop"
    property string wallpaperEffect: "auto"
    property bool wallpaperGeneratePalette: true
    property int wallpaperColumns: 3

    // Notifications
    property int notificationTimeout: 3000
    property bool keepExpiredNotifications: true
    property bool doNotDisturb: false
    property int notificationHistoryLimit: 50
    property int notificationWidth: 400
    property bool notificationExpanded: true
    property bool notificationPersist: false

    // Lock screen
    property string lockMonitor: "eDP-1"
    property bool lockUseScreenshot: true
    property int lockBlur: 32
    property real lockDim: 0.45
    property string lockClockFormat: "24h"
    property string lockDateFormat: "long"
    property bool lockShowDate: true
    property bool lockShowUser: true
    property bool lockShowHint: true
    property string lockHintText: "PRESS ANY KEY TO UNLOCK"
    property string lockPasswordPlaceholder: "Password..."
    property int lockHideTimeout: 4000

    // Quick settings / controls tab
    property bool controlsShowBluetooth: true
    property bool controlsShowNetwork: true
    property bool controlsShowNightLight: true
    property bool controlsShowAwake: true
    property bool controlsShowAeroplane: true
    property bool controlsShowPowerProfile: true
    property bool controlsShowMicrophone: true
    property bool controlsShowScreenshot: true
    property bool controlsShowScreenRecord: true
    property int controlsNightLightTemp: 4500
    property string controlsRecordDirectory: "~/Videos"
    property string controlsScreenshotScript: "~/.config/hypr/scripts/ScreenShot.sh"
    property int controlsRecordFps: 60
    property bool controlsRecordAudio: true
    property bool controlsVolumeSound: true
    property string controlsVolumeSoundScript: "~/.config/hypr/scripts/Sounds.sh"

    // Clipboard
    property int clipboardHistoryLimit: 20
    property bool clipboardWatchImages: true
    property bool clipboardPersist: false

    // Power menu
    property bool powerShowPower: true
    property bool powerShowReboot: true
    property bool powerShowSuspend: true
    property bool powerShowHibernate: false
    property bool powerShowLock: true
    property bool powerShowLogout: false
    property bool powerConfirm: false

    // Theme
    property string themeAccent: ""
    property string themeFontFamily: "JetBrains Mono"

    readonly property string wallpaperDirectoryResolved: root.resolvePath(root.wallpaperDirectory)
    readonly property bool pendingSave: saveTimer.running

    property bool loaded: false
    property bool applying: false
    property string parseError: ""
    property int saveRevision: 0

    signal saved()

    function resolvePath(value) {
        if (!value)
            return ""
        if (value === "~")
            return root.home
        if (value.startsWith("~/"))
            return root.home + value.substring(1)
        return value
    }

    function objectOr(value, fallback) {
        return value && typeof value === "object" ? value : fallback
    }

    function stringOr(value, fallback) {
        return typeof value === "string" && value.trim().length > 0 ? value : fallback
    }

    function stringOrEmpty(value, fallback) {
        return typeof value === "string" ? value : fallback
    }

    function boolOr(value, fallback) {
        return typeof value === "boolean" ? value : fallback
    }

    function numberOr(value, fallback, minimum, maximum) {
        const number = Number(value)
        if (!isFinite(number))
            return fallback
        return Math.min(maximum, Math.max(minimum, number))
    }

    function enumOr(value, allowed, fallback) {
        return allowed.indexOf(value) !== -1 ? value : fallback
    }

    function apply(source) {
        if (!source || source.trim() === "") {
            root.parseError = ""
            root.loaded = true
            // The settings app creates the file with defaults on first run.
            if (root.writeable)
                root.save()
            return
        }

        let data
        try {
            data = JSON.parse(source)
        } catch (error) {
            root.parseError = "settings.json is not valid JSON: " + error
            root.loaded = true
            return
        }

        const dashboard = root.objectOr(data.dashboard, {})
        const bar = root.objectOr(data.bar, {})
        const launcher = root.objectOr(data.launcher, {})
        const wallpaper = root.objectOr(data.wallpaper, {})
        const notifications = root.objectOr(data.notifications, {})
        const lock = root.objectOr(data.lock, {})
        const controls = root.objectOr(data.controls, {})
        const clipboard = root.objectOr(data.clipboard, {})
        const power = root.objectOr(data.power, {})
        const theme = root.objectOr(data.theme, {})

        root.applying = true

        root.clockFormat = root.enumOr(dashboard.clockFormat, ["12h", "24h"], "12h")
        root.showSeconds = root.boolOr(dashboard.showSeconds, true)
        root.showDate = root.boolOr(dashboard.showDate, true)
        root.dateFormat = root.enumOr(dashboard.dateFormat, ["long", "short", "iso", "custom"], "long")
        root.customDateFormat = root.stringOr(dashboard.customDateFormat, "yyyy-MM-dd")
        root.weatherLocation = root.stringOr(dashboard.weatherLocation, "Chandigarh")
        root.weatherUnit = root.enumOr(dashboard.weatherUnit, ["metric", "imperial"], "metric")
        root.showWeather = root.boolOr(dashboard.showWeather, true)
        root.weatherRefresh = Math.round(root.numberOr(dashboard.weatherRefreshMinutes, 30, 5, 120))
        root.defaultDashboardTab = Math.round(root.numberOr(dashboard.defaultDashboardTab, 0, 0, 3))
        root.showCpu = root.boolOr(dashboard.showCpu, true)
        root.showRam = root.boolOr(dashboard.showRam, true)
        root.showPing = root.boolOr(dashboard.showPing, true)
        root.showBattery = root.boolOr(dashboard.showBattery, true)
        root.showWifi = root.boolOr(dashboard.showWifi, true)
        root.showUser = root.boolOr(dashboard.showUser, true)
        root.showHost = root.boolOr(dashboard.showHost, true)
        root.pingTarget = root.stringOr(dashboard.pingTarget, "1.1.1.1")
        root.pingInterval = Math.round(root.numberOr(dashboard.pingIntervalSeconds, 5, 1, 60))
        root.cpuInterval = Math.round(root.numberOr(dashboard.cpuIntervalSeconds, 1, 1, 10))
        root.ramInterval = Math.round(root.numberOr(dashboard.ramIntervalSeconds, 3, 1, 30))
        root.mediaMarquee = root.boolOr(dashboard.mediaMarquee, true)
        root.mediaVolumeStep = root.numberOr(dashboard.mediaVolumeStep, 0.05, 0.01, 0.2)

        root.marginTop = Math.round(root.numberOr(bar.marginTop, 5, 0, 40))
        root.exclusiveZone = Math.round(root.numberOr(bar.exclusiveZone, 26, 0, 80))
        root.backgroundOpacity = root.numberOr(bar.backgroundOpacity, 0.65, 0.2, 1)
        root.statusDuration = Math.round(root.numberOr(bar.statusDuration, 1000, 500, 5000))
        root.workspaceCount = Math.round(root.numberOr(bar.workspaceCount, 10, 1, 10))
        root.barScreen = root.stringOrEmpty(bar.screen, "")
        root.barOffsetX = Math.round(root.numberOr(bar.offsetX, 0, -500, 500))
        root.barShowSeconds = root.boolOr(bar.showSeconds, false)
        root.barHoverEnabled = root.boolOr(bar.hoverEnabled, true)
        root.barReduceMotion = root.boolOr(bar.reduceMotion, false)
        root.barHoverDelay = Math.round(root.numberOr(bar.hoverDelayMs, 0, 0, 1000))
        root.barAnimationSpeed = root.numberOr(bar.animationSpeed, 1.0, 0.25, 2.0)

        root.launcherColumns = Math.round(root.numberOr(launcher.columns, 2, 1, 4))
        root.launcherMaxResults = Math.round(root.numberOr(launcher.maxResults, 50, 5, 100))
        root.launcherIconSize = Math.round(root.numberOr(launcher.iconSize, 32, 20, 48))
        root.launcherShell = root.stringOr(launcher.shell, "zsh")
        root.launcherCalcPrefix = root.stringOrEmpty(launcher.calcPrefix, "=")
        root.launcherCmdPrefix = root.stringOrEmpty(launcher.cmdPrefix, ":")
        root.launcherExcludeApps = root.stringOrEmpty(launcher.excludeApps, "")
        root.launcherWidth = Math.round(root.numberOr(launcher.width, 650, 400, 1000))
        root.launcherHeight = Math.round(root.numberOr(launcher.height, 500, 300, 800))
        root.launcherFavorites = root.stringOrEmpty(launcher.favorites, "")

        root.wallpaperDirectory = root.stringOr(wallpaper.directory, "~/Pictures/wallpapers")
        root.wallpaperTransition = root.numberOr(wallpaper.transitionDuration, 0.75, 0, 2)
        root.wallpaperTransitionType = root.enumOr(wallpaper.transitionType, ["random", "fade", "wipe", "grow", "wave"], "random")
        root.wallpaperResize = root.enumOr(wallpaper.resizeMode, ["crop", "fit", "stretch", "no"], "crop")
        root.wallpaperEffect = root.enumOr(wallpaper.effect, ["auto", "contagion", "outline", "classic"], "auto")
        root.wallpaperGeneratePalette = root.boolOr(wallpaper.generatePalette, true)
        root.wallpaperColumns = Math.round(root.numberOr(wallpaper.columns, 3, 2, 5))

        root.notificationTimeout = Math.round(root.numberOr(notifications.toastTimeout, 3000, 1000, 30000))
        root.keepExpiredNotifications = root.boolOr(notifications.keepExpired, true)
        root.doNotDisturb = root.boolOr(notifications.doNotDisturb, false)
        root.notificationHistoryLimit = Math.round(root.numberOr(notifications.historyLimit, 50, 10, 200))
        root.notificationWidth = Math.round(root.numberOr(notifications.width, 400, 300, 600))
        root.notificationExpanded = root.boolOr(notifications.defaultExpanded, true)
        root.notificationPersist = root.boolOr(notifications.persistHistory, false)

        root.lockMonitor = root.stringOr(lock.monitor, "eDP-1")
        root.lockUseScreenshot = root.boolOr(lock.useScreenshot, true)
        root.lockBlur = Math.round(root.numberOr(lock.blur, 32, 0, 64))
        root.lockDim = root.numberOr(lock.dim, 0.45, 0, 0.85)
        root.lockClockFormat = root.enumOr(lock.clockFormat, ["24h", "12h"], "24h")
        root.lockDateFormat = root.enumOr(lock.dateFormat, ["long", "short", "iso"], "long")
        root.lockShowDate = root.boolOr(lock.showDate, true)
        root.lockShowUser = root.boolOr(lock.showUser, true)
        root.lockShowHint = root.boolOr(lock.showHint, true)
        root.lockHintText = root.stringOr(lock.hintText, "PRESS ANY KEY TO UNLOCK")
        root.lockPasswordPlaceholder = root.stringOr(lock.passwordPlaceholder, "Password...")
        root.lockHideTimeout = Math.round(root.numberOr(lock.hideTimeout, 4000, 1000, 10000))

        root.controlsShowBluetooth = root.boolOr(controls.showBluetooth, true)
        root.controlsShowNetwork = root.boolOr(controls.showNetwork, true)
        root.controlsShowNightLight = root.boolOr(controls.showNightLight, true)
        root.controlsShowAwake = root.boolOr(controls.showAwake, true)
        root.controlsShowAeroplane = root.boolOr(controls.showAeroplane, true)
        root.controlsShowPowerProfile = root.boolOr(controls.showPowerProfile, true)
        root.controlsShowMicrophone = root.boolOr(controls.showMicrophone, true)
        root.controlsShowScreenshot = root.boolOr(controls.showScreenshot, true)
        root.controlsShowScreenRecord = root.boolOr(controls.showScreenRecord, true)
        root.controlsNightLightTemp = Math.round(root.numberOr(controls.nightLightTemperature, 4500, 2000, 6500))
        root.controlsRecordDirectory = root.stringOr(controls.recordDirectory, "~/Videos")
        root.controlsScreenshotScript = root.stringOr(controls.screenshotScript, "~/.config/hypr/scripts/ScreenShot.sh")
        root.controlsRecordFps = Math.round(root.numberOr(controls.recordFps, 60, 15, 120))
        root.controlsRecordAudio = root.boolOr(controls.recordAudio, true)
        root.controlsVolumeSound = root.boolOr(controls.volumeSound, true)
        root.controlsVolumeSoundScript = root.stringOr(controls.volumeSoundScript, "~/.config/hypr/scripts/Sounds.sh")

        root.clipboardHistoryLimit = Math.round(root.numberOr(clipboard.historyLimit, 20, 5, 100))
        root.clipboardWatchImages = root.boolOr(clipboard.watchImages, true)
        root.clipboardPersist = root.boolOr(clipboard.persist, false)

        root.powerShowPower = root.boolOr(power.showPower, true)
        root.powerShowReboot = root.boolOr(power.showReboot, true)
        root.powerShowSuspend = root.boolOr(power.showSuspend, true)
        root.powerShowHibernate = root.boolOr(power.showHibernate, false)
        root.powerShowLock = root.boolOr(power.showLock, true)
        root.powerShowLogout = root.boolOr(power.showLogout, false)
        root.powerConfirm = root.boolOr(power.confirm, false)

        const accent = root.stringOrEmpty(theme.accent, "")
        root.themeAccent = /^#[0-9a-fA-F]{6}$/.test(accent) ? accent : ""
        root.themeFontFamily = root.stringOr(theme.fontFamily, "JetBrains Mono")

        root.applying = false
        root.parseError = ""
        root.loaded = true
    }

    function toObject() {
        return {
            "version": 1,
            "dashboard": {
                "clockFormat": root.clockFormat,
                "showSeconds": root.showSeconds,
                "showDate": root.showDate,
                "dateFormat": root.dateFormat,
                "customDateFormat": root.customDateFormat,
                "weatherLocation": root.weatherLocation,
                "weatherUnit": root.weatherUnit,
                "showWeather": root.showWeather,
                "weatherRefreshMinutes": root.weatherRefresh,
                "defaultDashboardTab": root.defaultDashboardTab,
                "showCpu": root.showCpu,
                "showRam": root.showRam,
                "showPing": root.showPing,
                "showBattery": root.showBattery,
                "showWifi": root.showWifi,
                "showUser": root.showUser,
                "showHost": root.showHost,
                "pingTarget": root.pingTarget,
                "pingIntervalSeconds": root.pingInterval,
                "cpuIntervalSeconds": root.cpuInterval,
                "ramIntervalSeconds": root.ramInterval,
                "mediaMarquee": root.mediaMarquee,
                "mediaVolumeStep": root.mediaVolumeStep
            },
            "bar": {
                "marginTop": root.marginTop,
                "exclusiveZone": root.exclusiveZone,
                "backgroundOpacity": root.backgroundOpacity,
                "statusDuration": root.statusDuration,
                "workspaceCount": root.workspaceCount,
                "screen": root.barScreen,
                "offsetX": root.barOffsetX,
                "showSeconds": root.barShowSeconds,
                "hoverEnabled": root.barHoverEnabled,
                "reduceMotion": root.barReduceMotion,
                "hoverDelayMs": root.barHoverDelay,
                "animationSpeed": root.barAnimationSpeed
            },
            "launcher": {
                "columns": root.launcherColumns,
                "maxResults": root.launcherMaxResults,
                "iconSize": root.launcherIconSize,
                "shell": root.launcherShell,
                "calcPrefix": root.launcherCalcPrefix,
                "cmdPrefix": root.launcherCmdPrefix,
                "excludeApps": root.launcherExcludeApps,
                "width": root.launcherWidth,
                "height": root.launcherHeight,
                "favorites": root.launcherFavorites
            },
            "wallpaper": {
                "directory": root.wallpaperDirectory,
                "transitionDuration": root.wallpaperTransition,
                "transitionType": root.wallpaperTransitionType,
                "resizeMode": root.wallpaperResize,
                "effect": root.wallpaperEffect,
                "generatePalette": root.wallpaperGeneratePalette,
                "columns": root.wallpaperColumns
            },
            "notifications": {
                "toastTimeout": root.notificationTimeout,
                "keepExpired": root.keepExpiredNotifications,
                "doNotDisturb": root.doNotDisturb,
                "historyLimit": root.notificationHistoryLimit,
                "width": root.notificationWidth,
                "defaultExpanded": root.notificationExpanded,
                "persistHistory": root.notificationPersist
            },
            "lock": {
                "monitor": root.lockMonitor,
                "useScreenshot": root.lockUseScreenshot,
                "blur": root.lockBlur,
                "dim": root.lockDim,
                "clockFormat": root.lockClockFormat,
                "dateFormat": root.lockDateFormat,
                "showDate": root.lockShowDate,
                "showUser": root.lockShowUser,
                "showHint": root.lockShowHint,
                "hintText": root.lockHintText,
                "passwordPlaceholder": root.lockPasswordPlaceholder,
                "hideTimeout": root.lockHideTimeout
            },
            "controls": {
                "showBluetooth": root.controlsShowBluetooth,
                "showNetwork": root.controlsShowNetwork,
                "showNightLight": root.controlsShowNightLight,
                "showAwake": root.controlsShowAwake,
                "showAeroplane": root.controlsShowAeroplane,
                "showPowerProfile": root.controlsShowPowerProfile,
                "showMicrophone": root.controlsShowMicrophone,
                "showScreenshot": root.controlsShowScreenshot,
                "showScreenRecord": root.controlsShowScreenRecord,
                "nightLightTemperature": root.controlsNightLightTemp,
                "recordDirectory": root.controlsRecordDirectory,
                "screenshotScript": root.controlsScreenshotScript,
                "recordFps": root.controlsRecordFps,
                "recordAudio": root.controlsRecordAudio,
                "volumeSound": root.controlsVolumeSound,
                "volumeSoundScript": root.controlsVolumeSoundScript
            },
            "clipboard": {
                "historyLimit": root.clipboardHistoryLimit,
                "watchImages": root.clipboardWatchImages,
                "persist": root.clipboardPersist
            },
            "power": {
                "showPower": root.powerShowPower,
                "showReboot": root.powerShowReboot,
                "showSuspend": root.powerShowSuspend,
                "showHibernate": root.powerShowHibernate,
                "showLock": root.powerShowLock,
                "showLogout": root.powerShowLogout,
                "confirm": root.powerConfirm
            },
            "theme": {
                "accent": root.themeAccent,
                "fontFamily": root.themeFontFamily
            }
        }
    }

    function save() {
        if (!root.writeable || !root.loaded)
            return

        file.setText(JSON.stringify(root.toObject(), null, 2) + "\n")
        root.saveRevision++
        root.saved()
    }

    function scheduleSave() {
        if (!root.writeable || !root.loaded || root.applying)
            return
        saveTimer.restart()
    }

    function resetDefaults() {
        root.applying = true

        root.clockFormat = "12h"
        root.showSeconds = true
        root.showDate = true
        root.dateFormat = "long"
        root.customDateFormat = "yyyy-MM-dd"
        root.weatherLocation = "Chandigarh"
        root.weatherUnit = "metric"
        root.showWeather = true
        root.weatherRefresh = 30
        root.defaultDashboardTab = 0
        root.showCpu = true
        root.showRam = true
        root.showPing = true
        root.showBattery = true
        root.showWifi = true
        root.showUser = true
        root.showHost = true
        root.pingTarget = "1.1.1.1"
        root.pingInterval = 5
        root.cpuInterval = 1
        root.ramInterval = 3
        root.mediaMarquee = true
        root.mediaVolumeStep = 0.05
        root.marginTop = 5
        root.exclusiveZone = 26
        root.backgroundOpacity = 0.65
        root.statusDuration = 1000
        root.workspaceCount = 10
        root.barScreen = ""
        root.barOffsetX = 0
        root.barShowSeconds = false
        root.barHoverEnabled = true
        root.barReduceMotion = false
        root.barHoverDelay = 0
        root.barAnimationSpeed = 1.0
        root.launcherColumns = 2
        root.launcherMaxResults = 50
        root.launcherIconSize = 32
        root.launcherShell = "zsh"
        root.launcherCalcPrefix = "="
        root.launcherCmdPrefix = ":"
        root.launcherExcludeApps = ""
        root.launcherWidth = 650
        root.launcherHeight = 500
        root.launcherFavorites = ""
        root.wallpaperDirectory = "~/Pictures/wallpapers"
        root.wallpaperTransition = 0.75
        root.wallpaperTransitionType = "random"
        root.wallpaperResize = "crop"
        root.wallpaperEffect = "auto"
        root.wallpaperGeneratePalette = true
        root.wallpaperColumns = 3
        root.notificationTimeout = 3000
        root.keepExpiredNotifications = true
        root.doNotDisturb = false
        root.notificationHistoryLimit = 50
        root.notificationWidth = 400
        root.notificationExpanded = true
        root.notificationPersist = false
        root.lockMonitor = "eDP-1"
        root.lockUseScreenshot = true
        root.lockBlur = 32
        root.lockDim = 0.45
        root.lockClockFormat = "24h"
        root.lockDateFormat = "long"
        root.lockShowDate = true
        root.lockShowUser = true
        root.lockShowHint = true
        root.lockHintText = "PRESS ANY KEY TO UNLOCK"
        root.lockPasswordPlaceholder = "Password..."
        root.lockHideTimeout = 4000
        root.controlsShowBluetooth = true
        root.controlsShowNetwork = true
        root.controlsShowNightLight = true
        root.controlsShowAwake = true
        root.controlsShowAeroplane = true
        root.controlsShowPowerProfile = true
        root.controlsShowMicrophone = true
        root.controlsShowScreenshot = true
        root.controlsShowScreenRecord = true
        root.controlsNightLightTemp = 4500
        root.controlsRecordDirectory = "~/Videos"
        root.controlsScreenshotScript = "~/.config/hypr/scripts/ScreenShot.sh"
        root.controlsRecordFps = 60
        root.controlsRecordAudio = true
        root.controlsVolumeSound = true
        root.controlsVolumeSoundScript = "~/.config/hypr/scripts/Sounds.sh"
        root.clipboardHistoryLimit = 20
        root.clipboardWatchImages = true
        root.clipboardPersist = false
        root.powerShowPower = true
        root.powerShowReboot = true
        root.powerShowSuspend = true
        root.powerShowHibernate = false
        root.powerShowLock = true
        root.powerShowLogout = false
        root.powerConfirm = false
        root.themeAccent = ""
        root.themeFontFamily = "JetBrains Mono"

        root.applying = false
        root.save()
    }

    onClockFormatChanged: root.scheduleSave()
    onShowSecondsChanged: root.scheduleSave()
    onShowDateChanged: root.scheduleSave()
    onDateFormatChanged: root.scheduleSave()
    onWeatherLocationChanged: root.scheduleSave()
    onWeatherUnitChanged: root.scheduleSave()
    onShowWeatherChanged: root.scheduleSave()
    onWeatherRefreshChanged: root.scheduleSave()
    onDefaultDashboardTabChanged: root.scheduleSave()
    onMarginTopChanged: root.scheduleSave()
    onExclusiveZoneChanged: root.scheduleSave()
    onBackgroundOpacityChanged: root.scheduleSave()
    onStatusDurationChanged: root.scheduleSave()
    onWorkspaceCountChanged: root.scheduleSave()
    onLauncherColumnsChanged: root.scheduleSave()
    onLauncherMaxResultsChanged: root.scheduleSave()
    onLauncherIconSizeChanged: root.scheduleSave()
    onWallpaperDirectoryChanged: root.scheduleSave()
    onWallpaperTransitionChanged: root.scheduleSave()
    onWallpaperTransitionTypeChanged: root.scheduleSave()
    onWallpaperResizeChanged: root.scheduleSave()
    onWallpaperEffectChanged: root.scheduleSave()
    onNotificationTimeoutChanged: root.scheduleSave()
    onKeepExpiredNotificationsChanged: root.scheduleSave()
    onDoNotDisturbChanged: root.scheduleSave()
    onNotificationHistoryLimitChanged: root.scheduleSave()
    onLockMonitorChanged: root.scheduleSave()
    onLockUseScreenshotChanged: root.scheduleSave()
    onLockBlurChanged: root.scheduleSave()
    onLockDimChanged: root.scheduleSave()
    onShowCpuChanged: root.scheduleSave()
    onShowRamChanged: root.scheduleSave()
    onShowPingChanged: root.scheduleSave()
    onShowBatteryChanged: root.scheduleSave()
    onShowWifiChanged: root.scheduleSave()
    onShowUserChanged: root.scheduleSave()
    onShowHostChanged: root.scheduleSave()
    onPingTargetChanged: root.scheduleSave()
    onPingIntervalChanged: root.scheduleSave()
    onBarScreenChanged: root.scheduleSave()
    onBarOffsetXChanged: root.scheduleSave()
    onBarShowSecondsChanged: root.scheduleSave()
    onLauncherShellChanged: root.scheduleSave()
    onLauncherCalcPrefixChanged: root.scheduleSave()
    onLauncherCmdPrefixChanged: root.scheduleSave()
    onLauncherExcludeAppsChanged: root.scheduleSave()
    onWallpaperGeneratePaletteChanged: root.scheduleSave()
    onWallpaperColumnsChanged: root.scheduleSave()
    onNotificationWidthChanged: root.scheduleSave()
    onNotificationExpandedChanged: root.scheduleSave()
    onLockClockFormatChanged: root.scheduleSave()
    onLockShowDateChanged: root.scheduleSave()
    onLockShowUserChanged: root.scheduleSave()
    onLockShowHintChanged: root.scheduleSave()
    onLockHideTimeoutChanged: root.scheduleSave()
    onControlsShowBluetoothChanged: root.scheduleSave()
    onControlsShowNetworkChanged: root.scheduleSave()
    onControlsShowNightLightChanged: root.scheduleSave()
    onControlsShowAwakeChanged: root.scheduleSave()
    onControlsShowAeroplaneChanged: root.scheduleSave()
    onControlsShowPowerProfileChanged: root.scheduleSave()
    onControlsShowMicrophoneChanged: root.scheduleSave()
    onControlsShowScreenshotChanged: root.scheduleSave()
    onControlsShowScreenRecordChanged: root.scheduleSave()
    onControlsNightLightTempChanged: root.scheduleSave()
    onControlsRecordDirectoryChanged: root.scheduleSave()
    onControlsScreenshotScriptChanged: root.scheduleSave()
    onControlsVolumeSoundChanged: root.scheduleSave()
    onControlsVolumeSoundScriptChanged: root.scheduleSave()
    onClipboardHistoryLimitChanged: root.scheduleSave()
    onClipboardWatchImagesChanged: root.scheduleSave()
    onPowerShowPowerChanged: root.scheduleSave()
    onPowerShowRebootChanged: root.scheduleSave()
    onPowerShowSuspendChanged: root.scheduleSave()
    onPowerShowLockChanged: root.scheduleSave()
    onPowerShowLogoutChanged: root.scheduleSave()
    onPowerConfirmChanged: root.scheduleSave()
    onThemeAccentChanged: root.scheduleSave()
    onCustomDateFormatChanged: root.scheduleSave()
    onBarHoverEnabledChanged: root.scheduleSave()
    onBarReduceMotionChanged: root.scheduleSave()
    onLauncherWidthChanged: root.scheduleSave()
    onLauncherHeightChanged: root.scheduleSave()
    onLockDateFormatChanged: root.scheduleSave()
    onLockHintTextChanged: root.scheduleSave()
    onLockPasswordPlaceholderChanged: root.scheduleSave()
    onControlsRecordFpsChanged: root.scheduleSave()
    onControlsRecordAudioChanged: root.scheduleSave()
    onClipboardPersistChanged: root.scheduleSave()
    onPowerShowHibernateChanged: root.scheduleSave()
    onThemeFontFamilyChanged: root.scheduleSave()
    onCpuIntervalChanged: root.scheduleSave()
    onRamIntervalChanged: root.scheduleSave()
    onMediaMarqueeChanged: root.scheduleSave()
    onMediaVolumeStepChanged: root.scheduleSave()
    onBarHoverDelayChanged: root.scheduleSave()
    onBarAnimationSpeedChanged: root.scheduleSave()
    onLauncherFavoritesChanged: root.scheduleSave()
    onNotificationPersistChanged: root.scheduleSave()

    Timer {
        id: saveTimer
        interval: 250
        onTriggered: root.save()
    }

    FileView {
        id: file
        path: root.path
        printErrors: false
        watchChanges: true
        onFileChanged: file.reload()
        onTextChanged: root.apply(file.text())
    }
}
