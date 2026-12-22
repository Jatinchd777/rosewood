import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import "../../core/Shortcuts/"
import "../global/PillState.qml"
import "../../core/Logic/"

Item {
    id: root
    implicitWidth: 550
    implicitHeight: 400

    anchors.fill: parent

    property var stateEngine
    property var settings

    readonly property int historyLimit: settings ? settings.clipboardHistoryLimit : 20
    readonly property bool watchImages: settings ? settings.clipboardWatchImages : true
    readonly property bool persistEnabled: settings ? settings.clipboardPersist : false
    readonly property string persistPath: (Quickshell.env("HOME") || "") + "/.cache/rosewood_clipboard.json"

    property bool persistLoaded: false
    property bool savingPersist: false
    property string lastPersisted: ""

    ListModel {
        id: clipboardModel
    }

    FileView {
        id: clipboardFile
        path: root.persistPath
        printErrors: false
        watchChanges: false
        onTextChanged: {
            if (!root.savingPersist)
                root.loadPersisted(clipboardFile.text());
        }
    }

    onPersistEnabledChanged: {
        if (root.persistEnabled)
            root.loadPersisted(clipboardFile.text());
    }

    property color accent: theme.primary

    Component.onCompleted: {
        clipboardFetcher.running = true;
    }

    ClipboardShortcuts {
        active: root.visible
        stateEngine: root.stateEngine
    }

    function trimHistory() {
        while (clipboardModel.count > root.historyLimit)
            clipboardModel.remove(clipboardModel.count - 1);
    }

    function persistHistory() {
        if (!root.persistEnabled)
            return;
        const entries = [];
        for (let i = 0; i < clipboardModel.count; i++) {
            const item = clipboardModel.get(i);
            if (!item.isImage)
                entries.push(item.clipText);
        }
        const json = JSON.stringify(entries);
        if (json === root.lastPersisted)
            return;
        root.lastPersisted = json;
        root.savingPersist = true;
        clipboardFile.setText(json);
        root.savingPersist = false;
    }

    function loadPersisted(source) {
        if (!root.persistEnabled || root.persistLoaded)
            return;
        if (!source || source.trim() === "")
            return;
        let entries;
        try {
            entries = JSON.parse(source);
        } catch (error) {
            root.persistLoaded = true;
            return;
        }
        if (!Array.isArray(entries)) {
            root.persistLoaded = true;
            return;
        }
        root.persistLoaded = true;
        root.lastPersisted = source.trim();
        for (let i = entries.length - 1; i >= 0; i--) {
            const text = entries[i];
            if (typeof text !== "string" || text.length === 0)
                continue;
            let exists = false;
            for (let j = 0; j < clipboardModel.count; j++) {
                const item = clipboardModel.get(j);
                if (!item.isImage && item.clipText === text) {
                    exists = true;
                    break;
                }
            }
            if (!exists)
                clipboardModel.append({
                    "clipText": text,
                    "isImage": false
                });
        }
        root.trimHistory();
    }

    onHistoryLimitChanged: {
        root.trimHistory();
        root.persistHistory();
    }

    function appendClipboard(newText, isImg) {
        if (newText === "")
            return;
        if (clipboardModel.count > 0 && clipboardModel.get(0).clipText === newText)
            return;

        clipboardModel.insert(0, {
            "clipText": newText,
            "isImage": isImg
        });

        root.trimHistory();
        root.persistHistory();
    }

    function clearSystemClipboard() {
        clipboardModel.clear();
        root.persistHistory();
        clipboardClearer.running = true;
    }

    property string pendingText: ""

    Timer {
        id: clipboardDebounceTimer
        interval: 50
        repeat: false
        onTriggered: {
            let text = root.pendingText;
            if (text.startsWith("[[IMG]]")) {
                appendClipboard(text.substring(7).trim(), true);
            } else {
                appendClipboard(text.trim(), false);
            }
            root.pendingText = "";
        }
    }

    Process {
        id: clipboardWatcher
        command: ["wl-paste", "--watch", "echo", "NEW_CLIP"]
        running: true
        onExited: running = true
        stdout: SplitParser {
            onRead: {
                clipboardFetcher.running = true;
            }
        }
    }

    Process {
        id: clipboardFetcher
        command: {
            if (root.watchImages)
                return ["bash", "-c", "if wl-paste -l | grep -q '^image/'; then f=\"/tmp/qs_clip_$(date +%s%N).png\"; wl-paste -t image/png > \"$f\"; echo \"[[IMG]]$f\"; else wl-paste; fi"];
            return ["bash", "-c", "if wl-paste -l | grep -q '^image/'; then exit 0; else wl-paste; fi"];
        }
        stdout: SplitParser {
            onRead: data => {
                handleIncomingLine(data);
            }
        }
    }

    function copySelectedToSystem(index) {
        let item = clipboardModel.get(index);
        if (item.isImage) {
            clipboardCopier.command = ["bash", "-c", "wl-copy -t image/png < " + item.clipText];
        } else {
            clipboardCopier.command = ["wl-copy", item.clipText];
        }
        clipboardCopier.running = true;
    }

    function handleIncomingLine(line) {
        if (root.pendingText === "") {
            root.pendingText = line;
        } else {
            root.pendingText += "\n" + line;
        }
        clipboardDebounceTimer.restart();
    }

    Process {
        id: clipboardClearer
        command: ["wl-copy", "-c"]
    }

    Process {
        id: clipboardChecker
        command: ["wl-paste", "-n"]
        property string targetText: ""
        stdout: SplitParser {
            onRead: data => {
                if (data.trim() === clipboardChecker.targetText) {
                    clipboardClearer.running = true;
                }
            }
        }
    }

    Process {
        id: clipboardCopier
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Clipboard"
                color: theme.on_background
                font.family: theme.fontFamily
                font.pixelSize: 13
                font.weight: Font.DemiBold
            }

            Rectangle {
                implicitWidth: countLabel.implicitWidth + 14
                implicitHeight: 20
                radius: 6
                color: Qt.alpha(theme.surface_variant, 0.35)

                Text {
                    id: countLabel
                    anchors.centerIn: parent
                    text: clipboardModel.count
                    color: theme.on_surface_variant
                    font.family: theme.fontFamily
                    font.pixelSize: 10
                    font.weight: Font.DemiBold
                }
            }

            Item {
                Layout.fillWidth: true
            }

            Rectangle {
                id: clearButton

                readonly property bool canClear: clipboardModel.count > 0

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
                        text: "Clear history"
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
                            root.clearSystemClipboard();
                    }
                }
            }
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            ColumnLayout {
                anchors.centerIn: parent
                visible: clipboardModel.count === 0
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
                        text: "󰅍"
                        font.family: "JetBrains Mono Nerd Font"
                        font.pixelSize: 26
                        color: Qt.alpha(theme.on_surface_variant, 0.5)
                    }
                }

                Text {
                    text: "Clipboard is empty"
                    font.family: theme.fontFamily
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                    color: theme.on_surface
                    Layout.alignment: Qt.AlignCenter
                }

                Text {
                    text: "Copied text and images will appear here."
                    font.family: theme.fontFamily
                    font.pixelSize: 11
                    color: theme.on_surface_variant
                    Layout.alignment: Qt.AlignCenter
                }
            }

            ListView {
                id: clipboardListView
                anchors.fill: parent
                model: clipboardModel
                spacing: 8
                clip: true
                visible: clipboardModel.count > 0

                delegate: Rectangle {
                    id: clipCard
                    width: clipboardListView.width
                    height: model.isImage ? 80 : 55

                    color: cardMouseArea.containsMouse ? Qt.alpha(theme.surface_variant, 0.4) : Qt.alpha(theme.surface, 0.4)
                    radius: 10
                    border.color: cardMouseArea.containsMouse ? Qt.alpha(accent, 0.45) : Qt.alpha(theme.surface_variant, 0.35)
                    border.width: 1
                    clip: true

                    Behavior on color {
                        ColorAnimation {
                            duration: 150
                            easing.type: Easing.OutSine
                        }
                    }

                    Behavior on border.color {
                        ColorAnimation {
                            duration: 150
                        }
                    }

                    Behavior on height {
                        NumberAnimation {
                            duration: 350
                            easing.type: Easing.OutQuint
                        }
                    }

                    MouseArea {
                        id: cardMouseArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            clipboardListView.currentIndex = index;
                            copySelectedToSystem(index);
                            if (root.stateEngine)
                                root.stateEngine.showClock();
                        }
                    }

                    RowLayout {
                        id: cardLayout
                        anchors.fill: parent
                        anchors.margins: 10
                        spacing: 12

                        Rectangle {
                            width: 4
                            Layout.fillHeight: true
                            radius: 2
                            color: accent
                        }

                        Item {
                            Layout.fillWidth: true
                            Layout.fillHeight: true

                            Image {
                                visible: model.isImage
                                source: model.isImage ? "file://" + model.clipText : ""
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                height: 60
                                sourceSize.height: 60
                                fillMode: Image.PreserveAspectFit
                                horizontalAlignment: Image.AlignLeft
                                asynchronous: true
                            }

                            Text {
                                visible: !model.isImage
                                text: model.clipText
                                font.family: theme.fontFamily
                                font.pixelSize: 11
                                color: theme.on_background
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.left: parent.left
                                anchors.right: parent.right
                                wrapMode: Text.WrapAnywhere
                                maximumLineCount: 2
                                elide: Text.ElideRight
                            }
                        }

                        Rectangle {
                            id: deleteButton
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
                                onClicked: {
                                    if (!model.isImage) {
                                        clipboardChecker.targetText = model.clipText;
                                        clipboardChecker.running = true;
                                    }
                                    clipboardModel.remove(index);
                                    root.persistHistory();
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
