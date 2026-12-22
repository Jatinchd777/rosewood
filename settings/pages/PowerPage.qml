import QtQuick
import QtQuick.Layouts
import "../components/"

PageContent {
    id: page

    property var settings

    icon: "󰐥"
    title: "Power Menu"
    description: "Actions available in the power menu and confirmation behavior."

    SectionTitle {
        theme: page.theme
        text: "MENU ACTIONS"
    }

    GridLayout {
        width: parent ? parent.width : 0
        columns: 3
        columnSpacing: 8
        rowSpacing: 8

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰐥"
            title: "Power off"
            checked: page.settings.powerShowPower
            onToggled: checked => page.settings.powerShowPower = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰜉"
            title: "Reboot"
            checked: page.settings.powerShowReboot
            onToggled: checked => page.settings.powerShowReboot = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰤄"
            title: "Suspend"
            checked: page.settings.powerShowSuspend
            onToggled: checked => page.settings.powerShowSuspend = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰒲"
            title: "Hibernate"
            checked: page.settings.powerShowHibernate
            onToggled: checked => page.settings.powerShowHibernate = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰌾"
            title: "Lock"
            checked: page.settings.powerShowLock
            onToggled: checked => page.settings.powerShowLock = checked
        }

        ToggleTile {
            theme: page.theme
            Layout.fillWidth: true
            icon: "󰍃"
            title: "Log out"
            checked: page.settings.powerShowLogout
            onToggled: checked => page.settings.powerShowLogout = checked
        }
    }

    InfoNote {
        theme: page.theme
        icon: "󰋽"
        text: "Hibernate requires a configured swap file or partition. Log out exits the Hyprland session. Disabled actions are hidden from the power menu."
    }

    SectionTitle {
        theme: page.theme
        text: "SAFETY"
    }

    SettingGroup {
        theme: page.theme

        SettingToggle {
            theme: page.theme
            title: "Ask for confirmation"
            description: "Require a second click or Enter before running a power action."
            divider: false
            checked: page.settings.powerConfirm
            onToggled: checked => page.settings.powerConfirm = checked
        }
    }
}
