pragma Singleton

import qs.services
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    readonly property int resolution: 96
    property var rawValues: Array(resolution).fill(0)

    property int subscribers: 0
    property string lastFrame: ""
    readonly property bool active: Media.isPlaying || subscribers > 0

    onActiveChanged: {
        if (!active) {
            root.lastFrame = "";
            root.rawValues = Array(root.resolution).fill(0);
        }
    }
    
    function bars(count) {
        if (count <= 0) return [];
        if (count === resolution) return rawValues;

        let result = [];
        let step = resolution / count;

        for (let i = 0; i < count; i++) {
            let start = Math.floor(i * step);
            let end = Math.max(start + 1, Math.floor((i + 1) * step));
            let sum = 0;

            for (let j = start; j < end && j < resolution; j++) {
                sum += rawValues[j] || 0;
            }
            // Pega a média das bandas agrupadas (ou use Math.max se preferir picos mais fortes)
            result.push(Math.max(sum / (end - start)));
        }
        return result;
    }

    Process {
        id: cavaProcess
        running: root.active

        command: [
            "sh", "-c",
            `printf "[general]\\nbars=${root.resolution}\\nframerate=60\\nsleep_timer=1\\n[output]\\nmethod=raw\\nraw_target=/dev/stdout\\ndata_format=ascii\\nascii_max_range=100\\n" | cava -p /dev/stdin`
        ]

        stdout: SplitParser {
            onRead: data => {
                if (root.subscribers <= 0 || data === root.lastFrame) return;
                root.lastFrame = data;

                const parts = data.trim().split(";");
                if (parts.length >= root.resolution) {
                    let parsed = [];
                    for (let i = 0; i < root.resolution; i++) {
                        parsed.push(parseInt(parts[i], 10) || 0);
                    }
                    root.rawValues = parsed;
                }
            }
        }
    }
}
