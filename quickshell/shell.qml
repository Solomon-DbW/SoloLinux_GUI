import Quickshell
import Quickshell.Io
import qs.services
import qs.windows
import QtQuick


ShellRoot {
    id: root

    Overview {} // Workspace overview (Overview.qml, unchanged)

    Bar {}
    SettingsWindow {}
    Dock {}
    ColorEditor {}

    IpcHandler {
        target: "shell"
        function reloadTheme(): void { Theme.loadMatugenPalette() }
        function setWallpaper(path: string): void {
            Theme.wallpaperPath = path
            Config.saveExtraSettings()
            Theme.loadMatugenPalette()
        }
    }

    // Singletons are created lazily; instantiate them up front, in dependency order.
    Component.onCompleted: {
        Theme.init()
        Config.init()
        SystemStats.init()
    }
}
