pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Bar layout, dock options and persistence of the non-colour settings.
Singleton {
    id: root

    // Touching any Config property instantiates the singleton; this makes that explicit.
    function init() {}

    // Settings window state
    property string settingsPage: "Bar Settings"
    property bool settingsVisible: false

    // Bar layout. Module groups are persisted independently of colours.
    property string barPosition: "Top"
    property bool layoutLoaded: false
    property var moduleGroups: ({
        left: ["Launcher", "Calendar", "Memory", "System Group", "Bluetooth"],
        center: ["Workspaces", "Notifications", "Notepad"],
        right: ["Equalizer", "Volume", "Clipboard", "Power Group", "Spotify"],
        inactive: [],
        dockL: ["Weather"],
        dockR: ["Power", "Media", "Tray"]
    })

    // Dock
    property bool dockEnabled: false
    property bool dockAutoHide: false
    property real dockIconScale: 1.0
    property string dockAlignment: "Center"
    property string dockIndicatorStyle: "Pill"
    property int dockSpacing: 10

    readonly property var groupKeys: ["left", "center", "right", "inactive", "dockL", "dockR"]

    function loadLayout() {
        var savedText = layoutFile.text()
        if (savedText) {
            try {
                var saved = JSON.parse(savedText)
                if (["Top", "Bottom", "Left", "Right"].indexOf(saved.position) !== -1)
                    barPosition = saved.position
                if (saved.groups && typeof saved.groups === "object") {
                    var restored = {}
                    for (var i = 0; i < groupKeys.length; i++)
                        restored[groupKeys[i]] = Array.isArray(saved.groups[groupKeys[i]]) ? saved.groups[groupKeys[i]] : []
                    moduleGroups = restored
                }
            } catch (e) {
                console.warn("Ignoring unreadable bar layout settings:", e)
            }
        }
        layoutLoaded = true
    }

    function saveLayout() {
        layoutFile.setText(JSON.stringify({ position: barPosition, groups: moduleGroups }, null, 2))
    }

    function moveModule(moduleName, destination) {
        if (!moduleName || !moduleGroups[destination])
            return
        var updated = {}
        for (var i = 0; i < groupKeys.length; i++)
            updated[groupKeys[i]] = moduleGroups[groupKeys[i]].filter(name => name !== moduleName)
        updated[destination] = updated[destination].concat([moduleName])
        moduleGroups = updated
        saveLayout()
    }

    function setBarPosition(position) {
        if (["Top", "Bottom", "Left", "Right"].indexOf(position) < 0)
            return
        barPosition = position
        saveLayout()
    }

    // Dock and Material You options share one file.
    function saveExtraSettings() {
        extraSettingsFile.setText(JSON.stringify({
            dockEnabled: dockEnabled, dockAutoHide: dockAutoHide,
            dockIconScale: dockIconScale, dockAlignment: dockAlignment,
            dockIndicatorStyle: dockIndicatorStyle, dockSpacing: dockSpacing,
            materialMode: Theme.materialMode, materialScheme: Theme.materialScheme,
            materialPalette: Theme.materialPalette, wallpaperPath: Theme.wallpaperPath
        }, null, 2))
    }

    function loadExtraSettings() {
        var raw = extraSettingsFile.text()
        if (!raw) return
        try {
            var cfg = JSON.parse(raw)
            if (cfg.dockEnabled !== undefined) dockEnabled = cfg.dockEnabled
            if (cfg.dockAutoHide !== undefined) dockAutoHide = cfg.dockAutoHide
            if (cfg.dockIconScale !== undefined) dockIconScale = cfg.dockIconScale
            if (cfg.dockAlignment) dockAlignment = cfg.dockAlignment
            if (cfg.dockIndicatorStyle) dockIndicatorStyle = cfg.dockIndicatorStyle
            if (cfg.dockSpacing !== undefined) dockSpacing = cfg.dockSpacing
            if (cfg.materialMode) Theme.materialMode = cfg.materialMode
            if (cfg.materialScheme) Theme.materialScheme = cfg.materialScheme
            if (cfg.materialPalette) Theme.materialPalette = cfg.materialPalette
            if (cfg.wallpaperPath) Theme.wallpaperPath = cfg.wallpaperPath
        } catch (e) { console.warn("Could not load extra settings:", e) }
    }

    // Launch applications from the bar using the same commands as the
    // user's Hyprland keybindings.
    function launchBarApp(command) {
        appLauncherProc.command = ["sh", "-lc", command]
        appLauncherProc.running = true
    }

    FileView {
        id: layoutFile
        path: Quickshell.statePath("bar-layout.json")
        blockLoading: true
        printErrors: false
        onSaveFailed: error => console.warn("Could not save bar layout:", error)
    }

    FileView {
        id: extraSettingsFile
        path: Quickshell.statePath("bar-extra-settings.json")
        blockLoading: true
        printErrors: false
    }

    Process {
        id: appLauncherProc
        command: ["sh", "-lc", "true"]
    }

    Component.onCompleted: {
        Theme.init() // runs Theme.loadColors() first, so default colours are captured
        loadLayout()
        loadExtraSettings()
        // The palette file already matches the wallpaper loaded at startup (written by
        // random_wallpaper.sh), so apply it directly instead of regenerating from a
        // possibly stale saved wallpaperPath.
        if (Theme.materialPalette === "Matugen")
            Theme.loadMatugenPalette()
    }
}
