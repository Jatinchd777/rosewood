import QtQuick
import QtQuick.Layouts
import "../../../../core/Managers/"
import "./BlueTooth/"
import "./Network/"
import "./NightLight/"
import "./Awake/"
import "./Aeroplane/"
import "./PowerProfile/"
import "./Volume/"
import "./Brightness/"
import "./Microphone/"
import "./Screenshot/"
import "./ScreenRecord/"

Item {
    id: settingsRoot
    anchors.fill: parent

    property string currentSubState: "default"
    property bool isOpen: false
    property var settings

    readonly property int visibleControlCount: {
        const s = settingsRoot.settings;
        if (!s)
            return 9;
        const flags = [s.controlsShowBluetooth, s.controlsShowNetwork, s.controlsShowNightLight, s.controlsShowAwake, s.controlsShowAeroplane, s.controlsShowPowerProfile, s.controlsShowMicrophone, s.controlsShowScreenshot, s.controlsShowScreenRecord];
        let count = 0;
        for (const flag of flags) {
            if (flag !== false)
                count++;
        }
        return count;
    }

    signal requestStateChange(string targetState)

    Item {
        id: mainDeckContainer
        anchors.fill: parent
        visible: settingsRoot.currentSubState === "default"

        Column {
            id: mainLayout
            anchors.fill: parent

            anchors.topMargin: 64
            anchors.leftMargin: 25
            anchors.rightMargin: 25
            anchors.bottomMargin: 20
            spacing: 24

            Flow {
                id: settingsGrid
                width: parent.width
                spacing: 12
                layoutDirection: Qt.LeftToRight

                BlueToothToggle {
                    visible: settingsRoot.settings ? settingsRoot.settings.controlsShowBluetooth : true
                    onRequestSubView: viewName => {
                        settingsRoot.requestStateChange(viewName);
                    }
                }

                NetworkToggle {
                    visible: settingsRoot.settings ? settingsRoot.settings.controlsShowNetwork : true
                    onRequestSubView: viewName => {
                        settingsRoot.requestStateChange(viewName);
                    }
                }

                NightLightToggle {
                    visible: settingsRoot.settings ? settingsRoot.settings.controlsShowNightLight : true
                    settings: settingsRoot.settings
                }
                AwakeToggle {
                    visible: settingsRoot.settings ? settingsRoot.settings.controlsShowAwake : true
                }
                AeroplaneToggle {
                    visible: settingsRoot.settings ? settingsRoot.settings.controlsShowAeroplane : true
                }
                PowerProfileToggle {
                    visible: settingsRoot.settings ? settingsRoot.settings.controlsShowPowerProfile : true
                }
                MicrophoneToggle {
                    visible: settingsRoot.settings ? settingsRoot.settings.controlsShowMicrophone : true
                }
                ScreenshotToggle {
                    visible: settingsRoot.settings ? settingsRoot.settings.controlsShowScreenshot : true
                    settings: settingsRoot.settings
                }
                ScreenRecordToggle {
                    visible: settingsRoot.settings ? settingsRoot.settings.controlsShowScreenRecord : true
                    settings: settingsRoot.settings
                    isOpen: settingsRoot.isOpen && settingsRoot.visible
                }
            }

            Rectangle {
                visible: settingsRoot.visibleControlCount === 0
                width: parent.width
                height: 56
                radius: 12
                color: Qt.alpha(theme.surface, 0.4)
                border.width: 1
                border.color: Qt.alpha(theme.surface_variant, 0.35)

                Text {
                    anchors.centerIn: parent
                    text: "All quick controls are hidden · enable them in Settings → Controls"
                    color: theme.on_surface_variant
                    font.family: theme.fontFamily
                    font.pixelSize: 11
                }
            }

            Column {
                id: sliderRow
                width: parent.width
                spacing: 12
                Volumebar {}
                Brightnessbar {}
            }
        }
    }

    Item {
        id: wifiExpandedLayout
        anchors.fill: parent
        visible: settingsRoot.currentSubState === "wifi_expanded"
        WifiMenu {
            anchors.fill: parent

            onRequestClose: {
                settingsRoot.requestStateChange("default");
            }
        }
    }

    Item {
        id: bluetoothExpandedLayout
        anchors.fill: parent
        visible: settingsRoot.currentSubState === "bt_expanded"

        BluetoothMenu {
            anchors.fill: parent
            onRequestClose: {
                settingsRoot.requestStateChange("default");
            }
        }
    }
}
