import QtQuick
import Quickshell.Io
import ".."

ControlPill {
    id: toggleRoot

    property bool isActive: false

    icon: isActive ? "󰍬" : "󰍭"
    label: isActive ? "Mic On" : "Mic Off"
    active: isActive

    Process {
        id: micProc
    }

    Process {
        id: stateProc
        stdout: SplitParser {
            onRead: data => {
                toggleRoot.isActive = data.trim() === "false";
            }
        }
    }

    Component.onCompleted: {
        stateProc.exec(["pamixer", "--default-source", "--get-mute"]);
    }

    onClicked: {
        micProc.exec(["pamixer", "--default-source", "--toggle-mute"]);
        toggleRoot.isActive = !toggleRoot.isActive;
    }
}
