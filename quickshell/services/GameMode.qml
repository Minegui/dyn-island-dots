pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Game mode is defined in hypr/modules/binds.lua as ToggleGameMode() and is
// on when Hyprland animations are disabled.
Singleton {
    id: root

    property bool gameMode: false

    function refresh(): void {
        if (!gameModeRead.running)
            gameModeRead.running = true;
    }

    function toggle(): void {
        Quickshell.execDetached(["hyprctl", "eval", "ToggleGameMode()"]);
        // Turning it off does a `hyprctl reload`; give it a moment, then re-read.
        gameModeRefresh.restart();
    }

    Timer {
        id: gameModeRefresh
        interval: 600
        onTriggered: root.refresh()
    }

    Process {
        id: gameModeRead
        command: ["hyprctl", "getoption", "animations:enabled", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.gameMode = JSON.parse(text).bool === false;
                } catch (e) {
                    console.warn("GameMode: could not read animations:enabled:", e);
                }
            }
        }
    }
}
