import "../theme"
import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import QtQuick.Layouts

Rectangle {
    id: island

    // Expose interaction state separately from the island's animated geometry.
    readonly property bool isExpanded: state !== "" && state !== "compact"
    property bool launcherOpen: false
    property real availableWidth: 640
    property real availableHeight: 560
    property bool suppressHover: false

    function openLauncher(): void {
        dismissContext();
        launcherOpen = true;
        launcherContent.focusSearch();
    }

    function closeLauncher(): void {
        if (!launcherOpen)
            return;
        // Do not show an expired context or re-expand under the stationary mouse.
        dismissContext();
        suppressHover = islandHover.hovered;
        launcherOpen = false;
    }

    function toggleLauncher(): void {
        if (launcherOpen)
            closeLauncher();
        else
            openLauncher();
    }

    property int notificationDuration: 5000
    property int volumeDuration: 2000
    property string notificationTitle: ""
    property string notificationBody: ""
    property real volumeLevel: 0
    property bool volumeMuted: false

    readonly property PwNode audioSink: Pipewire.defaultAudioSink

    // Do not keep displaying the previous device's volume after a sink change.
    onAudioSinkChanged: {
        if (volumeTimer)
            volumeTimer.stop();
    }

    PwObjectTracker {
        objects: [island.audioSink]
    }

    Connections {
        id: audioChanges
        target: island.audioSink && island.audioSink.ready ? island.audioSink.audio : null

        function onVolumeChanged() {
            island.showVolume(audioChanges.target.volume, audioChanges.target.muted);
        }

        function onMutedChanged() {
            island.showVolume(audioChanges.target.volume, audioChanges.target.muted);
        }
    }

    function showNotification(title: string, body: string): void {
        notificationTitle = title;
        notificationBody = body;
        notificationTimer.restart();
    }

    // Volume is normalized: 1 means 100%; amplified outputs may exceed it.
    function showVolume(value: real, muted: bool): void {
        if (!isFinite(value))
            return;

        volumeLevel = Math.max(0, value);
        volumeMuted = muted;
        volumeTimer.restart();
    }

    function dismissContext(): void {
        notificationTimer.stop();
        volumeTimer.stop();
    }

    color: Colors.colBg_h
    height: 36
    width: collapsedContent.contentWidth + 36
    radius: 18
    antialiasing: true

    // Let the centered island move through fractional pixels while it grows.
    // This avoids the one-pixel jumps caused by rounding the center position.
    anchors.alignWhenCentered: false

    border.color: Colors.colBg1
    border.width: 1

    // The first matching `when` wins: launcher > volume > notification > hover > compact.
    // Add future contexts above the hover and compact fallback states.
    states: [
        State {
            name: "launcher"
            when: island.launcherOpen
            PropertyChanges {
                island {
                    width: Math.min(640, island.availableWidth)
                    height: Math.min(560, island.availableHeight)
                    radius: 28
                }
            }
            PropertyChanges {
                launcherContent.opacity: 1
            }
        },
        State {
            name: "volume"
            when: volumeTimer.running
            PropertyChanges {
                island {
                    width: 230
                    height: 36
                    radius: 18
                }
            }
            PropertyChanges {
                volumeContent.opacity: 1
            }
        },
        State {
            name: "notification"
            when: notificationTimer.running
            PropertyChanges {
                island {
                    width: 420
                    height: 96
                    radius: 22
                }
            }
            PropertyChanges {
                notificationContent.opacity: 1
            }
        },
        State {
            name: "expanded"
            when: islandHover.hovered && !island.suppressHover
            PropertyChanges {
                island {
                    width: 540
                    height: 64
                    radius: 22
                }
            }
            PropertyChanges {
                expandedContent.opacity: 1
            }
        },
        State {
            name: "compact"
            when: true
            PropertyChanges {
                collapsedContent.opacity: 1
            }
        }
    ]

    transitions: Transition {
        id: islandTransition
        from: "*"
        to: "*"
        ParallelAnimation {
            NumberAnimation {
                target: island
                properties: "width,height,radius"
                duration: 350
                easing.type: Easing.OutCubic
            }

            // Hide the old content before the capsule changes shape, then
            // reveal the new content after the geometry has settled. Rendering
            // both layouts while the item is only partially expanded causes
            // clipped text and icons to flash at the edges.
            SequentialAnimation {
                NumberAnimation {
                    targets: [collapsedContent, expandedContent, notificationContent, launcherContent]
                    property: "opacity"
                    to: 0
                    duration: 80
                    easing.type: Easing.InQuad
                }
                NumberAnimation {
                    targets: [collapsedContent, expandedContent, notificationContent, launcherContent]
                    property: "opacity"
                    duration: 90
                    easing.type: Easing.OutQuad
                }
            }
        }
    }

    HoverHandler {
        id: islandHover
        onHoveredChanged: {
            if (!hovered)
                island.suppressHover = false;
        }
    }

    Item {
        id: collapsedContent

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 36
        opacity: 0
        visible: opacity > 0
        enabled: island.state === "compact"

        property real contentWidth: collapsedClockText.implicitWidth * 2

        Text {
            id: collapsedClockText
            anchors.centerIn: parent
            text: Qt.formatDateTime(clock.date, "hh:mm")

            color: Colors.colFg0
            font {
                family: "SF Pro Display"
                pixelSize: 16
                weight: 600
            }
        }
    }

    Item {
        id: expandedContent
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16

        opacity: 0
        visible: opacity > 0.0
        enabled: island.state === "expanded"

        Item {
            id: centerSection
            anchors.centerIn: parent

            ColumnLayout {
                id: clockView
                anchors.centerIn: parent
                spacing: 0

                Text {
                    id: clockText
                    Layout.alignment: Qt.AlignHCenter
                    text: Qt.formatDateTime(clock.date, "hh:mm")
                    color: Colors.colFg0
                    font {
                        family: "SF Pro Display"
                        pixelSize: 24
                        weight: 700
                    }
                }

                Text {
                    id: dateText
                    Layout.alignment: Qt.AlignHCenter

                    property var weekdays: ["dom", "seg", "ter", "qua", "qui", "sex", "sáb"]
                    property var months: ["jan", "fev", "mar", "abr", "mai", "jun", "jul", "ago", "set", "out", "nov", "dez"]

                    text: weekdays[clock.date.getDay()] + ", " + clock.date.getDate() + " de " + months[clock.date.getMonth()]

                    color: Colors.colFg4
                    font {
                        family: "SF Pro Display"
                        pixelSize: 11
                        weight: 500
                    }
                }
            }
        }
    }

    Item {
        id: notificationContent
        anchors.fill: parent
        anchors.margins: 16
        opacity: 0
        visible: opacity > 0
        enabled: island.state === "notification"

        ColumnLayout {
            anchors.fill: parent
            spacing: 4

            Text {
                Layout.fillWidth: true
                text: island.notificationTitle
                textFormat: Text.PlainText
                elide: Text.ElideRight
                color: Colors.colFg0
                font {
                    family: "SF Pro Display"
                    pixelSize: 14
                    weight: 700
                }
            }

            Text {
                Layout.fillWidth: true
                text: island.notificationBody
                textFormat: Text.PlainText
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
                color: Colors.colFg4
                font {
                    family: "SF Pro Display"
                    pixelSize: 12
                }
            }
        }
    }

    Item {
        id: volumeContent
        anchors.fill: parent
        anchors.margins: 16
        opacity: 0
        visible: opacity > 0
        enabled: island.state === "volume"

        RowLayout {
            anchors.centerIn: parent
            spacing: 10

            Text {
                readonly property var icons: ["volume_mute", "volume_down", "volume_up"]

                text: island.volumeMuted ? "no_sound" : icons[Math.min(Math.floor(island.volumeLevel * 3), icons.length - 1)]
                Layout.alignment: Qt.AlignHCenter
                Layout.minimumWidth: 20
                Layout.maximumWidth: 20
                color: island.volumeMuted ? Colors.colBrightRed : Colors.colFg0
                font {
                    family: "Material Symbols Rounded"
                    pixelSize: 20
                    weight: 600
                }
            }
            
            Rectangle {
                id: volumeTrack
                width: 90
                implicitHeight: 5
                radius: width / 2
                color: Colors.colBg2

                Rectangle {
                    width: volumeTrack.width * (island.volumeMuted ? 0 : Math.min(1, island.volumeLevel))
                    height: volumeTrack.height
                    radius: volumeTrack.radius
                    color: island.volumeMuted ? Colors.colBrightRed : Colors.colBrightBlue
                    Behavior on width {
                        NumberAnimation {
                            duration: 250
                            easing: Easing.OutCubic
                        }
                    }
                }
            }

            Text {
                text: Math.round((island.volumeMuted ? 0 : island.volumeLevel) * 100) + "%"
                Layout.alignment: Qt.AlignHCenter
                Layout.minimumWidth: 25
                Layout.maximumWidth: 25
                color: island.volumeMuted ? Colors.colFg4 : Colors.colFg0
                font {
                    family: "SF Pro Display"
                    pixelSize: 14
                    weight: 700
                }
                Behavior on color { ColorAnimation { duration: 120 } }
            }
        }
    }

    Launcher {
        id: launcherContent
        anchors.fill: parent
        active: island.launcherOpen
        opacity: 0
        visible: active || opacity > 0
        onCloseRequested: island.closeLauncher()
    }

    Timer {
        id: notificationTimer
        interval: Math.max(1, island.notificationDuration)
    }

    Timer {
        id: volumeTimer
        interval: Math.max(1, island.volumeDuration)
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }
}

