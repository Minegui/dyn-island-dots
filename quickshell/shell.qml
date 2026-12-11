//@ pragma NativeTextRendering

import qs.services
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
        function toggle(): void { islandWindow.dynamicIsland.toggleModal("launcher"); }
        function open(): void { islandWindow.dynamicIsland.openModal("launcher"); }
        function close(): void { islandWindow.dynamicIsland.closeModal("launcher"); }
        function isOpen(): bool { return islandWindow.dynamicIsland.launcherOpen; }
    }

    // `qs ipc call wallpaper <toggle|open|close|isOpen>`.
    IpcHandler {
        target: "wallpaper"
        function toggle(): void { islandWindow.dynamicIsland.toggleModal("wallpaper"); }
        function open(): void { islandWindow.dynamicIsland.openModal("wallpaper"); }
        function close(): void { islandWindow.dynamicIsland.closeModal("wallpaper"); }
        function isOpen(): bool { return islandWindow.dynamicIsland.wallpaperOpen; }
    }

    // `qs ipc call powermenu <toggle|open|close|isOpen>`.
    IpcHandler {
        target: "powermenu"
        function toggle(): void { islandWindow.dynamicIsland.toggleModal("powermenu"); }
        function open(): void { islandWindow.dynamicIsland.openModal("powermenu"); }
        function close(): void { islandWindow.dynamicIsland.closeModal("powermenu"); }
        function isOpen(): bool { return islandWindow.dynamicIsland.powerMenuOpen; }
    }

    IpcHandler {
        target: "media"
        function toggle(): void { islandWindow.dynamicIsland.toggleModal("media"); }
        function open(): void { islandWindow.dynamicIsland.openModal("media"); }
        function close(): void { islandWindow.dynamicIsland.closeModal("media"); }
        function isOpen(): bool { return islandWindow.dynamicIsland.mediaOpen; }
    }

    FrameWindow {
        id: frameWindow
    }

    AudioVisualizer { screen: frameWindow.screen }

    IslandWindow {
        id: islandWindow
        screen: frameWindow.screen
        barHidden: root.isBarHidden
    }
}
