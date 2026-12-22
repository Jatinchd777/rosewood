import QtQuick
import Quickshell
import "../components/"

PageContent {
    id: page

    property var settings

    icon: "󰸉"
    title: "Wallpaper"
    description: "Wallpaper source, transition, and palette generation."

    SectionTitle {
        theme: page.theme
        text: "SOURCE"
    }

    SettingGroup {
        theme: page.theme

        SettingText {
            theme: page.theme
            title: "Wallpaper directory"
            description: "Folder scanned by the wallpaper picker. ~ is supported."
            divider: false
            value: page.settings.wallpaperDirectory
            placeholder: "~/Pictures/wallpapers"
            onEdited: text => {
                if (text.trim().length > 0)
                    page.settings.wallpaperDirectory = text;
            }
        }
    }

    InfoNote {
        theme: page.theme
        icon: "󰉋"
        text: "Resolved path: " + page.settings.wallpaperDirectoryResolved
    }

    ActionButton {
        theme: page.theme
        width: parent ? parent.width : implicitWidth
        icon: "󰉋"
        text: "Open wallpaper folder"
        onClicked: Quickshell.execDetached(["xdg-open", page.settings.wallpaperDirectoryResolved])
    }

    SectionTitle {
        theme: page.theme
        text: "TRANSITION"
    }

    SettingGroup {
        theme: page.theme

        SettingChoice {
            theme: page.theme
            title: "Effect"
            description: "Auto draws the outline when the wallpaper has a prepared character, otherwise the pixel colonies. Classic keeps awww."
            divider: false
            options: ["Auto", "Contagion", "Outline", "Classic"]
            values: ["auto", "contagion", "outline", "classic"]
            currentValue: page.settings.wallpaperEffect
            onSelected: value => page.settings.wallpaperEffect = value
        }

        SettingSlider {
            theme: page.theme
            title: "Duration"
            description: "Length of the shader transition, and of the awww fallback."
            from: 0
            to: 2
            stepSize: 0.05
            value: page.settings.wallpaperTransition
            decimals: 2
            suffix: " s"
            onMoved: value => page.settings.wallpaperTransition = value
        }

        SettingChoice {
            theme: page.theme
            title: "Fill mode"
            description: "How awww scales the image. The shader transition supports Crop only; other modes use the classic transition."
            options: ["Crop", "Fit", "Stretch", "Center"]
            values: ["crop", "fit", "stretch", "no"]
            currentValue: page.settings.wallpaperResize
            onSelected: value => page.settings.wallpaperResize = value
        }

        SettingChoice {
            theme: page.theme
            title: "Classic transition"
            description: "Animation awww uses when Effect is Classic, the shader is unavailable, or the fill mode is not Crop."
            options: ["Random", "Fade", "Wipe", "Grow", "Wave"]
            values: ["random", "fade", "wipe", "grow", "wave"]
            currentValue: page.settings.wallpaperTransitionType
            onSelected: value => page.settings.wallpaperTransitionType = value
        }
    }

    InfoNote {
        theme: page.theme
        icon: "󰐊"
        text: "Outline needs the optional cut-out environment (scripts/wallfx instalar). Without it, Auto and Outline fall back to Contagion."
    }

    SectionTitle {
        theme: page.theme
        text: "PALETTE"
    }

    SettingGroup {
        theme: page.theme

        SettingToggle {
            theme: page.theme
            title: "Generate palette from wallpaper"
            description: "Run wallust after changing the wallpaper to recolour the shell. Turn off to keep the current palette."
            divider: false
            checked: page.settings.wallpaperGeneratePalette
            onToggled: checked => page.settings.wallpaperGeneratePalette = checked
        }
    }

    SectionTitle {
        theme: page.theme
        text: "PICKER"
    }

    SettingGroup {
        theme: page.theme

        SettingSlider {
            theme: page.theme
            title: "Grid columns"
            description: "Number of wallpaper thumbnails per row in the picker."
            divider: false
            from: 2
            to: 5
            stepSize: 1
            value: page.settings.wallpaperColumns
            valueText: Math.round(page.settings.wallpaperColumns) + " columns"
            onMoved: value => page.settings.wallpaperColumns = Math.round(value)
        }
    }

    SectionTitle {
        theme: page.theme
        text: "OUTLINE MAPS"
    }

    ActionButton {
        theme: page.theme
        width: parent ? parent.width : implicitWidth
        icon: "󰒓"
        text: "Prepare outline maps for folder"
        onClicked: Quickshell.execDetached([page.settings.home + "/.config/quickshell/scripts/wallfx", "warm", page.settings.wallpaperDirectoryResolved])
    }

    InfoNote {
        theme: page.theme
        icon: "󰋽"
        text: "Preparing outline maps runs in the background and may download a ~1 GB model on first use."
    }
}
