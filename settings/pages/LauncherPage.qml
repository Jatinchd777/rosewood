import QtQuick
import "../components/"

PageContent {
    id: page

    property var settings

    function columnLabel(value) {
        const count = Math.round(value);
        return count + (count === 1 ? " column" : " columns");
    }

    icon: "󰀻"
    title: "Launcher"
    description: "Grid layout, window size, and modes for the application launcher."

    SectionTitle {
        theme: page.theme
        text: "LAYOUT"
    }

    SettingGroup {
        theme: page.theme

        SettingSlider {
            theme: page.theme
            title: "Columns"
            description: "Number of application columns in the launcher."
            divider: false
            from: 1
            to: 4
            stepSize: 1
            value: page.settings.launcherColumns
            valueText: page.columnLabel(page.settings.launcherColumns)
            onMoved: value => page.settings.launcherColumns = Math.round(value)
        }

        SettingSlider {
            theme: page.theme
            title: "Icon size"
            description: "Application icon size in the launcher grid."
            from: 20
            to: 48
            stepSize: 2
            value: page.settings.launcherIconSize
            suffix: " px"
            onMoved: value => page.settings.launcherIconSize = Math.round(value)
        }

        SettingSlider {
            theme: page.theme
            title: "Window width"
            description: "Width of the launcher panel."
            from: 400
            to: 1000
            stepSize: 10
            value: page.settings.launcherWidth
            suffix: " px"
            onMoved: value => page.settings.launcherWidth = Math.round(value)
        }

        SettingSlider {
            theme: page.theme
            title: "Window height"
            description: "Height of the launcher panel."
            from: 300
            to: 800
            stepSize: 10
            value: page.settings.launcherHeight
            suffix: " px"
            onMoved: value => page.settings.launcherHeight = Math.round(value)
        }

        SettingSlider {
            theme: page.theme
            title: "Search result limit"
            description: "Maximum matches shown while typing. Browsing without a query still shows every app."
            from: 5
            to: 100
            stepSize: 5
            value: page.settings.launcherMaxResults
            valueText: Math.round(page.settings.launcherMaxResults) + " apps"
            onMoved: value => page.settings.launcherMaxResults = Math.round(value)
        }
    }

    SectionTitle {
        theme: page.theme
        text: "MODES & FILTERS"
    }

    SettingGroup {
        theme: page.theme

        SettingText {
            theme: page.theme
            title: "Shell command"
            description: "Program used to run shell-mode commands, for example zsh, bash, or fish."
            divider: false
            value: page.settings.launcherShell
            placeholder: "zsh"
            onEdited: text => {
                if (text.trim().length > 0)
                    page.settings.launcherShell = text.trim();
            }
        }

        SettingText {
            theme: page.theme
            title: "Calculator prefix"
            description: "Character that starts calculator mode. Leave empty to disable it."
            value: page.settings.launcherCalcPrefix
            placeholder: "="
            onEdited: text => page.settings.launcherCalcPrefix = text
        }

        SettingText {
            theme: page.theme
            title: "Shell prefix"
            description: "Character that starts raw shell mode. Leave empty to disable it."
            value: page.settings.launcherCmdPrefix
            placeholder: ":"
            onEdited: text => page.settings.launcherCmdPrefix = text
        }

        SettingText {
            theme: page.theme
            title: "Excluded apps"
            description: "Comma-separated app names to hide from the launcher."
            value: page.settings.launcherExcludeApps
            placeholder: "App Name, Another App"
            onEdited: text => page.settings.launcherExcludeApps = text
        }

        SettingText {
            theme: page.theme
            title: "Favorite apps"
            description: "Comma-separated app names pinned to the top of the launcher, in this order."
            value: page.settings.launcherFavorites
            placeholder: "Firefox, Kitty"
            onEdited: text => page.settings.launcherFavorites = text
        }
    }

    SectionTitle {
        theme: page.theme
        text: "TIPS"
    }

    InfoNote {
        theme: page.theme
        icon: "󰃬"
        text: "Start a search with " + (page.settings.launcherCalcPrefix || "=") + " for the calculator, or " + (page.settings.launcherCmdPrefix || ":") + " to run a raw shell command."
    }

    InfoNote {
        theme: page.theme
        icon: "󰈊"
        text: "Click an app to launch it, or use the arrow keys and Enter. Escape clears the search, then closes the launcher."
    }
}
