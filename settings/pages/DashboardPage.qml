import QtQuick
import "../components/"

PageContent {
    id: page

    property var settings

    readonly property var tabNames: ["Clock", "Media", "Controls", "Notifications"]

    icon: "󰕮"
    title: "Dashboard"
    description: "Clock, weather, widgets, and media for the hover dashboard."

    SectionTitle {
        theme: page.theme
        text: "CLOCK"
    }

    SettingGroup {
        theme: page.theme

        SettingChoice {
            theme: page.theme
            title: "Time format"
            description: "Used by the pill and the dashboard clock."
            divider: false
            options: ["12-hour", "24-hour"]
            values: ["12h", "24h"]
            currentValue: page.settings.clockFormat
            onSelected: value => page.settings.clockFormat = value
        }

        SettingToggle {
            theme: page.theme
            title: "Show seconds"
            description: "Show seconds on the hover dashboard clock."
            checked: page.settings.showSeconds
            onToggled: checked => page.settings.showSeconds = checked
        }

        SettingToggle {
            theme: page.theme
            title: "Show date"
            description: "Show the date under the clock in the hover dashboard."
            checked: page.settings.showDate
            onToggled: checked => page.settings.showDate = checked
        }

        SettingChoice {
            theme: page.theme
            title: "Date style"
            description: "How the date under the dashboard clock is written."
            visible: page.settings.showDate
            options: ["Long", "Short", "ISO", "Custom"]
            values: ["long", "short", "iso", "custom"]
            currentValue: page.settings.dateFormat
            onSelected: value => page.settings.dateFormat = value
        }

        SettingText {
            theme: page.theme
            title: "Custom date pattern"
            description: "Qt date pattern used when Date style is Custom, for example yyyy-MM-dd or ddd, d MMM."
            visible: page.settings.showDate && page.settings.dateFormat === "custom"
            value: page.settings.customDateFormat
            placeholder: "yyyy-MM-dd"
            onEdited: text => {
                if (text.trim().length > 0)
                    page.settings.customDateFormat = text;
            }
        }
    }

    SectionTitle {
        theme: page.theme
        text: "WEATHER"
    }

    SettingGroup {
        theme: page.theme

        SettingToggle {
            theme: page.theme
            title: "Show weather"
            description: "Display current conditions on the dashboard clock tab."
            divider: false
            checked: page.settings.showWeather
            onToggled: checked => page.settings.showWeather = checked
        }

        SettingText {
            theme: page.theme
            title: "Location"
            description: "City name passed to wttr.in."
            visible: page.settings.showWeather
            value: page.settings.weatherLocation
            placeholder: "Chandigarh"
            onEdited: text => {
                if (text.trim().length > 0)
                    page.settings.weatherLocation = text;
            }
        }

        SettingChoice {
            theme: page.theme
            title: "Units"
            description: "Temperature unit used by the weather widget."
            visible: page.settings.showWeather
            options: ["Metric", "Imperial"]
            values: ["metric", "imperial"]
            currentValue: page.settings.weatherUnit
            onSelected: value => page.settings.weatherUnit = value
        }

        SettingSlider {
            theme: page.theme
            title: "Refresh interval"
            description: "How often to fetch the weather from wttr.in."
            visible: page.settings.showWeather
            from: 5
            to: 120
            stepSize: 5
            value: page.settings.weatherRefresh
            suffix: " min"
            onMoved: value => page.settings.weatherRefresh = Math.round(value)
        }
    }

    SectionTitle {
        theme: page.theme
        text: "WIDGETS"
    }

    SettingGroup {
        theme: page.theme

        SettingToggle {
            theme: page.theme
            title: "CPU usage"
            description: "Show the CPU widget on the clock tab."
            divider: false
            checked: page.settings.showCpu
            onToggled: checked => page.settings.showCpu = checked
        }

        SettingSlider {
            theme: page.theme
            title: "CPU refresh interval"
            description: "How often CPU usage is sampled."
            visible: page.settings.showCpu
            from: 1
            to: 10
            stepSize: 1
            value: page.settings.cpuInterval
            suffix: " s"
            onMoved: value => page.settings.cpuInterval = Math.round(value)
        }

        SettingToggle {
            theme: page.theme
            title: "RAM usage"
            description: "Show the RAM widget on the clock tab."
            checked: page.settings.showRam
            onToggled: checked => page.settings.showRam = checked
        }

        SettingSlider {
            theme: page.theme
            title: "RAM refresh interval"
            description: "How often memory usage is sampled."
            visible: page.settings.showRam
            from: 1
            to: 30
            stepSize: 1
            value: page.settings.ramInterval
            suffix: " s"
            onMoved: value => page.settings.ramInterval = Math.round(value)
        }

        SettingToggle {
            theme: page.theme
            title: "Ping latency"
            description: "Show the network latency widget on the clock tab."
            checked: page.settings.showPing
            onToggled: checked => page.settings.showPing = checked
        }

        SettingText {
            theme: page.theme
            title: "Ping target"
            description: "Host or IP address pinged for the latency widget."
            visible: page.settings.showPing
            value: page.settings.pingTarget
            placeholder: "1.1.1.1"
            onEdited: text => {
                if (text.trim().length > 0)
                    page.settings.pingTarget = text;
            }
        }

        SettingSlider {
            theme: page.theme
            title: "Ping interval"
            description: "How often the ping target is checked."
            visible: page.settings.showPing
            from: 1
            to: 60
            stepSize: 1
            value: page.settings.pingInterval
            suffix: " s"
            onMoved: value => page.settings.pingInterval = Math.round(value)
        }

        SettingToggle {
            theme: page.theme
            title: "Battery"
            description: "Show the battery widget on the clock tab."
            checked: page.settings.showBattery
            onToggled: checked => page.settings.showBattery = checked
        }

        SettingToggle {
            theme: page.theme
            title: "Wi-Fi network"
            description: "Show the current Wi-Fi network on the clock tab."
            checked: page.settings.showWifi
            onToggled: checked => page.settings.showWifi = checked
        }

        SettingToggle {
            theme: page.theme
            title: "Username"
            description: "Show the signed-in user in the corner of the clock tab."
            checked: page.settings.showUser
            onToggled: checked => page.settings.showUser = checked
        }

        SettingToggle {
            theme: page.theme
            title: "Hostname"
            description: "Show the machine hostname in the corner of the clock tab."
            checked: page.settings.showHost
            onToggled: checked => page.settings.showHost = checked
        }
    }

    SectionTitle {
        theme: page.theme
        text: "MEDIA"
    }

    SettingGroup {
        theme: page.theme

        SettingSlider {
            theme: page.theme
            title: "Scroll volume step"
            description: "How much the player volume changes per scroll step on the album art."
            divider: false
            from: 0.01
            to: 0.2
            stepSize: 0.01
            value: page.settings.mediaVolumeStep
            valueText: Math.round(page.settings.mediaVolumeStep * 100) + "%"
            onMoved: value => page.settings.mediaVolumeStep = Math.round(value * 100) / 100
        }

        SettingToggle {
            theme: page.theme
            title: "Scroll long track titles"
            description: "Marquee the title on the media tab when it is too long to fit."
            checked: page.settings.mediaMarquee
            onToggled: checked => page.settings.mediaMarquee = checked
        }
    }

    SectionTitle {
        theme: page.theme
        text: "STARTUP"
    }

    SettingGroup {
        theme: page.theme

        SettingChoice {
            theme: page.theme
            title: "Default tab"
            description: "Which dashboard page is selected when it opens."
            divider: false
            options: page.tabNames
            values: [0, 1, 2, 3]
            currentValue: page.settings.defaultDashboardTab
            onSelected: value => page.settings.defaultDashboardTab = value
        }
    }
}
