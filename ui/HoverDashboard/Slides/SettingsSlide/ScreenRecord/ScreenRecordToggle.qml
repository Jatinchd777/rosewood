import QtQuick
import Quickshell
import Quickshell.Io
import ".."

ControlPill {
    id: toggleRoot

    property bool isActive: false
    property bool isOpen: true
    property var settings
    property string outputDir: settings ? settings.resolvePath(settings.controlsRecordDirectory) : (Quickshell.env("HOME") || "") + "/Videos"

    icon: isActive ? "󰑋" : "󰻃"
    label: isActive ? "Rec" : "Record"
    active: isActive
    activeColor: theme.error
    activeContentColor: theme.on_error

    Process {
        id: recProc
    }

    Process {
        id: stateProc
        stdout: SplitParser {
            onRead: data => {
                if (data.trim() === "1")
                    toggleRoot.isActive = true;
            }
        }
    }

    Process {
        id: checkProc
        stdout: SplitParser {
            onRead: data => {
                if (data.trim() === "0" && toggleRoot.isActive)
                    toggleRoot.isActive = false;
            }
        }
    }

    Timer {
        id: statusPoller
        interval: 3000
        repeat: true
        running: toggleRoot.isActive && toggleRoot.isOpen
        onTriggered: {
            checkProc.exec(["bash", "-c", "~/.config/quickshell/scripts/recorder.sh running"]);
        }
    }

    Component.onCompleted: {
        stateProc.exec(["bash", "-c", "~/.config/quickshell/scripts/recorder.sh state"]);
    }

    onClicked: {
        if (!toggleRoot.isActive) {
            const filename = "recording_" + new Date().toISOString().replace(/[:.]/g, "-") + ".mp4";
            const fps = toggleRoot.settings ? toggleRoot.settings.controlsRecordFps : 60;
            const audio = toggleRoot.settings ? toggleRoot.settings.controlsRecordAudio : true;
            const output = toggleRoot.outputDir + "/" + filename;
            recProc.exec(["bash", "-c", "~/.config/quickshell/scripts/recorder.sh start \"$1\" \"$2\" \"$3\"", "_", output, String(fps), audio ? "true" : "false"]);
            toggleRoot.isActive = true;
        } else {
            recProc.exec(["bash", "-c", "~/.config/quickshell/scripts/recorder.sh stop"]);
            toggleRoot.isActive = false;
        }
    }

    Rectangle {
        visible: toggleRoot.isActive
        width: 8
        height: 8
        radius: 4
        color: theme.on_error
        anchors.right: parent.right
        anchors.rightMargin: 10
        anchors.verticalCenter: parent.verticalCenter

        SequentialAnimation on opacity {
            // Without the running gate this animation keeps the whole shell
            // repainting at 60 fps even when nothing is being recorded.
            running: toggleRoot.isOpen && toggleRoot.isActive
            loops: Animation.Infinite
            NumberAnimation {
                to: 0.2
                duration: 600
                easing.type: Easing.InOutSine
            }
            NumberAnimation {
                to: 1.0
                duration: 600
                easing.type: Easing.InOutSine
            }
        }
    }
}
