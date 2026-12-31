pragma Singleton

import Quickshell
import QtQuick

// Screenshot pipelines for the control center: "region" picks an area,
// "output" captures the focused monitor immediately.
Singleton {
    id: root

    property string _mode: "region"

    function capture(mode: string): void {
        root._mode = mode;
        captureDelay.restart();
    }

    // Callers dismiss the island before capture so it isn't in the shot.
    // Wait out the ~350ms island close animation first.
    Timer {
        id: captureDelay
        interval: 450
        onTriggered: {
            if (root._mode === "output") {
                Quickshell.execDetached(["sh", "-c", "hyprshot -m active -m output --raw | satty -f -"]);
            } else {
                Quickshell.execDetached(["sh", "-c",
                    "g=$(slurp -d -b 14161799 -c 83a598ff -w 2) || exit 0; " +
                    "sleep 0.2; grim -g \"$g\" -t ppm - | satty -f -"
                ]);
            }
        }
    }
}
