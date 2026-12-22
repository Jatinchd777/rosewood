import QtQuick
import Quickshell.Io
import ".."

ControlPill {
    id: toggleRoot

    property int profileState: 0

    icon: profileState === 0 ? "󰗑" : (profileState === 1 ? "󰓅" : "󰌢")
    label: profileState === 0 ? "Balanced" : (profileState === 1 ? "Turbo" : "Saver")
    active: true
    activeColor: profileState === 0 ? theme.primary : (profileState === 1 ? theme.tertiary : theme.secondary)
    activeContentColor: theme.on_primary

    Process {
        id: powerProc
    }

    Process {
        id: stateProc
        stdout: SplitParser {
            onRead: data => {
                const profile = data.trim();
                if (profile === "performance")
                    toggleRoot.profileState = 1;
                else if (profile === "power-saver")
                    toggleRoot.profileState = 2;
                else
                    toggleRoot.profileState = 0;
            }
        }
    }

    Component.onCompleted: {
        stateProc.exec(["powerprofilesctl", "get"]);
    }

    onClicked: {
        toggleRoot.profileState = (toggleRoot.profileState + 1) % 3;

        if (toggleRoot.profileState === 0) {
            powerProc.exec(["powerprofilesctl", "set", "balanced"]);
        } else if (toggleRoot.profileState === 1) {
            powerProc.exec(["powerprofilesctl", "set", "performance"]);
        } else if (toggleRoot.profileState === 2) {
            powerProc.exec(["powerprofilesctl", "set", "power-saver"]);
        }
    }
}
