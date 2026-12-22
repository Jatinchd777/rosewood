import QtQuick
import Quickshell.Bluetooth
import ".."

ControlPill {
    id: toggleRoot

    signal requestSubView(string viewName)

    readonly property bool isPowered: Bluetooth.defaultAdapter?.enabled ?? false

    icon: isPowered ? "󰂯" : "󰂲"
    label: isPowered ? "Bluetooth" : "Disabled"
    active: isPowered

    onClicked: mouse => {
        if (mouse.button === Qt.RightButton) {
            toggleRoot.requestSubView("bt_expanded");
        } else if (Bluetooth.defaultAdapter) {
            Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;
        }
    }

    onDoubleClicked: mouse => {
        if (mouse.button === Qt.LeftButton) {
            if (Bluetooth.defaultAdapter)
                Bluetooth.defaultAdapter.enabled = !Bluetooth.defaultAdapter.enabled;
            toggleRoot.requestSubView("bt_expanded");
        }
    }
}
