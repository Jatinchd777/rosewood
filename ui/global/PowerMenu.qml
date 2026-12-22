// widgets/PowerMenu.qml
import QtQuick
import "../../core/Logic/"

Item {
    id: root
    implicitWidth: root.actions.length > 0 ? layout.width : 280
    implicitHeight: root.actions.length > 0 ? layout.height : 64
    anchors.centerIn: parent

    focus: root.visible
    Keys.enabled: root.visible

    property var settings
    property color accent: theme.primary
    property color accent2: theme.primary

    property int currentIndex: 0
    property string pendingAction: ""

    readonly property var actions: {
        const list = [];
        const setting = (key, fallback) => root.settings && root.settings[key] !== undefined ? root.settings[key] : fallback;

        if (setting("powerShowPower", true))
            list.push({
                id: "power",
                icon: "󰐥",
                label: "POWER"
            });
        if (setting("powerShowReboot", true))
            list.push({
                id: "reboot",
                icon: "󰜉",
                label: "REBOOT"
            });
        if (setting("powerShowSuspend", true))
            list.push({
                id: "suspend",
                icon: "󰤄",
                label: "SUSPEND"
            });
        if (setting("powerShowHibernate", false))
            list.push({
                id: "hibernate",
                icon: "󰒲",
                label: "HIBERNATE"
            });
        if (setting("powerShowLock", true))
            list.push({
                id: "lock",
                icon: "󰌾",
                label: "LOCK"
            });
        if (setting("powerShowLogout", false))
            list.push({
                id: "logout",
                icon: "󰍃",
                label: "LOGOUT"
            });
        return list;
    }

    readonly property bool confirmEnabled: settings ? settings.powerConfirm : false

    onVisibleChanged: {
        if (visible) {
            root.forceActiveFocus();
            root.currentIndex = 0;
            root.pendingAction = "";
        }
    }

    onActionsChanged: {
        if (root.currentIndex >= root.actions.length)
            root.currentIndex = Math.max(0, root.actions.length - 1);
    }

    SystemActions {
        id: sys
    }

    Timer {
        id: confirmTimer
        interval: 2500
        onTriggered: root.pendingAction = ""
    }

    Keys.onPressed: event => {
        if (root.actions.length === 0)
            return;
        if (event.key === Qt.Key_Left || event.key === Qt.Key_H) {
            root.currentIndex = (root.currentIndex - 1 + root.actions.length) % root.actions.length;
            root.pendingAction = "";
            event.accepted = true;
        } else if (event.key === Qt.Key_Right || event.key === Qt.Key_L) {
            root.currentIndex = (root.currentIndex + 1) % root.actions.length;
            root.pendingAction = "";
            event.accepted = true;
        } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
            root.triggerAction(root.actions[root.currentIndex]?.id);
            event.accepted = true;
        }
    }

    function triggerAction(id) {
        if (!id)
            return;
        if (root.confirmEnabled && root.pendingAction !== id) {
            root.pendingAction = id;
            confirmTimer.restart();
            return;
        }
        root.pendingAction = "";
        confirmTimer.stop();
        root.executeAction(id);
    }

    function executeAction(id) {
        if (id === "power")
            sys.powerOff();
        else if (id === "reboot")
            sys.reboot();
        else if (id === "suspend")
            sys.suspend();
        else if (id === "hibernate")
            sys.hibernate();
        else if (id === "lock")
            sys.lock();
        else if (id === "logout")
            sys.logout();
    }

    Row {
        id: layout
        visible: root.actions.length > 0
        spacing: 20
        anchors.centerIn: parent

        Repeater {
            model: root.actions

            MenuButton {
                required property var modelData

                actionId: modelData.id
                icon: modelData.icon
                label: modelData.label
                hoverColor: root.accent
            }
        }
    }

    Column {
        visible: root.actions.length === 0
        anchors.centerIn: parent
        spacing: 8

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "󰐥"
            color: Qt.alpha(theme.on_surface_variant, 0.45)
            font.family: "JetBrains Mono Nerd Font"
            font.pixelSize: 26
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "No power actions enabled"
            color: theme.on_surface_variant
            font.family: theme.fontFamily
            font.pixelSize: 11
        }
    }

    component MenuButton: Item {
        id: btn
        required property int index
        required property string actionId
        required property string icon
        required property string label
        required property color hoverColor

        readonly property bool isActive: root.currentIndex === btn.index
        readonly property bool isConfirming: root.pendingAction === btn.actionId
        readonly property color stateColor: btn.isConfirming ? theme.error : btn.hoverColor

        width: 64
        height: 72

        Rectangle {
            id: circle
            width: 46
            height: 46
            radius: 23
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: parent.top
            color: btn.isActive ? Qt.alpha(btn.stateColor, 0.16) : "transparent"
            border.width: 1
            border.color: btn.isActive ? Qt.alpha(btn.stateColor, 0.32) : "transparent"
            scale: clickZone.pressed ? 0.94 : (btn.isActive ? 1.08 : 1.0)

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }
            Behavior on border.color {
                ColorAnimation {
                    duration: 150
                }
            }
            Behavior on scale {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }
            }

            Text {
                text: btn.icon
                font.family: "JetBrains Mono Nerd Font"
                font.pixelSize: 20
                color: btn.isActive ? btn.stateColor : Qt.alpha(theme.on_surface_variant, 0.75)
                anchors.centerIn: parent

                Behavior on color {
                    ColorAnimation {
                        duration: 150
                    }
                }
            }
        }

        Text {
            anchors.top: circle.bottom
            anchors.topMargin: 6
            anchors.horizontalCenter: parent.horizontalCenter
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: btn.isConfirming ? "CONFIRM?" : btn.label
            font.family: theme.fontFamily
            font.pixelSize: 9
            font.weight: Font.Bold
            font.letterSpacing: 0.4
            color: btn.isActive ? btn.stateColor : theme.on_surface_variant
            opacity: btn.isActive ? 1.0 : 0.55

            Behavior on color {
                ColorAnimation {
                    duration: 150
                }
            }
            Behavior on opacity {
                NumberAnimation {
                    duration: 150
                }
            }
        }

        MouseArea {
            id: clickZone
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: root.triggerAction(btn.actionId)
            onEntered: root.currentIndex = btn.index
        }
    }
}
