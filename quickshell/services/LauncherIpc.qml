import Quickshell.Io

// External control surface: `qs ipc call launcher <toggle|open|close|isOpen>`.
// `controller` is whatever owns the launcher state (the DynamicIsland).
IpcHandler {
    id: handler

    required property var controller

    target: "launcher"

    function toggle(): void { handler.controller.toggleLauncher(); }
    function open(): void { handler.controller.openLauncher(); }
    function close(): void { handler.controller.closeLauncher(); }
    function isOpen(): bool { return handler.controller.launcherOpen; }
}
