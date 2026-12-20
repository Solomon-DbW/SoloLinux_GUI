import QtQuick
import QtQuick.Layouts
import qs.services

// Thin vertical divider between bar items.
Rectangle {
    Layout.preferredWidth: 1
    Layout.preferredHeight: 16
    Layout.alignment: Qt.AlignVCenter
    Layout.leftMargin: 0
    Layout.rightMargin: 8
    color: Theme.separatorColor
}
