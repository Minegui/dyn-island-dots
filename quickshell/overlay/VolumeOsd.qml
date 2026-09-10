import "../theme"
import Quickshell
import Quickshell.Services.Pipewire
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

Scope {
    id: osd

    property int timeout: 1800
    property int bottomMargin: 64
    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool available: sink !== null && sink.ready && sink.audio !== null
    readonly property real volume: available ? sink.audio.volume : 0
    readonly property bool muted: available ? sink.audio.muted : false
    readonly property int percentage: Math.round(Math.max(0, volume) * 100)
    readonly property real fillLevel: muted ? 0 : Math.max(0, Math.min(1, volume))

    property var observedSink: null
    property real previousVolume: 0
    property bool previousMuted: false
    property bool shown: false

    // Wait for the bound node and establish a baseline without flashing at startup.
    // Defer reads so volume, mute and readiness changes in one update settle together.
    function refresh() {
        if (!available) {
            observedSink = null;
            shown = false;
            hideTimer.stop();
            return;
        }

        if (observedSink !== sink) {
            observedSink = sink;
            previousVolume = volume;
            previousMuted = muted;
            shown = false;
            hideTimer.stop();
            return;
        }

        if (volume !== previousVolume || muted !== previousMuted) {
            previousVolume = volume;
            previousMuted = muted;
            shown = true;
            hideTimer.restart();
        }
    }

    onSinkChanged: {
        observedSink = null;
        shown = false;
        Qt.callLater(refresh);
    }
    onAvailableChanged: Qt.callLater(refresh)
    onVolumeChanged: Qt.callLater(refresh)
    onMutedChanged: Qt.callLater(refresh)
    Component.onCompleted: Qt.callLater(refresh)

    PwObjectTracker {
        objects: [osd.sink]
    }

    Timer {
        id: hideTimer
        interval: osd.timeout
        onTriggered: osd.shown = false
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData
            anchors.bottom: true
            margins.bottom: osd.bottomMargin
            implicitWidth: 320
            implicitHeight: 88
            color: "transparent"
            visible: osd.available && (osd.shown || card.opacity > 0)
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "volume-osd"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            mask: Region {}

            Rectangle {
                id: card
                anchors.centerIn: parent
                width: parent.width - 16
                height: 72
                radius: 22
                color: Colors.colBg0_h
                border.color: Colors.colBg2
                border.width: 1
                opacity: osd.shown ? 1 : 0
                scale: osd.shown ? 1 : 0.96

                Behavior on opacity { NumberAnimation { duration: 160 } }
                Behavior on scale {
                    NumberAnimation { duration: 200; easing.type: Easing.OutCubic }
                }

                RowLayout {
                    anchors.fill: parent
                    anchors.margins: 18
                    spacing: 14

                    // Draw the icon locally; no icon theme or Nerd Font is required.
                    Canvas {
                        id: speaker
                        Layout.preferredWidth: 28
                        Layout.preferredHeight: 28
                        property bool isMuted: osd.muted
                        property int level: osd.percentage
                        property color ink: isMuted ? Colors.colBrightRed : Colors.colFg0
                        onIsMutedChanged: requestPaint()
                        onLevelChanged: requestPaint()
                        onInkChanged: requestPaint()

                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.reset();
                            ctx.strokeStyle = ink;
                            ctx.fillStyle = ink;
                            ctx.lineWidth = 2;
                            ctx.lineCap = "round";
                            ctx.lineJoin = "round";
                            ctx.beginPath();
                            ctx.moveTo(3, 10);
                            ctx.lineTo(8, 10);
                            ctx.lineTo(14, 5);
                            ctx.lineTo(14, 23);
                            ctx.lineTo(8, 18);
                            ctx.lineTo(3, 18);
                            ctx.closePath();
                            ctx.fill();
                            ctx.beginPath();
                            if (isMuted) {
                                ctx.moveTo(19, 10);
                                ctx.lineTo(25, 18);
                                ctx.moveTo(25, 10);
                                ctx.lineTo(19, 18);
                            } else if (level > 0) {
                                ctx.arc(14, 14, 7, -0.8, 0.8);
                                if (level > 50) {
                                    ctx.moveTo(14 + 12 * Math.cos(-0.8), 14 + 12 * Math.sin(-0.8));
                                    ctx.arc(14, 14, 12, -0.8, 0.8);
                                }
                            }
                            ctx.stroke();
                        }
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            Text {
                                Layout.fillWidth: true
                                text: osd.muted ? "Mudo" : "Volume"
                                color: Colors.colFg0
                                font.family: "SF Pro Display"
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }
                            Text {
                                text: osd.percentage + "%"
                                color: osd.muted ? Colors.colBrightRed : Colors.colFg4
                                font.family: "SF Pro Display"
                                font.pixelSize: 13
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 5
                            radius: height / 2
                            color: Colors.colBg2
                            Rectangle {
                                width: parent.width * osd.fillLevel
                                height: parent.height
                                radius: height / 2
                                color: Colors.colBrightAqua
                                Behavior on width {
                                    NumberAnimation { duration: 100; easing.type: Easing.OutCubic }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
