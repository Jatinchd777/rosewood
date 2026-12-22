import QtQuick

// Rounded card that groups related setting rows. Rows draw their own top
// divider, so the first row of each group sets `divider: false`.
Rectangle {
    id: root

    property var theme
    default property alias content: column.data

    width: parent ? parent.width : implicitWidth
    height: column.implicitHeight
    radius: 12
    color: Qt.alpha(root.theme.surface_container, 0.55)
    border.width: 1
    border.color: Qt.alpha(root.theme.surface_variant, 0.45)

    Column {
        id: column
        width: parent.width
        spacing: 0
    }
}
