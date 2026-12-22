// AppLauncher.qml
import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../../core/Shortcuts/"
import "AppEngine.js" as AppEngine

Item {
    id: launcherRoot
    anchors.fill: parent
    implicitWidth: 560
    implicitHeight: 450

    property int absoluteGridWidth: width - 32
    property int columns: 2
    property int maxResults: 50
    property int iconSize: 32
    property string shellCommand: "zsh"
    property string calcPrefix: "="
    property string cmdPrefix: ":"
    property string excludeApps: ""
    property string favorites: ""
    property var stateEngine
    signal requestClose

    readonly property bool isCalcMode: root.calcPrefix.length > 0 && searchInput.text.startsWith(root.calcPrefix)
    readonly property bool isCmdMode: root.cmdPrefix.length > 0 && searchInput.text.startsWith(root.cmdPrefix)

    property color colorBg: theme.background
    property color colorBorder: "transparent"
    property color colorFg: theme.on_background
    property color colorAccent: theme.primary
    property color colorMuted: theme.on_surface_variant

    property string calcResult: ""

    readonly property string query: searchInput.text
    readonly property bool searchHasFocus: searchInput.activeFocus
    readonly property int appCount: filteredApps.length
    readonly property bool isCurrentItemValid: appsGrid.currentIndex >= 0 && appsGrid.currentIndex < filteredApps.length

    // DesktopEntries.applications is Quickshell's built-in desktop entry index.
    // It only contains visible applications (no Hidden/NoDisplay entries), so
    // there is no need to parse .desktop files ourselves.
    readonly property var filteredApps: {
        const needle = launcherRoot.query.trim().toLowerCase();
        const excluded = launcherRoot.excludeApps.split(",").map(name => name.trim().toLowerCase()).filter(name => name.length > 0);

        // Entries without an Exec command cannot be launched by
        // DesktopEntry.execute() (for example DBusActivatable-only entries).
        const apps = DesktopEntries.applications.values.filter(app => {
            if (app.command.length === 0)
                return false;
            if (excluded.indexOf(app.name.toLowerCase()) !== -1)
                return false;
            return needle === "" || app.name.toLowerCase().includes(needle);
        });

        const favoriteNames = launcherRoot.favorites.split(",").map(name => name.trim().toLowerCase()).filter(name => name.length > 0);
        const favoriteRank = name => {
            const index = favoriteNames.indexOf(name);
            return index === -1 ? favoriteNames.length : index;
        };

        apps.sort((a, b) => {
            const aName = a.name.toLowerCase();
            const bName = b.name.toLowerCase();
            const aRank = favoriteRank(aName);
            const bRank = favoriteRank(bName);
            if (aRank !== bRank)
                return aRank - bRank;
            return aName < bName ? -1 : (aName > bName ? 1 : 0);
        });

        // Keep the full list while browsing, but cap search matches so a
        // single letter does not render hundreds of rows.
        return needle === "" ? apps : apps.slice(0, Math.max(1, launcherRoot.maxResults));
    }

    LauncherShortcuts {
        stateEngine: launcherRoot.stateEngine
        launcher: launcherRoot
    }

    function launch(entry) {
        if (!entry)
            return;
        entry.execute();
        searchInput.clear();
        launcherRoot.requestClose();
    }

    function launchCurrent() {
        if (launcherRoot.isCalcMode || launcherRoot.isCmdMode)
            return;
        if (!launcherRoot.isCurrentItemValid)
            return;
        launcherRoot.launch(launcherRoot.filteredApps[appsGrid.currentIndex]);
    }

    function executeRaw(cmd) {
        if (!cmd)
            return;
        Quickshell.execDetached([launcherRoot.shellCommand || "zsh", "-c", cmd]);
        searchInput.clear();
        launcherRoot.requestClose();
    }

    function selectUp() {
        appsGrid.moveCurrentIndexUp();
    }
    function selectDown() {
        appsGrid.moveCurrentIndexDown();
    }
    function selectLeft() {
        appsGrid.moveCurrentIndexLeft();
    }
    function selectRight() {
        appsGrid.moveCurrentIndexRight();
    }

    function focusSearch() {
        searchInput.forceActiveFocus();
    }

    function clearSearch() {
        searchInput.clear();
    }

    function prepare() {
        searchInput.clear();
        appsGrid.currentIndex = launcherRoot.appCount > 0 ? 0 : -1;
        searchInput.forceActiveFocus();
    }

    onVisibleChanged: {
        if (visible)
            prepare();
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 14

        Rectangle {
            id: searchBar
            Layout.fillWidth: true
            Layout.maximumWidth: 420
            Layout.alignment: Qt.AlignHCenter
            height: 40
            color: searchInput.activeFocus ? Qt.alpha(theme.surface, 0.55) : Qt.alpha(theme.surface, 0.4)
            radius: 10
            border.color: isCalcMode ? theme.tertiary : (isCmdMode ? theme.error : (searchInput.activeFocus ? colorAccent : Qt.alpha(theme.surface_variant, 0.4)))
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
                text: launcherRoot.isCalcMode ? "󰃬" : (launcherRoot.isCmdMode ? "󰆍" : "󰍉")
                color: launcherRoot.isCalcMode ? theme.tertiary : (launcherRoot.isCmdMode ? theme.error : colorMuted)
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 15

                Behavior on color {
                    ColorAnimation {
                        duration: 140
                    }
                }
            }

            Rectangle {
                visible: launcherRoot.isCalcMode || launcherRoot.isCmdMode
                anchors.right: parent.right
                anchors.rightMargin: 8
                anchors.verticalCenter: parent.verticalCenter
                implicitWidth: modeLabel.implicitWidth + 14
                implicitHeight: 20
                radius: 6
                color: Qt.alpha(launcherRoot.isCalcMode ? theme.tertiary : theme.error, 0.16)

                Text {
                    id: modeLabel
                    anchors.centerIn: parent
                    text: launcherRoot.isCalcMode ? "CALC" : "SHELL"
                    color: launcherRoot.isCalcMode ? theme.tertiary : theme.error
                    font.family: theme.fontFamily
                    font.pixelSize: 9
                    font.weight: Font.Bold
                    font.letterSpacing: 0.8
                }
            }

            TextInput {
                id: searchInput
                anchors.fill: parent
                anchors.leftMargin: 36
                anchors.rightMargin: launcherRoot.isCalcMode || launcherRoot.isCmdMode ? 68 : 12
                color: theme.on_background
                selectionColor: colorAccent
                selectedTextColor: theme.on_primary
                font.pixelSize: 14
                font.family: theme.fontFamily
                verticalAlignment: TextInput.AlignVCenter
                focus: true
                selectByMouse: true

                onTextChanged: {
                    // Check the text directly instead of isCalcMode/isCmdMode:
                    // those bindings update after this handler, so pasting a
                    // full expression like "=2+3" would otherwise be missed.
                    if (launcherRoot.calcPrefix.length > 0 && text.startsWith(launcherRoot.calcPrefix)) {
                        launcherRoot.calcResult = AppEngine.calculate(text.substring(launcherRoot.calcPrefix.length));
                    } else if (launcherRoot.cmdPrefix.length > 0 && text.startsWith(launcherRoot.cmdPrefix)) {
                        launcherRoot.calcResult = "";
                    } else {
                        appsGrid.currentIndex = launcherRoot.appCount > 0 ? 0 : -1;
                    }
                }

                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                        if (launcherRoot.isCmdMode) {
                            launcherRoot.executeRaw(text.substring(launcherRoot.cmdPrefix.length));
                            event.accepted = true;
                        } else if (!launcherRoot.isCalcMode) {
                            launcherRoot.launchCurrent();
                            event.accepted = true;
                        }
                    } else if (event.key === Qt.Key_Up) {
                        launcherRoot.selectUp();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Down) {
                        launcherRoot.selectDown();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Left) {
                        launcherRoot.selectLeft();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Right) {
                        launcherRoot.selectRight();
                        event.accepted = true;
                    }
                }

                Text {
                    text: "Search apps..."
                    color: Qt.alpha(colorMuted, 0.65)
                    font.pixelSize: 14
                    font.family: theme.fontFamily
                    anchors.fill: parent
                    verticalAlignment: Text.AlignVCenter
                    visible: searchInput.text.length === 0
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: launcherRoot.isCalcMode
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 8
                Text {
                    text: "CALCULATOR"
                    font.family: theme.fontFamily
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    font.letterSpacing: 1.6
                    color: theme.tertiary
                    Layout.alignment: Qt.AlignHCenter
                }
                Text {
                    text: launcherRoot.calcResult ? launcherRoot.calcResult : "0"
                    font.family: theme.fontFamily
                    font.pixelSize: 32
                    font.weight: Font.Bold
                    color: theme.on_background
                    Layout.alignment: Qt.AlignHCenter
                }
                Text {
                    text: "Type an expression after " + launcherRoot.calcPrefix
                    font.family: theme.fontFamily
                    font.pixelSize: 11
                    color: theme.on_surface_variant
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: launcherRoot.isCmdMode
            ColumnLayout {
                anchors.centerIn: parent
                spacing: 8
                Text {
                    text: "SHELL MODE"
                    font.family: theme.fontFamily
                    font.pixelSize: 10
                    font.weight: Font.Bold
                    font.letterSpacing: 1.6
                    color: theme.error
                    Layout.alignment: Qt.AlignHCenter
                }
                Text {
                    text: "Press Enter to run command raw"
                    font.family: theme.fontFamily
                    font.pixelSize: 13
                    color: theme.on_surface_variant
                    Layout.alignment: Qt.AlignHCenter
                }
                Text {
                    text: "Runs through " + (launcherRoot.shellCommand || "zsh")
                    font.family: theme.fontFamily
                    font.pixelSize: 11
                    color: Qt.alpha(theme.on_surface_variant, 0.7)
                    Layout.alignment: Qt.AlignHCenter
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true
            visible: !launcherRoot.isCalcMode && !launcherRoot.isCmdMode && launcherRoot.appCount === 0

            ColumnLayout {
                anchors.centerIn: parent
                spacing: 8

                Rectangle {
                    Layout.alignment: Qt.AlignCenter
                    width: 52
                    height: 52
                    radius: 15
                    color: Qt.alpha(theme.surface, 0.4)
                    border.width: 1
                    border.color: Qt.alpha(theme.surface_variant, 0.3)

                    Text {
                        anchors.centerIn: parent
                        text: "󰀻"
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: 24
                        color: Qt.alpha(theme.on_surface_variant, 0.5)
                    }
                }

                Text {
                    Layout.alignment: Qt.AlignCenter
                    text: launcherRoot.query.length > 0 ? "No applications match \"" + launcherRoot.query + "\"" : "No applications available"
                    font.family: theme.fontFamily
                    font.pixelSize: 12
                    color: theme.on_surface
                }

                Text {
                    Layout.alignment: Qt.AlignCenter
                    visible: launcherRoot.query.length > 0
                    text: "Try a different search, or press Escape to clear."
                    font.family: theme.fontFamily
                    font.pixelSize: 11
                    color: theme.on_surface_variant
                }
            }
        }

        GridView {
            id: appsGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            model: launcherRoot.filteredApps
            clip: true
            currentIndex: 0
            boundsBehavior: Flickable.StopAtBounds
            visible: !launcherRoot.isCalcMode && !launcherRoot.isCmdMode && launcherRoot.appCount > 0

            cellWidth: Math.floor(launcherRoot.absoluteGridWidth / Math.max(1, launcherRoot.columns))
            cellHeight: Math.max(52, launcherRoot.iconSize + 20)
            keyNavigationWraps: false
            flow: GridView.LeftToRight

            delegate: AppDelegate {}
        }
    }
}
