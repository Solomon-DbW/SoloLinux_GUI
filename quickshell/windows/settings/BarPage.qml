import QtQuick
import QtQuick.Layouts
import QtQuick.Controls.Basic
import qs.services

// Bar position and drag-and-drop module layout.
ColumnLayout {
    Layout.fillWidth: true
    Layout.fillHeight: true
    spacing: 14

    Text { text: "Position"; color: "#9daabd"; font.family: Theme.fontFamily; font.pixelSize: 10 }
    RowLayout {
        spacing: 7
        Repeater {
            model: ["Top", "Bottom", "Left", "Right"]
            delegate: Rectangle {
                required property string modelData
                Layout.preferredWidth: 66
                Layout.preferredHeight: 27
                radius: 5
                color: Config.barPosition === modelData ? "#245a7b" : "#202735"
                border.color: Config.barPosition === modelData ? "#63c4f5" : "#303a4b"
                Text { anchors.centerIn: parent; text: parent.modelData; color: "#d7e3f1"; font.family: Theme.fontFamily; font.pixelSize: 10 }
                MouseArea { anchors.fill: parent; onClicked: Config.setBarPosition(parent.modelData) }
            }
        }
    }

    Text { text: "Drag and drop modules to reorder or change their position"; color: "#9daabd"; font.family: Theme.fontFamily; font.pixelSize: 10; Layout.topMargin: 5 }

    GridLayout {
        Layout.fillWidth: true
        Layout.fillHeight: true
        columns: 6
        columnSpacing: 9
        rowSpacing: 8

        Repeater {
            model: [
                { key: "left", title: "  Left" },
                { key: "center", title: "  Center" },
                { key: "right", title: "  Right" },
                { key: "inactive", title: "  Inactive" },
                { key: "dockL", title: "  Dock L" },
                { key: "dockR", title: "  Dock R" }
            ]
            delegate: ModuleColumn {}
        }
    }

    RowLayout {
        Layout.fillWidth: true
        Item { Layout.fillWidth: true }
        Button {
            text: "Save"
            onClicked: { Config.saveLayout(); Config.settingsVisible = false }
            contentItem: Text { text: parent.text; color: "#07131c"; font.family: Theme.fontFamily; font.pixelSize: 10; font.bold: true; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter }
            background: Rectangle { radius: 5; color: "#77c9f2" }
        }
    }
}
