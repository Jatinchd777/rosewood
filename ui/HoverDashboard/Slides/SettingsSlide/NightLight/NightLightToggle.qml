import QtQuick
import Quickshell.Io
import ".."

ControlPill {
    id: toggleRoot

    property var settings
    property bool isActive: false

    icon: "󰖔"
    label: isActive ? "Night Light" : "Day Light"
    active: isActive

    Process {
        id: sunsetProc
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
        stateProc.exec(["bash", "-c", "pgrep -x hyprsunset >/dev/null && echo 1 || echo 0"]);
    }

    onClicked: {
        if (!toggleRoot.isActive) {
            const temp = toggleRoot.settings ? toggleRoot.settings.controlsNightLightTemp : 4500;
            sunsetProc.command = ["hyprsunset", "-t", String(temp)];
            sunsetProc.running = true;
        } else {
            sunsetProc.running = false;
        }
        toggleRoot.isActive = !toggleRoot.isActive;
    }
}
