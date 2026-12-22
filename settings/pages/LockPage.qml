import QtQuick
import Quickshell
import "../components/"

PageContent {
    id: page

    property var settings

    readonly property var monitorNames: {
        const names = Quickshell.screens.map(screen => screen.name);
        if (page.settings.lockMonitor !== "" && names.indexOf(page.settings.lockMonitor) === -1)
            names.push(page.settings.lockMonitor);
        return names;
    }

    icon: "󰌾"
    title: "Lock Screen"
    description: "Lock-screen backdrop, clock, and unlock prompt."

    SectionTitle {
        theme: page.theme
        text: "DISPLAY & BACKDROP"
    }

    SettingGroup {
        theme: page.theme

        SettingChoice {
            theme: page.theme
            title: "Monitor"
            description: "grim captures this output before the lock surface appears."
            divider: false
            options: page.monitorNames
            values: page.monitorNames
            currentValue: page.settings.lockMonitor
            onSelected: value => page.settings.lockMonitor = value
        }

        SettingToggle {
            theme: page.theme
            title: "Use captured desktop"
            description: "Blur a screenshot of the desktop behind the lock screen. Turn off to use the saved wallpaper instead."
            checked: page.settings.lockUseScreenshot
            onToggled: checked => page.settings.lockUseScreenshot = checked
        }

        SettingSlider {
            theme: page.theme
            title: "Background blur"
            description: "Blur radius applied to the lock-screen background."
            from: 0
            to: 64
            stepSize: 2
            value: page.settings.lockBlur
            suffix: " px"
            onMoved: value => page.settings.lockBlur = Math.round(value)
        }

        SettingSlider {
            theme: page.theme
            title: "Background dim"
            description: "Dark overlay over the lock-screen background."
            from: 0
            to: 0.85
            stepSize: 0.05
            value: page.settings.lockDim
            valueText: Math.round(page.settings.lockDim * 100) + "%"
            onMoved: value => page.settings.lockDim = value
        }
    }

    SectionTitle {
        theme: page.theme
        text: "CLOCK & PROMPT"
    }

    SettingGroup {
        theme: page.theme

        SettingChoice {
            theme: page.theme
            title: "Time format"
            description: "Clock format on the lock screen."
            divider: false
            options: ["24-hour", "12-hour"]
            values: ["24h", "12h"]
            currentValue: page.settings.lockClockFormat
            onSelected: value => page.settings.lockClockFormat = value
        }

        SettingToggle {
            theme: page.theme
            title: "Show date"
            description: "Show the day and date under the lock-screen clock."
            checked: page.settings.lockShowDate
            onToggled: checked => page.settings.lockShowDate = checked
        }

        SettingChoice {
            theme: page.theme
            title: "Date style"
            description: "How the date under the lock-screen clock is written."
            visible: page.settings.lockShowDate
            options: ["Long", "Short", "ISO"]
            values: ["long", "short", "iso"]
            currentValue: page.settings.lockDateFormat
            onSelected: value => page.settings.lockDateFormat = value
        }

        SettingToggle {
            theme: page.theme
            title: "Show username"
            description: "Display the signed-in username above the password field."
            checked: page.settings.lockShowUser
            onToggled: checked => page.settings.lockShowUser = checked
        }

        SettingToggle {
            theme: page.theme
            title: "Show unlock hint"
            description: "Show a prompt while the lock screen is idle."
            checked: page.settings.lockShowHint
            onToggled: checked => page.settings.lockShowHint = checked
        }

        SettingText {
            theme: page.theme
            title: "Unlock hint text"
            description: "Text shown while the lock screen is idle."
            visible: page.settings.lockShowHint
            value: page.settings.lockHintText
            placeholder: "PRESS ANY KEY TO UNLOCK"
            onEdited: text => {
                if (text.trim().length > 0)
                    page.settings.lockHintText = text;
            }
        }

        SettingText {
            theme: page.theme
            title: "Password placeholder"
            description: "Placeholder shown inside the empty password box."
            value: page.settings.lockPasswordPlaceholder
            placeholder: "Password..."
            onEdited: text => {
                if (text.trim().length > 0)
                    page.settings.lockPasswordPlaceholder = text;
            }
        }

        SettingSlider {
            theme: page.theme
            title: "Prompt hide timeout"
            description: "How long the empty password box stays visible after you stop typing."
            from: 1000
            to: 10000
            stepSize: 500
            value: page.settings.lockHideTimeout
            valueText: (Math.round(page.settings.lockHideTimeout / 100) / 10).toFixed(1) + " s"
            onMoved: value => page.settings.lockHideTimeout = Math.round(value)
        }
    }

    InfoNote {
        theme: page.theme
        icon: "󰍹"
        text: "The captured screenshot is temporary and removed after the session unlocks."
    }

    InfoNote {
        theme: page.theme
        icon: "󰌾"
        text: "Run ~/.config/quickshell/lockscreen/lock.sh to lock the session."
    }
}
