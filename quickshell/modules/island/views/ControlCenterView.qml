import qs.services
import qs.components
import qs.theme
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: view

    property bool active: false
    // Island height needed to show everything (content + top/bottom margins).
    property int contentHeight: content.implicitHeight + 40

    signal closeRequested()
    enabled: active
    clip: true

    // ---- Brightness (ddcutil, VCP feature 0x10) ------------------------
    // Same bus as the XF86MonBrightness binds in hypr/modules/binds.lua.
    property int ddcBus: 2
    property real brightness: 1.0
    property int brightnessMax: 100
    property int _pendingBrightness: -1

    function refreshBrightness(): void {
        if (!brightnessRead.running)
            brightnessRead.running = true;
    }

    // ddcutil is slow (~1s per call), so dragging only updates the UI
    // immediately and the real write is debounced.
    function setBrightness(value: real): void {
        view.brightness = value;
        view._pendingBrightness = Math.round(value * view.brightnessMax);
        brightnessDebounce.restart();
    }

    function _flushBrightness(): void {
        if (view._pendingBrightness < 0 || brightnessWrite.running)
            return;
        brightnessWrite.command = [
            "ddcutil", "--bus", String(view.ddcBus),
            "setvcp", "10", String(view._pendingBrightness), "--noverify"
        ];
        view._pendingBrightness = -1;
        brightnessWrite.running = true;
    }

    Timer {
        id: brightnessDebounce
        interval: 250
        onTriggered: view._flushBrightness()
    }

    // `ddcutil getvcp 10 -t` prints: "VCP 10 C <current> <max>"
    Process {
        id: brightnessRead
        command: ["ddcutil", "--bus", String(view.ddcBus), "getvcp", "10", "-t"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/);
                if (parts.length >= 5 && parts[0] === "VCP") {
                    const cur = parseInt(parts[3]);
                    const max = parseInt(parts[4]);
                    if (!isNaN(cur) && !isNaN(max) && max > 0) {
                        view.brightnessMax = max;
                        // Don't fight the user while they are dragging.
                        if (!brightnessDebounce.running && view._pendingBrightness < 0)
                            view.brightness = cur / max;
                    }
                }
            }
        }
    }

    Process {
        id: brightnessWrite
        // If the slider moved again during the write, send the latest value.
        onRunningChanged: if (!running) view._flushBrightness()
    }

    // ---- Night mode (hyprsunset) ----------------------------------------
    property bool nightMode: false
    property int nightTemperature: 5500   // Kelvin; lower = warmer

    function refreshNightMode(): void {
        if (!nightModeRead.running)
            nightModeRead.running = true;
    }

    // hyprsunset is started on demand and stopped with pkill (which resets
    // the screen to normal). If you already launch it from autostart, tell me
    // and this should switch to `hyprctl hyprsunset ...` instead.
    function toggleNightMode(): void {
        if (view.nightMode)
            Quickshell.execDetached(["pkill", "-x", "hyprsunset"]);
        else
            Quickshell.execDetached(["hyprsunset", "-t", String(view.nightTemperature)]);
        nightModeRefresh.restart();
    }

    Timer {
        id: nightModeRefresh
        interval: 400
        onTriggered: view.refreshNightMode()
    }

    // pgrep exits with 0 when a hyprsunset process exists.
    Process {
        id: nightModeRead
        command: ["pgrep", "-x", "hyprsunset"]
        onExited: (exitCode, exitStatus) => view.nightMode = (exitCode === 0)
    }

    // ---- Screenshot (hyprshot) -------------------------------------------
    property string _shotMode: "region"

    // Close the island first so it isn't in the shot, then capture.
    function screenshot(mode: string): void {
        view._shotMode = mode;
        view.closeRequested();
        screenshotDelay.restart();
    }

    Timer {
        id: screenshotDelay
        interval: 450   // island close animation is ~350ms
        onTriggered: Quickshell.execDetached([
            "sh", "-c",
            "hyprshot -m " + view._shotMode + " --raw | satty -f -"
        ])
    }


    // ---- Game mode (defined in hypr/modules/binds.lua) -------------------
    property bool gameMode: false

    function refreshGameMode(): void {
        if (!gameModeRead.running)
            gameModeRead.running = true;
    }

    function toggleGameMode(): void {
        Quickshell.execDetached(["hyprctl", "eval", "toggle_game_mode()"]);
        // Turning it off does a `hyprctl reload`; give it a moment, then re-read.
        gameModeRefresh.restart();
    }

    Timer {
        id: gameModeRefresh
        interval: 600
        onTriggered: view.refreshGameMode()
    }

    // Game mode is on when animations are disabled (same check as binds.lua).
    Process {
        id: gameModeRead
        command: ["hyprctl", "getoption", "animations:enabled", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    view.gameMode = JSON.parse(text).bool === false;
                } catch (e) {
                    console.warn("ControlCenter: could not read animations:enabled:", e);
                }
            }
        }
    }

    onActiveChanged: {
        if (active) {
            refreshBrightness();
            refreshGameMode();
            refreshNightMode();
        }
    }

    // ---- Layout --------------------------------------------------------
    ColumnLayout {
        id: content

        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.margins: 20
        spacing: 10

        // Header
        Text {
            text: "Control Center"
            color: Colors.colFg0
            font.family: Fonts.sans
            font.pixelSize: 16
            font.weight: 600
            Layout.bottomMargin: 2
        }

        // Row 1: wide tiles with a chevron
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ControlTile {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                icon: "bluetooth"
                label: "Bluetooth"
                expandable: true
                checked: Bluetooth.powered
                onToggled: Bluetooth.togglePower()
                // TODO: show the device list (Bluetooth.devices / Bluetooth.drawerOpen)
                onExpandRequested: Bluetooth.toggleDrawer()
            }

            ControlTile {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                icon: "screenshot_region"
                label: "PrintScreen"
                expandable: true
                // Action-style tile: it never stays "checked".
                // Click = select a region; chevron = whole screen (placeholder
                // until there is a proper options menu).
                onToggled: view.screenshot("region")
                onExpandRequested: view.screenshot("output")
            }
        }

        // Row 2: three compact toggles
        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            ControlTile {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                compact: true
                icon: "do_not_disturb_on"
                label: "Não Perturbe"
                checked: Notifications.doNotDisturb
                onToggled: Notifications.doNotDisturb = !Notifications.doNotDisturb
            }

            ControlTile {
                id: nightTile
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                compact: true
                icon: "nightlight"
                label: "Modo Noturno"
                checked: view.nightMode
                onToggled: view.toggleNightMode()
            }

            ControlTile {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                compact: true
                icon: "sports_esports"
                label: "Modo Gamer"
                checked: view.gameMode
                onToggled: view.toggleGameMode()
            }
        }

        // Sliders
        ControlSlider {
            Layout.fillWidth: true
            readonly property var icons: ["volume_mute", "volume_down", "volume_up"]

            icon: icons[Math.min(Math.floor(Audio.sink.audio.volume * 3), icons.length - 1)]
            label: "Áudio"
            value: Audio.sink && Audio.sink.audio ? Math.min(1, Audio.sink.audio.volume) : 0
            onMoved: v => {
                if (Audio.sink && Audio.sink.audio)
                    Audio.sink.audio.volume = v;
            }
        }

        ControlSlider {
            Layout.fillWidth: true
            icon: "brightness_6"
            label: "Brilho"
            value: view.brightness
            onMoved: v => view.setBrightness(v)
        }

        // Notifications panel (placeholder: history list goes here)
        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 220
            Layout.topMargin: 2
            radius: 22
            color: Colors.alpha(Colors.colBg0_h, 0.6)
            border.color: Colors.alpha(Colors.colBg0, 0.6)
            border.width: 1

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 16
                spacing: 8

                Text {
                    text: "Notificações"
                    color: Colors.colFg1
                    font.family: Fonts.sans
                    font.pixelSize: 16
                    font.weight: 600
                }

                // TODO: Notifications service only keeps the last notification.
                // Add a history model there and render it with a ListView here.
                Item {
                    Layout.fillWidth: true
                    Layout.fillHeight: true

                    Text {
                        anchors.centerIn: parent
                        text: "Nenhuma notificação"
                        color: Colors.colFg4
                        font.family: Fonts.sans
                        font.pixelSize: 13
                    }
                }
            }
        }
    }
}
