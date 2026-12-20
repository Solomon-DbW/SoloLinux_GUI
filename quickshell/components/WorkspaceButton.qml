import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts
import qs.services

// One numbered workspace cell. Instantiate from a Repeater with an integer model.
Rectangle {
    id: cell

    required property int index

    Layout.preferredWidth: 20
    Layout.preferredHeight: parent.height
    color: "transparent"

    property var workspace: Hyprland.workspaces.values.find(ws => ws.id === index + 1) ?? null
    property bool isActive: Hyprland.focusedWorkspace?.id === (index + 1)
    property bool hasWindows: workspace !== null

    Text {
        text: cell.index + 1
        color: cell.isActive ? Theme.workspaceActive : (cell.hasWindows ? Theme.workspaceOccupied : Theme.workspaceEmpty)
        font.pixelSize: Theme.fontSize
        font.family: Theme.fontFamily
        font.bold: true
        anchors.centerIn: parent
    }

    Rectangle {
        width: 20
        height: 3
        color: cell.isActive ? Theme.workspaceIndicatorActive : Theme.workspaceIndicatorInactive
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
    }

    MouseArea {
        anchors.fill: parent
        onClicked: Hyprland.dispatch(
            Hyprland.usingLua
                ? "hl.dsp.focus({workspace = " + (cell.index + 1) + "})"
                : "workspace " + (cell.index + 1)
        )
    }
}
