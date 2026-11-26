pragma Singleton

import Quickshell
import Quickshell.Hyprland

Singleton {
    id: root

    readonly property int activeId: Hyprland.focusedWorkspace?.id ?? 1

    // True when the workspace exists and has at least one window.
    function isOccupied(id: int): bool {
        return Hyprland.workspaces.values.some(w => w.id === id && w.toplevels.values.length > 0);
    }

    function switchTo(id: int): void {
        Hyprland.dispatch("workspace " + id);
    }
}
