import QtQuick
import QtQuick.Layouts
import "../components/"

PageContent {
    id: page

    property var settings

    icon: "󰒓"
    title: "Controls"
    description: "Quick toggles on the dashboard Controls tab and the tools they run."

    SectionTitle {
        theme: page.theme
        text: "VISIBLE TOGGLES"
    }

    GridLayout {
        width: parent ? parent.width : 0
        columns: 3
        columnSpacing: 8
        rowSpacing: 8

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰂯"
            title: "Bluetooth"
            checked: page.settings.controlsShowBluetooth
            onToggled: checked => page.settings.controlsShowBluetooth = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰤨"
            title: "Network"
            checked: page.settings.controlsShowNetwork
            onToggled: checked => page.settings.controlsShowNetwork = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰖔"
            title: "Night Light"
            checked: page.settings.controlsShowNightLight
            onToggled: checked => page.settings.controlsShowNightLight = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰅶"
            title: "Awake"
            checked: page.settings.controlsShowAwake
            onToggled: checked => page.settings.controlsShowAwake = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰀝"
            title: "Aeroplane"
            checked: page.settings.controlsShowAeroplane
            onToggled: checked => page.settings.controlsShowAeroplane = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰗑"
            title: "Power Profile"
            checked: page.settings.controlsShowPowerProfile
            onToggled: checked => page.settings.controlsShowPowerProfile = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰍬"
            title: "Microphone"
            checked: page.settings.controlsShowMicrophone
            onToggled: checked => page.settings.controlsShowMicrophone = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰹑"
            title: "Screenshot"
            checked: page.settings.controlsShowScreenshot
            onToggled: checked => page.settings.controlsShowScreenshot = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰻃"
            title: "Screen Record"
            checked: page.settings.controlsShowScreenRecord
            onToggled: checked => page.settings.controlsShowScreenRecord = checked
        }
    }

    SectionTitle {
        theme: page.theme
        text: "TOOLS"
    }

    SettingGroup {
        theme: page.theme

        SettingSlider {
            theme: page.theme
            title: "Night Light temperature"
            description: "Colour temperature passed to hyprsunset when Night Light is enabled."
            divider: false
            from: 2000
            to: 6500
            stepSize: 100
            value: page.settings.controlsNightLightTemp
            suffix: " K"
            onMoved: value => page.settings.controlsNightLightTemp = Math.round(value)
        }

        SettingText {
            theme: page.theme
            title: "Screenshot script"
            description: "Script run by the Screenshot toggle (--area on left click, --now on right click)."
            value: page.settings.controlsScreenshotScript
            placeholder: "~/.config/hypr/scripts/ScreenShot.sh"
            onEdited: text => {
                if (text.trim().length > 0)
                    page.settings.controlsScreenshotScript = text;
            }
        }

        SettingText {
            theme: page.theme
            title: "Screen recording folder"
            description: "Where recordings are saved. ~ is supported."
            value: page.settings.controlsRecordDirectory
            placeholder: "~/Videos"
            onEdited: text => {
                if (text.trim().length > 0)
                    page.settings.controlsRecordDirectory = text;
            }
        }

        SettingSlider {
            theme: page.theme
            title: "Recording frame rate"
            description: "Frames per second passed to gpu-screen-recorder."
            from: 15
            to: 120
            stepSize: 5
            value: page.settings.controlsRecordFps
            suffix: " fps"
            onMoved: value => page.settings.controlsRecordFps = Math.round(value)
        }

        SettingToggle {
            theme: page.theme
            title: "Record audio"
            description: "Capture the default output audio source while recording."
            checked: page.settings.controlsRecordAudio
            onToggled: checked => page.settings.controlsRecordAudio = checked
        }
    }

    SectionTitle {
        theme: page.theme
        text: "SOUND"
    }

    SettingGroup {
        theme: page.theme

        SettingToggle {
            theme: page.theme
            title: "Volume feedback sound"
            description: "Play a sound when the volume changes."
            divider: false
            checked: page.settings.controlsVolumeSound
            onToggled: checked => page.settings.controlsVolumeSound = checked
        }

        SettingText {
            theme: page.theme
            title: "Volume sound script"
            description: "Script run with --volume when the volume changes."
            visible: page.settings.controlsVolumeSound
            value: page.settings.controlsVolumeSoundScript
            placeholder: "~/.config/hypr/scripts/Sounds.sh"
            onEdited: text => {
                if (text.trim().length > 0)
                    page.settings.controlsVolumeSoundScript = text;
            }
        }
    }
}
