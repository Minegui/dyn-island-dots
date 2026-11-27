import qs.modules.frame
import qs.modules.island
import Quickshell
import Quickshell.Io

// Entry point only: wires services and top-level windows together.
//   services/  state and logic, no visuals
//   modules/   what is drawn, one directory per feature
//   components/ small reusable controls
//   theme/     colors and fonts
ShellRoot {
    id: root

    property bool isBarHidden: false

    // External control surface: `qs ipc call launcher <toggle|open|close|isOpen>`.
    IpcHandler {
        target: "launcher"
        function toggle(): void { islandWindow.dynamicIsland.toggleLauncher(); }
        function open(): void { islandWindow.dynamicIsland.openLauncher(); }
        function close(): void { islandWindow.dynamicIsland.closeLauncher(); }
        function isOpen(): bool { return islandWindow.dynamicIsland.launcherOpen; }
    }

    // `qs ipc call wallpaper <toggle|open|close|isOpen>`.
    IpcHandler {
        target: "wallpaper"
        function toggle(): void { islandWindow.dynamicIsland.toggleWallpaper(); }
        function open(): void { islandWindow.dynamicIsland.openWallpaper(); }
        function close(): void { islandWindow.dynamicIsland.closeWallpaper(); }
        function isOpen(): bool { return islandWindow.dynamicIsland.wallpaperOpen; }
    }

    IpcHandler {
        target: "powermenu"
        function toggle(): void { islandWindow.dynamicIsland.togglePowerMenu(); }
        function open(): void { islandWindow.dynamicIsland.openPowerMenu(); }
        function close(): void { islandWindow.dynamicIsland.closePowerMenu(); }
        function isOpen(): bool { return islandWindow.dynamicIsland.powerMenuOpen; }
    }

    FrameWindow {
        id: frameWindow
        barHidden: root.isBarHidden
    }

    IslandWindow {
        id: islandWindow
        screen: frameWindow.screen
        barHidden: root.isBarHidden
    }
}
