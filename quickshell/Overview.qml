pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import Quickshell.Io
import Quickshell.Hyprland
import QtQuick
import QtQuick.Layouts

// Full-screen workspace overview for Hyprland.
// Toggle with: qs ipc call overview toggle
Scope {
    id: overview

    property bool shown: false
    property int workspaceCount: 10
    property int columns: 5
    property string fontFamily: "Noto Sans"

    // Colours
    property color colBg: "#292929"
    property color colCard: "#2b2b2b"
    property color colActive: "#414a4a"
    property color colBorder: "#454545"
    property color colPreview: "#272828"
    property color colAccent: "#b2e5df"
    property color colText: "#e6e6e6"
    property color colSubtext: "#a8adad"

    // Workspace id (as text) -> monitor name, from Hyprland's workspace rules
    property var ruleMonitors: ({})

    readonly property var monitors: Hyprland.monitors.values.slice().sort((a, b) => a.x - b.x || a.y - b.y)
    readonly property var windows: Hyprland.toplevels.values.filter(t => (t.workspace?.id ?? -1) > 0)

    // 1..workspaceCount plus any higher ones in use, grouped by monitor
    readonly property var workspaceIds: {
        var ids = []
        for (var i = 1; i <= workspaceCount; i++)
            ids.push(i)
        for (var ws of Hyprland.workspaces.values)
            if (ws.id > workspaceCount)
                ids.push(ws.id)

        var order = monitors.map(m => m.name)
        return ids.sort((a, b) => order.indexOf(monitorFor(a)) - order.indexOf(monitorFor(b)) || a - b)
    }

    function workspaceById(id) {
        return Hyprland.workspaces.values.find(ws => ws.id === id) ?? null
    }

    // An unused workspace with no rule would open on the focused monitor
    function monitorFor(id) {
        return workspaceById(id)?.monitor?.name
            ?? ruleMonitors[String(id)]
            ?? Hyprland.focusedMonitor?.name
            ?? ""
    }

    function windowsOn(id) {
        return windows.filter(t => t.workspace?.id === id).sort((a, b) => {
            var p = a.lastIpcObject?.at ?? [0, 0]
            var q = b.lastIpcObject?.at ?? [0, 0]
            return p[0] - q[0] || p[1] - q[1]
        })
    }

    function plural(n, word) {
        return n + " " + word + (n === 1 ? "" : "s")
    }

    function open() {
        Hyprland.refreshMonitors()
        Hyprland.refreshWorkspaces()
        Hyprland.refreshToplevels()
        rulesProc.running = true
        window.screen = Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name)
            ?? Quickshell.screens[0]
        shown = true
    }

    function toggle() {
        if (shown) shown = false
        else open()
    }

    // Works with both the classic and the Lua Hyprland config
    function run(classic, lua) {
        shown = false
        Hyprland.dispatch(Hyprland.usingLua ? lua : classic)
    }

    function goToWorkspace(id) {
        run("workspace " + id, "hl.dsp.focus({workspace = " + id + "})")
    }

    function goToWindow(address) {
        var target = "address:0x" + address
        run("focuswindow " + target, "hl.dsp.focus({window = \"" + target + "\"})")
    }

    function goToMonitor(name) {
        run("focusmonitor " + name, "hl.dsp.focus({monitor = \"" + name + "\"})")
    }

    IpcHandler {
        target: "overview"
        function toggle(): void { overview.toggle() }
    }

    Process {
        id: rulesProc
        command: ["hyprctl", "workspacerules", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var result = {}
                    for (var rule of JSON.parse(text)) {
                        if (!rule.monitor) continue
                        var monitor = overview.monitors.find(m =>
                            m.name === rule.monitor || "desc:" + m.description === rule.monitor)
                        if (monitor) result[rule.workspaceString] = monitor.name
                    }
                    overview.ruleMonitors = result
                } catch (e) {
                    console.warn("Could not read workspace rules:", e)
                }
            }
        }
    }

    component Label: Text {
        color: overview.colText
        font.family: overview.fontFamily
        font.pixelSize: 12
        textFormat: Text.PlainText
        elide: Text.ElideRight
    }

    PanelWindow {
        id: window
        visible: overview.shown
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: overview.colBg
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "quickshell-overview"

        Item {
            anchors.fill: parent
            focus: true

            // Esc closes; 1-9 and 0 jump to a workspace
            Keys.onPressed: event => {
                if (event.key === Qt.Key_Escape)
                    overview.shown = false
                else if (event.key >= Qt.Key_0 && event.key <= Qt.Key_9)
                    overview.goToWorkspace(event.key === Qt.Key_0 ? 10 : event.key - Qt.Key_0)
                else
                    return
                event.accepted = true
            }

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 8
                spacing: 12

                // Header
                RowLayout {
                    Layout.fillWidth: true

                    Label {
                        text: "Workspace Overview"
                        font.pixelSize: 21
                        font.bold: true
                        Layout.fillWidth: true
                    }
                    Label {
                        text: overview.plural(overview.monitors.length, "monitor") + " · "
                            + overview.plural(overview.workspaceIds.length, "workspace") + " · "
                            + overview.plural(overview.windows.length, "app")
                        color: overview.colSubtext
                        font.pixelSize: 13
                    }
                }

                // Monitor cards
                RowLayout {
                    Layout.fillWidth: true
                    spacing: 8

                    Repeater {
                        model: ScriptModel { values: overview.monitors }

                        Rectangle {
                            id: monitorCard
                            required property var modelData
                            readonly property var ids: overview.workspaceIds.filter(id => overview.monitorFor(id) === modelData.name)
                            readonly property int apps: overview.windows.filter(t => ids.includes(t.workspace?.id)).length

                            Layout.fillWidth: true
                            Layout.preferredWidth: 1
                            Layout.preferredHeight: 58
                            radius: 10
                            color: modelData.focused ? overview.colActive : overview.colCard
                            border.width: modelData.focused ? 2 : 1
                            border.color: modelData.focused ? overview.colAccent : overview.colBorder

                            MouseArea {
                                anchors.fill: parent
                                onClicked: overview.goToMonitor(monitorCard.modelData.name)
                            }

                            ColumnLayout {
                                anchors.fill: parent
                                anchors.margins: 8
                                spacing: 2

                                RowLayout {
                                    Label {
                                        text: monitorCard.modelData.name
                                        font.pixelSize: 13
                                        font.bold: true
                                        Layout.fillWidth: true
                                    }
                                    Label {
                                        visible: monitorCard.modelData.focused
                                        text: "Focused"
                                        color: overview.colAccent
                                        font.bold: true
                                        font.pixelSize: 11
                                    }
                                    Label {
                                        text: overview.plural(monitorCard.apps, "app")
                                        color: overview.colSubtext
                                        font.pixelSize: 11
                                    }
                                }
                                Label {
                                    text: "Workspaces  " + monitorCard.ids.join(" · ")
                                    color: overview.colSubtext
                                    font.pixelSize: 11
                                    Layout.fillWidth: true
                                }
                            }
                        }
                    }
                }

                // Workspace grid
                GridLayout {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    columns: overview.columns
                    rowSpacing: 8
                    columnSpacing: 8
                    uniformCellWidths: true
                    uniformCellHeights: true

                    Repeater {
                        model: ScriptModel { values: overview.workspaceIds }

                        Rectangle {
                            id: card
                            required property int modelData
                            readonly property var workspace: overview.workspaceById(modelData)
                            readonly property var apps: overview.windowsOn(modelData)
                            // The workspace currently on screen on its monitor
                            readonly property bool current: workspace?.active ?? false

                            Layout.fillWidth: true
                            Layout.fillHeight: true
                            Layout.preferredWidth: 1
                            Layout.preferredHeight: 1
                            radius: 10
                            color: current ? overview.colActive : overview.colCard
                            border.width: current || cardArea.containsMouse ? 2 : 1
                            border.color: cardArea.containsMouse ? overview.colAccent
                                : current ? overview.colActive : overview.colBorder

                            MouseArea {
                                id: cardArea
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: overview.goToWorkspace(card.modelData)
                            }

                            Label {
                                x: 8
                                y: 9
                                text: card.modelData
                                font.pixelSize: 13
                                font.bold: true
                            }

                            Rectangle {
                                anchors.top: parent.top
                                anchors.right: parent.right
                                anchors.margins: 8
                                width: badge.implicitWidth + 12
                                height: 18
                                radius: 9
                                color: card.current ? "#2c3a39" : "#3a4141"

                                Label {
                                    id: badge
                                    anchors.centerIn: parent
                                    text: overview.monitorFor(card.modelData)
                                    color: card.current ? overview.colAccent : overview.colText
                                    font.pixelSize: 10
                                    font.bold: true
                                }
                            }

                            Label {
                                visible: card.apps.length === 0
                                anchors.horizontalCenter: parent.horizontalCenter
                                anchors.bottom: parent.bottom
                                anchors.bottomMargin: 8
                                text: "Empty"
                                color: overview.colSubtext
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 6
                                anchors.topMargin: 34
                                spacing: 6
                                uniformCellSizes: true

                                Repeater {
                                    model: ScriptModel { values: card.apps }

                                    ClippingRectangle {
                                        id: tile
                                        required property var modelData
                                        readonly property string appId: modelData.wayland?.appId
                                            || modelData.lastIpcObject?.class || "unknown"
                                        readonly property var entry: DesktopEntries.heuristicLookup(appId)

                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        Layout.preferredWidth: 1
                                        radius: 6
                                        color: overview.colPreview

                                        ColumnLayout {
                                            anchors.fill: parent
                                            spacing: 0

                                            Item {
                                                id: previewArea
                                                Layout.fillWidth: true
                                                Layout.fillHeight: true

                                                ScreencopyView {
                                                    anchors.centerIn: parent
                                                    constraintSize: Qt.size(previewArea.width, previewArea.height)
                                                    captureSource: overview.shown ? tile.modelData.wayland : null
                                                    live: true
                                                }
                                            }

                                            Rectangle {
                                                Layout.fillWidth: true
                                                Layout.preferredHeight: 36
                                                color: "#232424"

                                                RowLayout {
                                                    anchors.fill: parent
                                                    anchors.margins: 6
                                                    spacing: 6

                                                    IconImage {
                                                        implicitSize: 18
                                                        source: Quickshell.iconPath(tile.entry?.icon || tile.appId,
                                                                                    "application-x-executable")
                                                    }
                                                    ColumnLayout {
                                                        Layout.fillWidth: true
                                                        spacing: 0

                                                        Label {
                                                            text: tile.appId
                                                            font.pixelSize: 11
                                                            font.bold: true
                                                            Layout.fillWidth: true
                                                        }
                                                        Label {
                                                            text: tile.modelData.title
                                                            color: overview.colSubtext
                                                            font.pixelSize: 9
                                                            Layout.fillWidth: true
                                                        }
                                                    }
                                                }
                                            }
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: overview.goToWindow(tile.modelData.address)
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
