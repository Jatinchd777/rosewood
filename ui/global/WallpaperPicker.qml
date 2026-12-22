import QtQuick
import Quickshell
import Quickshell.Io
import "../../core/Shortcuts/"

Item {
    id: root
    anchors.fill: parent

    property var stateEngine
    property var themeEngine
    property var settings

    readonly property string home: Quickshell.env("HOME") || ""
    readonly property string wallpaperDir: settings ? settings.wallpaperDirectoryResolved : home + "/Pictures/wallpapers"
    readonly property real transitionDuration: settings ? settings.wallpaperTransition : 0.75
    readonly property string transitionType: settings ? settings.wallpaperTransitionType : "random"
    readonly property string transitionEffect: settings ? settings.wallpaperEffect : "auto"
    readonly property string resizeMode: settings ? settings.wallpaperResize : "crop"
    readonly property bool generatePalette: settings ? settings.wallpaperGeneratePalette : true
    readonly property int columns: settings ? Math.max(2, settings.wallpaperColumns) : 3
    readonly property string listScript: home + "/.config/quickshell/scripts/ListWallpapers.sh"
    readonly property string applyScript: home + "/.config/quickshell/scripts/ApplyWallpaper.sh"
    readonly property string wallfxScript: home + "/.config/quickshell/scripts/wallfx"

    property var allFiles: []
    property bool loaded: false

    readonly property bool pickerOpen: stateEngine ? stateEngine.state === "wallpaper" : false

    Process {
        id: fetchWallpapers
        command: ["bash", root.listScript, root.wallpaperDir]

        stdout: StdioCollector {
            id: wallpaperCollector
        }

        onExited: {
            root.allFiles = wallpaperCollector.text.trim().split("\n").filter(f => f.length > 0);
            root.loaded = true;
            root.updateModel(root.allFiles);
        }
    }

    // One reusable process; the old code created a new Process via
    // Qt.createQmlObject() on every click and never destroyed it.
    Process {
        id: applyProc
    }

    // The contagion maps are image-independent, so fill the pool while the
    // picker is open instead of making the first click pay for it.
    Process {
        id: poolProc
        command: ["nice", "-n", "15", root.wallfxScript, "pool"]
    }

    WallpaperShortcuts {
        active: root.pickerOpen
        stateEngine: root.stateEngine
        onApplyRequested: fileName => root.applyWallpaper(fileName)
    }

    function updateModel(list) {
        wallpaperModel.clear();
        for (const file of list)
            wallpaperModel.append({
                fileName: file
            });
    }

    function filterModel(query) {
        const filtered = root.allFiles.filter(file => file.toLowerCase().includes(query));
        updateModel(filtered);
    }

    function applyWallpaper(fileName) {
        if (!fileName || applyProc.running)
            return;
        const fullPath = root.wallpaperDir + "/" + fileName;
        applyProc.command = ["bash", root.applyScript, fullPath, String(root.transitionDuration), root.transitionType, root.resizeMode, root.transitionEffect, root.generatePalette ? "true" : "false"];
        applyProc.running = true;

        if (root.themeEngine) {
            root.themeEngine.saveWallpaper(fullPath);
            root.themeEngine.setWallpaper(fullPath);
        }

        // Close immediately: the wallpaper transition has already started and
        // wallust updates the palette in the background.
        if (root.stateEngine)
            root.stateEngine.showClock();
    }

    Component.onCompleted: {
        fetchWallpapers.running = true;
        poolProc.running = true;
    }
    onWallpaperDirChanged: {
        root.loaded = false;
        fetchWallpapers.running = true;
    }

    ListModel {
        id: wallpaperModel
    }

    Rectangle {
        id: searchBar
        width: parent.width - 300
        height: 40
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: 10
        color: searchInput.activeFocus ? Qt.alpha(theme.surface, 0.55) : Qt.alpha(theme.surface, 0.4)
        radius: 10
        border.color: searchInput.activeFocus ? Qt.alpha(theme.primary, 0.55) : Qt.alpha(theme.surface_variant, 0.4)
        focus: true
        border.width: 1

        Behavior on color {
            ColorAnimation {
                duration: 140
            }
        }

        Behavior on border.color {
            ColorAnimation {
                duration: 140
            }
        }

        Text {
            anchors.left: parent.left
            anchors.leftMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            text: "󰍉"
            color: theme.on_surface_variant
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 15
        }

        TextInput {
            id: searchInput
            anchors.fill: parent
            anchors.leftMargin: 36
            anchors.rightMargin: 12
            color: theme.on_background
            selectionColor: theme.primary
            selectedTextColor: theme.on_primary
            font.pixelSize: 14
            font.family: theme.fontFamily
            verticalAlignment: TextInput.AlignVCenter

            Text {
                text: "Search wallpapers..."
                color: Qt.alpha(theme.on_surface_variant, 0.6)
                font.pixelSize: 14
                font.family: theme.fontFamily
                anchors.fill: parent
                verticalAlignment: Text.AlignVCenter
                visible: searchInput.text.length === 0
            }
            onTextChanged: root.filterModel(text.toLowerCase())
        }
    }

    Item {
        id: emptyState
        anchors.top: searchBar.bottom
        anchors.topMargin: 10
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 3
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        visible: wallpaperModel.count === 0

        Column {
            anchors.centerIn: parent
            spacing: 8

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 56
                height: 56
                radius: 16
                color: Qt.alpha(theme.surface, 0.4)
                border.width: 1
                border.color: Qt.alpha(theme.surface_variant, 0.3)

                Text {
                    anchors.centerIn: parent
                    text: root.loaded ? "󰸉" : "󰑐"
                    color: Qt.alpha(theme.on_surface_variant, 0.55)
                    font.family: "JetBrains Mono Nerd Font"
                    font.pixelSize: 24
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: !root.loaded ? "Scanning wallpapers..." : (root.allFiles.length === 0 ? "No wallpapers found" : "No wallpapers match your search")
                color: theme.on_surface
                font.family: theme.fontFamily
                font.pixelSize: 12
                font.weight: Font.DemiBold
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.loaded
                text: root.allFiles.length === 0 ? root.wallpaperDir : "Press Escape to clear the search."
                color: theme.on_surface_variant
                font.family: theme.fontFamily
                font.pixelSize: 11
                elide: Text.ElideMiddle
                width: Math.min(implicitWidth, parent.parent.width - 80)
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }

    GridView {
        id: grid
        focus: true
        visible: wallpaperModel.count > 0
        anchors.top: searchBar.bottom
        anchors.topMargin: 10
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 3
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.leftMargin: 10
        anchors.rightMargin: 10

        maximumFlickVelocity: 2500
        flickDeceleration: 1500
        cacheBuffer: 1500
        highlightMoveDuration: 250

        cellWidth: width / root.columns
        cellHeight: 140
        clip: true
        model: wallpaperModel

        delegate: Rectangle {
            id: container
            width: grid.cellWidth - 1
            height: 137
            radius: 12
            color: "transparent"
            border.color: mouseArea.containsMouse ? theme.primary : "transparent"
            border.width: 2
            clip: true
            scale: mouseArea.pressed ? 0.96 : (mouseArea.containsMouse ? 1.015 : 1.0)

            Behavior on scale {
                NumberAnimation {
                    duration: 150
                    easing.type: Easing.OutQuint
                }
            }

            Rectangle {
                anchors.fill: parent
                anchors.margins: 3
                color: "transparent"
                radius: 10
                clip: true

                Image {
                    anchors.fill: parent
                    source: "file://" + root.wallpaperDir + "/" + fileName
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: 330
                    sourceSize.height: 140
                    clip: true
                }
            }

            MouseArea {
                id: mouseArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.applyWallpaper(fileName)
            }
        }
    }
}
