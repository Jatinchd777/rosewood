import QtQuick
import Quickshell.Io
import ".."

ControlPill {
    id: toggleRoot

    property bool isActive: false

    icon: "󰅶"
    label: isActive ? "Awake" : "Normal"
    active: isActive

    Process {
        id: inhibitProc
        command: ["systemd-inhibit", "--what=idle", "--who=QuickshellDashboard", "--why=UserToggledAwake", "sleep", "infinity"]
    }

    Process {
        id: stateProc
        stdout: SplitParser {
            onRead: data => {
                toggleRoot.isActive = data.trim() === "1";
            }
        }
    }

    Component.onCompleted: {
        stateProc.exec(["bash", "-c", "pgrep -f UserToggledAwake >/dev/null && echo 1 || echo 0"]);
    }

    onClicked: {
        if (!toggleRoot.isActive) {
            inhibitProc.running = true;
        } else {
            inhibitProc.running = false;
        }
        toggleRoot.isActive = !toggleRoot.isActive;
    }
}
