import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import qs.services

// Small icon button for the bar, with optional tooltip.
Rectangle {
    id: btn

    property string icon
    property color iconColor: Theme.colFg
    property int iconSize: 16
    property color hoverColor: Qt.darker(Theme.barBackground, 1.25)
    property string tooltip: ""
    property bool pointer: false

    signal clicked()

    Layout.preferredWidth: 24
    Layout.preferredHeight: 22
    radius: 4
    color: area.containsMouse ? hoverColor : "transparent"

    Text {
        anchors.centerIn: parent
        text: btn.icon
        color: btn.iconColor
        font.pixelSize: btn.iconSize
        font.family: Theme.fontFamily
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: btn.pointer ? Qt.PointingHandCursor : Qt.ArrowCursor
        onClicked: btn.clicked()
    }

    ToolTip.visible: btn.tooltip !== "" && area.containsMouse
    ToolTip.text: btn.tooltip
    ToolTip.delay: 500
}
