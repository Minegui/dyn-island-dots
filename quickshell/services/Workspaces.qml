pragma Singleton

import Quickshell
import Quickshell.Hyprland
import QtQuick

Singleton {
    id: root

    readonly property int activeId: Hyprland.focusedWorkspace?.id ?? 1

    // Contador interno para forçar o QML a reavaliar lastIpcObject após refreshToplevels()
    property int _ipcTick: 0

    // True apenas se o workspace estiver vazio OU se todas as janelas nele estiverem flutuando (e não em fullscreen)
    readonly property bool hasNoTiledWindows: {
        void root._ipcTick; // Registra dependência reativa
        const toplevels = Hyprland.focusedMonitor?.activeWorkspace?.toplevels.values ?? [];
        return toplevels.every(t => t.lastIpcObject?.floating === true && !t.wayland?.fullscreen);
    }

    // Escuta eventos do socket do Hyprland e atualiza os dados das janelas
    Connections {
        target: Hyprland

        function onRawEvent(event) {
            // Reage a troca de modo flutuante, abertura/fechamento de janelas, troca de workspace e fullscreen
            if (["changefloatingmode", "openwindow", "closewindow", "movewindow", "workspace", "fullscreen"].includes(event.name)) {
                Hyprland.refreshToplevels();
                root._ipcTick++;
            }
        }
    }

    Component.onCompleted: {
        Hyprland.refreshToplevels();
    }

    function isOccupied(id: int): bool {
        return Hyprland.workspaces.values.some(w => w.id === id && w.toplevels.values.length > 0);
    }

    function switchTo(id: int): void {
        Hyprland.dispatch("workspace " + id);
    }
}
