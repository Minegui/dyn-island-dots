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

    IpcHandler {
        target: "modal"

        readonly property var island: islandWindow.dynamicIsland

        function toggle(name: string): void { island.toggleModal(name); }
        function open(name: string): void { island.openModal(name); }
        function close(name: string): void { island.closeModal(name); }
        function isOpen(name: string): bool { return island.modal === name; }
    }

    IpcHandler {
        target: "brightness"

        function adjust(delta: int): void { Brightness.adjust(delta); }
        function refresh(): void { Brightness.refresh(); }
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
