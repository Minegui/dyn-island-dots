pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

// Default audio output. Emits `adjusted` whenever the volume or mute state
// changes; it knows nothing about how (or whether) that is displayed.
Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink

    // Volume is normalized: 1 means 100%; amplified outputs may exceed it.
    signal adjusted(real volume, bool muted)

    PwObjectTracker {
        objects: [root.sink]
    }

    Connections {
        id: sinkAudio
        target: root.sink && root.sink.ready ? root.sink.audio : null

        function onVolumeChanged() {
            root.adjusted(sinkAudio.target.volume, sinkAudio.target.muted);
        }

        function onMutedChanged() {
            root.adjusted(sinkAudio.target.volume, sinkAudio.target.muted);
        }
    }
}
