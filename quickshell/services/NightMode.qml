pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Screen warmth through hyprsunset, started on demand and stopped with pkill
// (which resets the screen to normal).
Singleton {
    id: root

    property bool nightMode: false
    property int nightTemperature: 5500   // Kelvin; lower = warmer

    function refresh(): void {
        if (!nightModeRead.running)
            nightModeRead.running = true;
    }

    function toggle(): void {
        if (root.nightMode)
            Quickshell.execDetached(["pkill", "-x", "hyprsunset"]);
        else
            Quickshell.execDetached(["hyprsunset", "-t", String(root.nightTemperature)]);
        nightModeRefresh.restart();
    }

    Timer {
        id: nightModeRefresh
        interval: 400
        onTriggered: root.refresh()
    }

    // pgrep exits with 0 when a hyprsunset process exists.
    Process {
        id: nightModeRead
        command: ["pgrep", "-x", "hyprsunset"]
        onExited: (exitCode, exitStatus) => root.nightMode = (exitCode === 0)
    }
}
