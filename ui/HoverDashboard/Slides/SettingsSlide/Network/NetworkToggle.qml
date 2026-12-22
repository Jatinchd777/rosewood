import QtQuick
import Quickshell.Networking
import ".."

ControlPill {
    id: toggleRoot

    signal requestSubView(string viewName)

    icon: Networking.wifiEnabled ? "󰤨" : "󰤭"
    label: Networking.wifiEnabled ? "Internet" : "Offline"
    active: Networking.wifiEnabled

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton) {
            toggleRoot.requestSubView("wifi_expanded");
        } else {
            Networking.wifiEnabled = !Networking.wifiEnabled;
        }
    }

    onDoubleClicked: mouse => {
        if (mouse.button === Qt.LeftButton)
            toggleRoot.requestSubView("wifi_expanded");
    }
}
