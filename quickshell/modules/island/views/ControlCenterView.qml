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

    // ---- Screenshot (hyprshot + satty) -----------------------------------
    // "region" = pick an area; "output" = the focused monitor, immediately.
    property string _shotMode: "region"

    // Close the island first so it isn't in the shot, then capture.
    function screenshot(mode: string): void {
        view._shotMode = mode;
        view.shotMenuOpen = false;
        view.closeRequested();
        screenshotDelay.restart();
    }

    Timer {
        id: screenshotDelay
        interval: 450   // island close animation is ~350ms
        onTriggered: {
            if (view._shotMode === "output") {
                Quickshell.execDetached(["sh", "-c", "hyprshot -m active -m output --raw | satty -f -"]);
            } else {
                Quickshell.execDetached(["sh", "-c",
                    "g=$(slurp -d -b 14161799 -c fabd2fff -s 83a59833 -w 2) || exit 0; " +
                    "sleep 0.2; grim -g \"$g\" -t ppm - | satty -f -"
                ]);
            }
        }
    }

    // Small dropdown under the PrintScreen tile (full screen / region).
    property bool shotMenuOpen: false
    property real shotMenuProgress: 0
    property rect _shotTileRect: Qt.rect(0, 0, 0, 0)
    readonly property real shotMenuHeight: 2 * 44 + 8   // two rows + padding

    onShotMenuOpenChanged: {
        if (shotMenuOpen) {
            const pos = screenshotTile.mapToItem(view, 0, 0);
            view._shotTileRect = Qt.rect(pos.x, pos.y, screenshotTile.width, screenshotTile.height);
        }
        shotMenuAnim.to = shotMenuOpen ? 1 : 0;
        shotMenuAnim.restart();
    }

    NumberAnimation {
        id: shotMenuAnim
        target: view
        property: "shotMenuProgress"
        duration: 220
        easing.type: Easing.OutCubic
    }

    // ---- Game mode (defined in hypr/modules/binds.lua) -------------------
    property bool gameMode: false

    function refreshGameMode(): void {
        if (!gameModeRead.running)
            gameModeRead.running = true;
    }

    function toggleGameMode(): void {
        Quickshell.execDetached(["hyprctl", "eval", "ToggleGameMode()"]);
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
        } else {
            // Always reopen on the main page.
            drawerAnim.stop();
            drawerProgress = 0;
            Bluetooth.drawerOpen = false;
            shotMenuAnim.stop();
            shotMenuOpen = false;
            shotMenuProgress = 0;
        }
    }

    // ---- Bluetooth drawer ------------------------------------------------
    // Open/closed state lives in Bluetooth.drawerOpen. `drawerProgress` runs
    // 0 -> 1 and morphs a rectangle from the Bluetooth tile to the whole view.
    property real drawerProgress: 0
    property rect _tileRect: Qt.rect(0, 0, 0, 0)
    property color _tileColor: Colors.alpha(Colors.colBg0, 0.6)

    function mix(a: color, b: color, t: real): color {
        return Qt.rgba(a.r + (b.r - a.r) * t,
                       a.g + (b.g - a.g) * t,
                       a.b + (b.b - a.b) * t,
                       a.a + (b.a - a.a) * t);
    }

    Connections {
        target: Bluetooth

        function onDrawerOpenChanged() {
            if (Bluetooth.drawerOpen) {
                // Remember where the tile is so the drawer grows out of it.
                const pos = bluetoothTile.mapToItem(view, 0, 0);
                view._tileRect = Qt.rect(pos.x, pos.y, bluetoothTile.width, bluetoothTile.height);
                view._tileColor = Bluetooth.powered
                    ? Colors.colBrightBlue
                    : Colors.alpha(Colors.colBg0, 0.6);
            } else {
                Bluetooth.stopDiscovery();
            }
            drawerAnim.to = Bluetooth.drawerOpen ? 1 : 0;
            drawerAnim.restart();
        }
    }

    NumberAnimation {
        id: drawerAnim
        target: view
        property: "drawerProgress"
        duration: 320
        easing.type: Easing.InOutCubic
    }

    // ---- Layout --------------------------------------------------------
    ColumnLayout {
        id: content

        opacity: 1 - Math.min(1, view.drawerProgress * 2)
        visible: opacity > 0
        enabled: view.drawerProgress === 0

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
                id: bluetoothTile
                Layout.fillWidth: true
                Layout.preferredWidth: 5   // a bit wider than PrintScreen: it carries the device name
                icon: "bluetooth"
                label: "Bluetooth"
                expandable: true
                checked: Bluetooth.powered
                subtitle: Bluetooth.powered && Bluetooth.hasConnectedDevice ? Bluetooth.activeDeviceName : ""
                statusIcon: Bluetooth.powered ? Bluetooth.batteryIcon(Bluetooth.activeBatteryPercent) : ""
                statusText: Bluetooth.powered && Bluetooth.activeBatteryPercent >= 0 ? Bluetooth.activeBatteryPercent + "%" : ""
                onToggled: Bluetooth.togglePower()
                onExpandRequested: Bluetooth.toggleDrawer()
            }

            ControlTile {
                id: screenshotTile
                Layout.fillWidth: true
                Layout.preferredWidth: 4
                icon: "screenshot_region"
                label: "PrintScreen"
                expandable: true
                expanded: view.shotMenuOpen
                // Action-style tile: it never stays "checked".
                // Click = region (default); chevron = small menu with both modes.
                onToggled: view.screenshot("region")
                onExpandRequested: view.shotMenuOpen = !view.shotMenuOpen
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

    // Closes the screenshot menu when clicking anywhere else.
    MouseArea {
        anchors.fill: parent
        visible: view.shotMenuProgress > 0
        enabled: view.shotMenuOpen
        acceptedButtons: Qt.AllButtons
        onClicked: view.shotMenuOpen = false
    }

    // Screenshot dropdown: opens right under the tile, over the rows below.
    Rectangle {
        id: shotMenu

        readonly property real p: view.shotMenuProgress

        visible: p > 0
        clip: true
        x: view._shotTileRect.x
        y: view._shotTileRect.y + view._shotTileRect.height + 6
        width: view._shotTileRect.width
        height: view.shotMenuHeight * p
        radius: 18
        opacity: p
        color: Colors.alpha(Colors.colBg0, 0.98)
        border.width: 1
        border.color: Colors.alpha(Colors.colBg0, 0.6)

        // Fixed-height inner column so the rows don't squash while it grows.
        ColumnLayout {
            x: 4
            y: 4
            width: parent.width - 8
            height: view.shotMenuHeight - 8
            spacing: 0

            Repeater {
                model: [
                    { icon: "fullscreen", label: "Tela inteira", mode: "output" },
                    { icon: "screenshot_region", label: "Região", mode: "region" }
                ]

                delegate: Item {
                    id: option

                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredHeight: 44

                    Rectangle {
                        anchors.fill: parent
                        radius: 14
                        color: optionArea.containsMouse ? Colors.alpha(Colors.colBg1, 0.4) : "transparent"

                        Behavior on color { ColorAnimation { duration: 120 } }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 12
                        anchors.rightMargin: 12
                        spacing: 10

                        Text {
                            text: option.modelData.icon
                            color: Colors.colFg1
                            font.family: Fonts.symbols
                            font.pixelSize: 20
                        }

                        Text {
                            Layout.fillWidth: true
                            text: option.modelData.label
                            color: Colors.colFg1
                            elide: Text.ElideRight
                            font.family: Fonts.sans
                            font.pixelSize: 13
                            font.weight: 600
                        }
                    }

                    MouseArea {
                        id: optionArea
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: view.screenshot(option.modelData.mode)
                    }
                }
            }
        }
    }

    // Bluetooth drawer: grows from the tile to fill the whole control center.
    Rectangle {
        id: drawer

        readonly property real p: view.drawerProgress

        visible: p > 0
        clip: true
        x: view._tileRect.x * (1 - p)
        y: view._tileRect.y * (1 - p)
        width: view._tileRect.width + (view.width - view._tileRect.width) * p
        height: view._tileRect.height + (view.height - view._tileRect.height) * p
        radius: 18 + 10 * p
        color: view.mix(view._tileColor, Colors.alpha(Colors.colBg_h, 0.92), p)
        border.width: 1
        border.color: Colors.alpha(Colors.colBg0, 0.6 * p)

        // Swallow clicks so nothing underneath reacts.
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.AllButtons
        }

        BluetoothPanel {
            anchors.fill: parent
            anchors.margins: 16
            // Appears once the shape is mostly there, so it never reflows visibly.
            opacity: Math.max(0, (drawer.p - 0.6) / 0.4)
            visible: opacity > 0
            enabled: Bluetooth.drawerOpen
            onBackRequested: Bluetooth.drawerOpen = false
        }
    }
}
