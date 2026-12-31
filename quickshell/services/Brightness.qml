pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Monitor brightness via ddcutil (VCP feature 0x10).
// Same bus as the XF86MonBrightness binds in hypr/modules/binds.lua.
Singleton {
    id: root

    property int ddcBus: 2
    property real brightness: 1.0
    property int brightnessMax: 100
    property int _pendingBrightness: -1

    // Emitted whenever the effective brightness changes (slider, keybind, or
    // an external DDC change); the island uses it for the brightness OSD.
    signal adjusted(real value)

    function refresh(): void {
        if (!brightnessRead.running && !brightnessWrite.running)
            brightnessRead.running = true;
    }

    // ddcutil is slow (~1s per call), so dragging only updates the UI
    // immediately and the real write is debounced.
    function setBrightness(value: real): void {
        const level = Math.max(0, Math.min(1, value));
        root.brightness = level;
        root._pendingBrightness = Math.round(level * root.brightnessMax);
        brightnessDebounce.restart();
        root.adjusted(level);
    }

    // Step by a percentage of the monitor's max value (used by brightness keys).
    function adjust(delta: int): void {
        const current = Math.round(root.brightness * root.brightnessMax);
        const target = Math.max(0, Math.min(root.brightnessMax, current + delta));
        root.setBrightness(target / root.brightnessMax);
    }

    function _flush(): void {
        if (root._pendingBrightness < 0 || brightnessWrite.running || brightnessRead.running)
            return;
        brightnessWrite.command = [
            "ddcutil", "--bus", String(root.ddcBus),
            "setvcp", "10", String(root._pendingBrightness), "--noverify"
        ];
        root._pendingBrightness = -1;
        brightnessWrite.running = true;
    }

    Timer {
        id: brightnessDebounce
        interval: 250
        onTriggered: root._flush()
    }

    // `ddcutil getvcp 10 -t` prints: "VCP 10 C <current> <max>"
    Process {
        id: brightnessRead
        command: ["ddcutil", "--bus", String(root.ddcBus), "getvcp", "10", "-t"]
        onRunningChanged: if (!running) root._flush()
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/);
                if (parts.length >= 5 && parts[0] === "VCP") {
                    const cur = parseInt(parts[3]);
                    const max = parseInt(parts[4]);
                    if (!isNaN(cur) && !isNaN(max) && max > 0) {
                        root.brightnessMax = max;
                        // Don't fight the user while they are dragging.
                        if (!brightnessDebounce.running && root._pendingBrightness < 0 && root.brightness !== cur / max) {
                            root.brightness = cur / max;
                            root.adjusted(root.brightness);
                        }
                    }
                }
            }
        }
    }

    Process {
        id: brightnessWrite
        // If the slider moved again during the write, send the latest value.
        onRunningChanged: if (!running) root._flush()
    }
}
