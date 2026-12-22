import QtQuick
import Quickshell.Io
import ".."

ControlPill {
    id: toggleRoot

    property bool isActive: false

    icon: "󰀝"
    label: isActive ? "Flight" : "Normal"
    active: isActive

    Process {
        id: rfkillProc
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
        stateProc.exec(["bash", "-c", "blocked=$(rfkill list | grep -c 'Soft blocked: yes'); open=$(rfkill list | grep -c 'Soft blocked: no'); [ \"$blocked\" -gt 0 ] && [ \"$open\" -eq 0 ] && echo 1 || echo 0"]);
    }

    onClicked: {
        if (!toggleRoot.isActive) {
            rfkillProc.exec(["rfkill", "block", "all"]);
        } else {
            rfkillProc.exec(["rfkill", "unblock", "all"]);
        }
        toggleRoot.isActive = !toggleRoot.isActive;
    }
}
