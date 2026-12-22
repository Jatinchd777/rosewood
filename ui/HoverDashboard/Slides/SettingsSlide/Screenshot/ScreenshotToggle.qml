import QtQuick
import Quickshell
import Quickshell.Io
import ".."

ControlPill {
    id: toggleRoot

    property var settings

    icon: "󰹑"
    label: "Screenshot"

    Process {
        id: snapProc
    }

    onClicked: mouse => {
        const script = toggleRoot.settings ? toggleRoot.settings.resolvePath(toggleRoot.settings.controlsScreenshotScript) : (Quickshell.env("HOME") || "") + "/.config/hypr/scripts/ScreenShot.sh";
        const arg = mouse.button === Qt.RightButton ? "--now" : "--area";
        snapProc.exec(["bash", "-c", "\"$1\" \"$2\"", "_", script, arg]);
    }
}
