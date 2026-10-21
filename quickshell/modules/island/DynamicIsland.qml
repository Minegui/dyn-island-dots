import "../../services"
import "../../theme"
import "../launcher"
import QtQuick

// The island itself: owns the shape, the state machine and the transitions.
// What each state looks like lives in the *View files next to this one, and the
// data they show comes from services/.
Rectangle {
    id: island

    // Expose interaction state separately from the island's animated geometry.
    readonly property bool isExpanded: state !== "" && state !== "compact"
    property bool launcherOpen: false
    property real availableWidth: 640
    property real availableHeight: 560
    property bool suppressHover: false

    property int notificationDuration: 5000
    property int volumeDuration: 2000
    property real volumeLevel: 0
    property bool volumeMuted: false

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

    Connections {
        target: Audio

        // Do not keep displaying the previous device's volume after a sink change.
        function onSinkChanged() {
            if (volumeTimer)
                volumeTimer.stop();
        }

        function onAdjusted(volume, muted) {
            island.showVolume(volume, muted);
        }
    }

    Connections {
        target: Notifications

        function onShown() {
            notificationTimer.restart();
        }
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

    CompactView {
        id: collapsedContent

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 36
        opacity: 0
        visible: opacity > 0
        enabled: island.state === "compact"
    }

    ExpandedView {
        id: expandedContent
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 16

        opacity: 0
        visible: opacity > 0.0
        enabled: island.state === "expanded"
    }

    NotificationView {
        id: notificationContent
        anchors.fill: parent
        anchors.margins: 16
        opacity: 0
        visible: opacity > 0
        enabled: island.state === "notification"
    }

    VolumeView {
        id: volumeContent
        anchors.fill: parent
        anchors.margins: 16
        level: island.volumeLevel
        muted: island.volumeMuted
        opacity: 0
        visible: opacity > 0
        enabled: island.state === "volume"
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
}
