import QtQuick
import Quickshell
import "../components/"

PageContent {
    id: page

    property var settings

    readonly property var screenNames: {
        const names = [""];
        for (const screen of Quickshell.screens)
            names.push(screen.name);
        if (page.settings.barScreen !== "" && names.indexOf(page.settings.barScreen) === -1)
            names.push(page.settings.barScreen);
        return names;
    }

    readonly property var screenLabels: {
        const labels = ["Auto"];
        for (let i = 1; i < screenNames.length; i++)
            labels.push(screenNames[i]);
        return labels;
    }

    icon: "󰍹"
    title: "Bar"
    description: "Placement, motion, and opacity of the top pill."

    SectionTitle {
        theme: page.theme
        text: "PLACEMENT"
    }

    SettingGroup {
        theme: page.theme

        SettingChoice {
            theme: page.theme
            title: "Monitor"
            description: "Output the pill is placed on. Auto follows the compositor."
            divider: false
            options: page.screenLabels
            values: page.screenNames
            currentValue: page.settings.barScreen
            onSelected: value => page.settings.barScreen = value
        }

        SettingSlider {
            theme: page.theme
            title: "Top margin"
            description: "Gap between the top screen edge and the pill."
            from: 0
            to: 40
            stepSize: 1
            value: page.settings.marginTop
            suffix: " px"
            onMoved: value => page.settings.marginTop = Math.round(value)
        }

        SettingSlider {
            theme: page.theme
            title: "Horizontal offset"
            description: "Shift the pill left or right from the screen center."
            from: -500
            to: 500
            stepSize: 5
            value: page.settings.barOffsetX
            suffix: " px"
            onMoved: value => page.settings.barOffsetX = Math.round(value)
        }

        SettingSlider {
            theme: page.theme
            title: "Exclusive zone"
            description: "Space reserved for the bar. Set to 0 to let windows use the full screen."
            from: 0
            to: 80
            stepSize: 1
            value: page.settings.exclusiveZone
            suffix: " px"
            onMoved: value => page.settings.exclusiveZone = Math.round(value)
        }

        SettingSlider {
            theme: page.theme
            title: "Workspace dots"
            description: "How many workspace indicators to show in the pill and dashboard."
            from: 1
            to: 10
            stepSize: 1
            value: page.settings.workspaceCount
            valueText: Math.round(page.settings.workspaceCount) + " dots"
            onMoved: value => page.settings.workspaceCount = Math.round(value)
        }
    }

    SectionTitle {
        theme: page.theme
        text: "APPEARANCE & MOTION"
    }

    SettingGroup {
        theme: page.theme

        SettingSlider {
            theme: page.theme
            title: "Background opacity"
            description: "How much of the wallpaper shows through the pill and this settings window."
            divider: false
            from: 0.2
            to: 1
            stepSize: 0.05
            value: page.settings.backgroundOpacity
            valueText: Math.round(page.settings.backgroundOpacity * 100) + "%"
            onMoved: value => page.settings.backgroundOpacity = value
        }

        SettingToggle {
            theme: page.theme
            title: "Show seconds on the pill"
            description: "Include seconds in the pill's idle clock. The pill widens slightly to fit them."
            checked: page.settings.barShowSeconds
            onToggled: checked => page.settings.barShowSeconds = checked
        }

        SettingToggle {
            theme: page.theme
            title: "Open dashboard on hover"
            description: "Expand the pill into the hover dashboard when the pointer rests on it."
            checked: page.settings.barHoverEnabled
            onToggled: checked => page.settings.barHoverEnabled = checked
        }

        SettingSlider {
            theme: page.theme
            title: "Hover delay"
            description: "How long the pointer must rest on the pill before the dashboard opens."
            visible: page.settings.barHoverEnabled
            from: 0
            to: 1000
            stepSize: 50
            value: page.settings.barHoverDelay
            valueText: page.settings.barHoverDelay === 0 ? "Instant" : (page.settings.barHoverDelay / 1000).toFixed(2) + " s"
            onMoved: value => page.settings.barHoverDelay = Math.round(value)
        }

        SettingToggle {
            theme: page.theme
            title: "Reduce motion"
            description: "Skip the pill size, radius, and colour transitions."
            checked: page.settings.barReduceMotion
            onToggled: checked => page.settings.barReduceMotion = checked
        }

        SettingSlider {
            theme: page.theme
            title: "Animation speed"
            description: "Multiplier for pill size, radius, and colour transitions. Lower is slower."
            visible: !page.settings.barReduceMotion
            from: 0.25
            to: 2.0
            stepSize: 0.05
            value: page.settings.barAnimationSpeed
            valueText: page.settings.barAnimationSpeed.toFixed(2) + "×"
            onMoved: value => page.settings.barAnimationSpeed = Math.round(value * 100) / 100
        }
    }

    SectionTitle {
        theme: page.theme
        text: "BEHAVIOR"
    }

    SettingGroup {
        theme: page.theme

        SettingSlider {
            theme: page.theme
            title: "Status popup duration"
            description: "How long volume, brightness, and workspace changes stay on the pill."
            divider: false
            from: 500
            to: 5000
            stepSize: 100
            value: page.settings.statusDuration
            valueText: (Math.round(page.settings.statusDuration / 100) / 10).toFixed(1) + " s"
            onMoved: value => page.settings.statusDuration = Math.round(value)
        }
    }

    InfoNote {
        theme: page.theme
        text: "The bar updates as soon as a value changes, without restarting the shell."
    }
}
