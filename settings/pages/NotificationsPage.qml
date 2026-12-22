import QtQuick
import "../components/"

PageContent {
    id: page

    property var settings

    icon: "󰂚"
    title: "Notifications"
    description: "Toast lifetime, history, and saved notification state."

    SectionTitle {
        theme: page.theme
        text: "TOASTS"
    }

    SettingGroup {
        theme: page.theme

        SettingToggle {
            theme: page.theme
            title: "Do not disturb"
            description: "Keep new notifications in history without showing a toast on the pill."
            divider: false
            checked: page.settings.doNotDisturb
            onToggled: checked => page.settings.doNotDisturb = checked
        }

        SettingSlider {
            theme: page.theme
            title: "Toast duration"
            description: "How long a notification stays on the pill after it arrives."
            from: 1000
            to: 30000
            stepSize: 500
            value: page.settings.notificationTimeout
            valueText: (Math.round(page.settings.notificationTimeout / 100) / 10).toFixed(1) + " s"
            onMoved: value => page.settings.notificationTimeout = Math.round(value)
        }

        SettingSlider {
            theme: page.theme
            title: "Toast width"
            description: "Width of the notification toast on the pill."
            from: 300
            to: 600
            stepSize: 10
            value: page.settings.notificationWidth
            suffix: " px"
            onMoved: value => page.settings.notificationWidth = Math.round(value)
        }
    }

    SectionTitle {
        theme: page.theme
        text: "HISTORY"
    }

    SettingGroup {
        theme: page.theme

        SettingToggle {
            theme: page.theme
            title: "Keep expired notifications"
            description: "Expired toasts stay in the dashboard history until you dismiss them."
            divider: false
            checked: page.settings.keepExpiredNotifications
            onToggled: checked => page.settings.keepExpiredNotifications = checked
        }

        SettingSlider {
            theme: page.theme
            title: "History limit"
            description: "Maximum notifications kept in the dashboard history."
            from: 10
            to: 200
            stepSize: 10
            value: page.settings.notificationHistoryLimit
            valueText: Math.round(page.settings.notificationHistoryLimit) + " items"
            onMoved: value => page.settings.notificationHistoryLimit = Math.round(value)
        }

        SettingToggle {
            theme: page.theme
            title: "Expand history cards by default"
            description: "New notifications open with their full body visible in the history tab."
            checked: page.settings.notificationExpanded
            onToggled: checked => page.settings.notificationExpanded = checked
        }

        SettingToggle {
            theme: page.theme
            title: "Remember history"
            description: "Restore saved history on startup. Stored in ~/.cache/rosewood_notifications.json."
            checked: page.settings.notificationPersist
            onToggled: checked => page.settings.notificationPersist = checked
        }
    }

    InfoNote {
        theme: page.theme
        text: "When Keep expired notifications is off, notifications are removed from history as soon as their toast expires."
    }
}
