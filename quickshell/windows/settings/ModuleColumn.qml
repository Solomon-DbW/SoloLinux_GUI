import QtQuick
import QtQuick.Layouts
import qs.services

// One drop target column in the bar layout editor (left / center / right / ...).
Rectangle {
    id: column

    required property var modelData
    readonly property string groupKey: modelData.key

    Layout.fillWidth: true
    Layout.fillHeight: true
    Layout.minimumWidth: 115
    radius: 5
    color: "#151b26"
    border.color: "#293344"

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 6
        spacing: 6

        Text {
            text: column.modelData.title
            color: "#b8c7d9"
            font.family: Theme.fontFamily
            font.pixelSize: 10
            font.bold: true
            Layout.alignment: Qt.AlignHCenter
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: "#293344" }

        DropArea {
            Layout.fillWidth: true
            Layout.fillHeight: true
            onDropped: drop => {
                if (drop.source && drop.source.moduleName)
                    Config.moveModule(drop.source.moduleName, column.groupKey)
            }

            ColumnLayout {
                anchors.fill: parent
                spacing: 5

                Repeater {
                    model: Config.moduleGroups[column.groupKey] || []
                    delegate: Rectangle {
                        id: moduleCard
                        required property string modelData
                        property string moduleName: modelData
                        Layout.fillWidth: true
                        Layout.preferredHeight: 29
                        radius: 4
                        color: moduleDrag.active ? "#34516b" : "#252d3b"
                        border.color: "#354256"
                        opacity: moduleDrag.active ? 0.7 : 1
                        Drag.active: moduleDrag.active
                        Drag.source: moduleCard
                        Drag.dragType: Drag.Automatic
                        Drag.supportedActions: Qt.MoveAction
                        Drag.hotSpot.x: width / 2
                        Drag.hotSpot.y: height / 2

                        Text {
                            anchors.centerIn: parent
                            text: Icons.forName(parent.moduleName) + "  " + parent.moduleName
                            color: "#d3dce9"
                            font.family: Theme.fontFamily
                            font.pixelSize: 9
                        }
                        DragHandler { id: moduleDrag; target: null }
                    }
                }
                Item { Layout.fillHeight: true }
            }
        }
    }
}
