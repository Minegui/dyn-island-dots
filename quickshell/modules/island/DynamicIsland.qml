import qs.services
import qs.theme
import qs.modules.launcher
import qs.modules.wallpaper
import qs.modules.controlcenter
import qs.modules.island.views
import qs.components
import QtQuick

// The island itself: owns the shape, the state machine and the transitions.
// What each state looks like lives in the *View files next to this one, and the
// data they show comes from services/.
Rectangle {
    id: island

    Shadow {
    }

    // Expose interaction state separately from the island's animated geometry.
    readonly property bool isExpanded: state !== "" && state !== "compact" && state !== "volume" && state !== "brightness"
    // Name of the open modal ("launcher", "wallpaper", "powermenu", ...) or "" when none is open.
    // Only one modal can be open at a time. To add a new one: add a State, a View below,
    // and an IpcHandler in shell.qml; no new open/close/toggle functions are needed.
    property string modal: ""
    // Modals take keyboard focus and dismiss on outside clicks.
    readonly property bool modalOpen: modal !== ""
    property bool userExpanded: false
    property real availableWidth: 640
    property real availableHeight: 560
    property bool suppressHover: false
    property int margin: (islandHover.containsMouse || isExpanded) ? 24 : 16

    readonly property var contentTargets: [
        collapsedContent,
        expandedContent,
        notificationContent,
        volumeContent,
        brightnessContent,
        launcherContent,
        wallpaperContent,
        powerContent,
        mediaContent,
        controlCenterContent
    ]

    Behavior on margin {
      NumberAnimation {
        duration: 250
        easing.type: Easing.InOutCubic
      }
    }

    property int notificationDuration: 2500
    property int volumeDuration: 2000
    property int brightnessDuration: 2000
    // These drive the OSD / "notification" states instead of Timer.running:
    // Timer.restart() briefly flips running to false, which made the island
    // fall back to "compact" and replay the whole transition on every change.
    property bool volumeVisible: false
    property bool brightnessVisible: false
    property bool notificationVisible: false
    property real volumeLevel: 0
    property bool volumeMuted: false
    property real brightnessLevel: 0

    function openModal(name: string): void {
        dismissContext();
        modal = name;
    }

    // With a name, closes only if that modal is the open one.
    function closeModal(name: string): void {
        if (!modalOpen || (name !== "" && modal !== name))
            return;
        // Do not show an expired context or re-expand under the stationary mouse.
        dismissContext();
        suppressHover = islandHover.containsMouse;
        modal = "";
    }

    function toggleModal(name: string): void {
        if (modal === name)
            closeModal(name);
        else
            openModal(name);
    }

    // Volume is normalized: 1 means 100%; amplified outputs may exceed it.
    function showVolume(value: real, muted: bool): void {
        if (!isFinite(value))
            return;

        volumeLevel = Math.max(0, value);
        volumeMuted = muted;
        volumeVisible = true;
        volumeTimer.restart();
    }

    // Brightness is normalized 0..1.
    function showBrightness(value: real): void {
        if (!isFinite(value))
            return;

        brightnessLevel = Math.max(0, Math.min(1, value));
        brightnessVisible = true;
        brightnessTimer.restart();
    }

    function dismissContext(): void {
        notificationTimer.stop();
        volumeTimer.stop();
        brightnessTimer.stop();
        notificationVisible = false;
        volumeVisible = false;
        brightnessVisible = false;
        closeExpand();
    }

    function openExpand() {
        userExpanded = true;
    }

    function closeExpand() {
        userExpanded = false;
    }

    function toggleExpand() {
        if (userExpanded)
            closeExpand()
        else
            openExpand()
    }

    Connections {
        target: Audio

        // Do not keep displaying the previous device's volume after a sink change.
        function onSinkChanged() {
            if (volumeTimer) {
                volumeTimer.stop();
                island.volumeVisible = false;
            }
        }

        function onAdjusted(volume, muted) {
            island.showVolume(volume, muted);
        }
    }

    Connections {
        target: Brightness

        function onAdjusted(value) {
            island.showBrightness(value);
        }
    }

    Connections {
        target: Notifications

        function onShown() {
            island.notificationVisible = true;
            notificationTimer.restart();
        }

        // An action was run from the popup: nothing left to show.
        function onDismissed() {
            notificationTimer.stop();
            island.notificationVisible = false;
        }
    }

    // Keep the popup up while the user is reading the expanded notification; when it is
    // collapsed again the usual countdown starts over.
    Connections {
        target: notificationContent

        function onExpandedChanged() {
            if (notificationContent.expanded)
                notificationTimer.stop();
            else if (island.notificationVisible)
                notificationTimer.restart();
        }
    }

    color: Colors.alpha(Colors.colBg_h, 0.8)
    height: 36
    width: collapsedContent.contentWidth + 54
    radius: 18
    antialiasing: true

    // Let the centered island move through fractional pixels while it grows.
    // This avoids the one-pixel jumps caused by rounding the center position.
    anchors.alignWhenCentered: false

    border.color: Colors.alpha(Colors.colBg0, 0.6)
    border.width: 1

    // The first matching `when` wins: modals > expanded > volume > brightness > notification > compact.
    // Add future contexts above the compact fallback state.
    states: [
        State {
            name: "launcher"
            when: modal === "launcher"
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
            name: "powerMenu"
            when: modal === "powerMenu"
            PropertyChanges {
                island {
                    width: powerContent.contentWidth + 28
                    height: powerContent.contentHeight + 28
                    radius: 28
                }
            }
            PropertyChanges {
                powerContent.opacity: 1
            }
        },

        State {
            name: "wallpaper"
            when: modal === "wallpaper" 
            PropertyChanges {
                island {
                    width: Math.min(720, island.availableWidth)
                    height: Math.min(260, island.availableHeight)
                    radius: 28
                }
            }
            PropertyChanges {
                wallpaperContent.opacity: 1
            }
        },

        State {
            name: "media"
            when: modal === "media"
            PropertyChanges {
                island {
                    width: Math.min(540, island.availableWidth)
                    height: Math.min(380, island.availableHeight)
                    radius: 28
                }
            }
            PropertyChanges {
                mediaContent.opacity: 1
            }
        },

        State {
            name: "controlCenter"
            when: modal === "controlCenter"
            PropertyChanges {
                island {
                    width: 400
                    height: Math.min(controlCenterContent.contentHeight, island.availableHeight)
                    radius: 28
                }
            }
            PropertyChanges {
                controlCenterContent.opacity: 1
            }
        },

        State {
            name: "expanded"
            when: island.userExpanded
            PropertyChanges {
                island {
                    width: 720
                    height: 96
                    radius: 48
                }
            }
            PropertyChanges {
                expandedContent.opacity: 1
            }
        },

        State {
            name: "brightness"
            when: brightnessVisible
            PropertyChanges {
                island {
                    width: 230
                    height: 36
                    radius: 18
                }
            }
            PropertyChanges {
                brightnessContent.opacity: 1
            }
        },

        State {
            name: "volume"
            when: volumeVisible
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
            when: notificationVisible && !Notifications.doNotDisturb
            PropertyChanges {
                island {
                    width: 420
                    height: Math.min(Math.max(72, (notificationContent.contentHeight + 32)), island.availableHeight)
                    radius: 28
                }
            }
            PropertyChanges {
                notificationContent.opacity: 1
            }
        },

        State {
            name: "compact"
            when: true
            PropertyChanges {
                island {
                    height: 36
                    width: collapsedContent.contentWidth + 72
                    radius: 18
                }
            }
            PropertyChanges {
                collapsedContent.opacity: 1
            }
        }
    ]

    transitions: Transition {
        from: "*"
        to: "*"
        ParallelAnimation {
            NumberAnimation {
                target: island
                properties: "width,height,radius"
                duration: 350
                easing.type: Easing.OutBack
                easing.overshoot: state === "compact" ? 0.6 : 1.3
            }

            // Hide the old content before the capsule changes shape, then
            // reveal the new content after the geometry has settled. Rendering
            // both layouts while the item is only partially expanded causes
            // clipped text and icons to flash at the edges.
            SequentialAnimation {
                NumberAnimation {
                    targets: contentTargets
                    property: "opacity"
                    to: 0
                    duration: 80
                    easing.type: Easing.InQuad
                }
                NumberAnimation {
                    targets: contentTargets
                    property: "opacity"
                    duration: 90
                    easing.type: Easing.OutQuad
                }
            }
        }
    }


    MouseArea {
        id: islandHover
        hoverEnabled: true
        anchors.fill: parent
        cursorShape: island.state === "compact" ? Qt.PointingHandCursor : Qt.ArrowCursor
        acceptedButtons: Qt.AllButtons
        onContainsMouseChanged: {
            if (!containsMouse)
                island.suppressHover = false;
        }
        onClicked: (mouse) => {
            if (island.state === "compact") {
                if (mouse.button === Qt.LeftButton) {
                    island.toggleExpand()
                } else if (mouse.button === Qt.MiddleButton) {
                } else if (mouse.button === Qt.RightButton) {
                    island.toggleModal("controlCenter")
                }
            } else if (island.state === "expanded") {
                if (mouse.button === Qt.LeftButton) {
                    island.toggleExpand()
                } else if (mouse.button === Qt.MiddleButton) {

                } else if (mouse.button === Qt.RightButton) {

                }
            }
        }
    }

    CompactView {
        id: collapsedContent

        anchors.fill: parent
        height: 36
        opacity: 0
        visible: opacity > 0
        enabled: island.state === "compact"
    }

    ExpandedView {
        id: expandedContent
        anchors.fill: parent
        anchors.leftMargin: 16
        anchors.rightMargin: 12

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

    BrightnessView {
        id: brightnessContent
        anchors.fill: parent
        anchors.margins: 16
        level: island.brightnessLevel
        opacity: 0
        visible: opacity > 0
        enabled: island.state === "brightness"
    }

    Launcher {
        id: launcherContent
        anchors.fill: parent
        active: modal === "launcher"
        opacity: 0
        visible: active || opacity > 0
        onCloseRequested: island.closeModal("launcher")
    }

    WallpaperView {
        id: wallpaperContent
        anchors.fill: parent
        active: modal === "wallpaper"
        opacity: 0
        visible: active || opacity > 0
        onCloseRequested: island.closeModal("wallpaper")
    }

    PowerView {
        id: powerContent
        anchors.fill: parent
        active: modal === "powerMenu"
        opacity: 0
        visible: active || opacity > 0
        enabled: island.state === "powerMenu"
        onCloseRequested: island.closeModal("powerMenu")
    }

    MediaView {
        id: mediaContent
        anchors.fill: parent
        active: modal === "media"
        opacity: 0
        visible: active || opacity > 0
        onCloseRequested: island.closeModal("media")
    }

    ControlCenterView {
        id: controlCenterContent 
        anchors.fill: parent
        active: modal === "controlCenter"
        opacity: 0
        visible: active || opacity > 0
        onCloseRequested: island.closeModal("controlCenter")
    }

    Timer {
        id: notificationTimer
        interval: Math.max(1, island.notificationDuration)
        onTriggered: island.notificationVisible = false
    }

    Timer {
        id: volumeTimer
        interval: Math.max(1, island.volumeDuration)
        onTriggered: island.volumeVisible = false
    }

    Timer {
        id: brightnessTimer
        interval: Math.max(1, island.brightnessDuration)
        onTriggered: island.brightnessVisible = false
    }
}
