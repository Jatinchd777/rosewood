import QtQuick
import "../components/"

PageContent {
    id: page

    property var settings

    icon: "󰅍"
    title: "Clipboard"
    description: "Clipboard history size, capture, and persistence."

    SectionTitle {
        theme: page.theme
        text: "HISTORY"
    }

    SettingGroup {
        theme: page.theme

        SettingSlider {
            theme: page.theme
            title: "History limit"
            description: "Maximum clipboard entries kept while the shell is running."
            divider: false
            from: 5
            to: 100
            stepSize: 5
            value: page.settings.clipboardHistoryLimit
            valueText: Math.round(page.settings.clipboardHistoryLimit) + " items"
            onMoved: value => page.settings.clipboardHistoryLimit = Math.round(value)
        }

        SettingToggle {
            theme: page.theme
            title: "Watch images"
            description: "Keep copied images in clipboard history. Turn off to capture text only."
            checked: page.settings.clipboardWatchImages
            onToggled: checked => page.settings.clipboardWatchImages = checked
        }

        SettingToggle {
            theme: page.theme
            title: "Remember text history"
            description: "Restore copied text on startup. Images are never persisted."
            checked: page.settings.clipboardPersist
            onToggled: checked => page.settings.clipboardPersist = checked
        }
    }

    InfoNote {
        theme: page.theme
        text: "Image entries live in /tmp and are cleared when the shell restarts. Saved text lives in ~/.cache/rosewood_clipboard.json."
    }
}
