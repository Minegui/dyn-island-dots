import qs.services
import qs.components
import qs.theme
import QtQuick
import QtQuick.Layouts

Item {
    id: view

    property bool active: false
    // Island height needed to show everything (content + top/bottom margins).
    property int contentHeight: content.implicitHeight + 40

    signal closeRequested()
    enabled: active
    clip: true

    // ---- Screenshot menu ------------------------------------------------
    // Close the island first so it isn't in the shot, then capture.
    function screenshot(mode: string): void {
        view.shotMenuOpen = false;
        view.closeRequested();
        Screenshot.capture(mode);
    }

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

    onActiveChanged: {
        if (active) {
            Brightness.refresh();
            GameMode.refresh();
            NightMode.refresh();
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
                checked: NightMode.nightMode
                onToggled: NightMode.toggle()
            }

            ControlTile {
                Layout.fillWidth: true
                Layout.preferredWidth: 1
                compact: true
                icon: "sports_esports"
                label: "Modo Gamer"
                checked: GameMode.gameMode
                onToggled: GameMode.toggle()
            }
        }

        // Sliders
        ControlSlider {
            Layout.fillWidth: true
            readonly property var icons: ["volume_mute", "volume_down", "volume_up"]
            readonly property real volume: Audio.sink && Audio.sink.audio ? Math.min(1, Audio.sink.audio.volume) : 0

            icon: icons[Math.min(Math.floor(volume * 3), icons.length - 1)]
            label: "Áudio"
            value: volume
            onMoved: v => {
                if (Audio.sink && Audio.sink.audio)
                    Audio.sink.audio.volume = v;
            }
        }

        ControlSlider {
            Layout.fillWidth: true

            readonly property var icons: ["brightness_empty", "brightness_4", "brightness_5", "brightness_6", "brightness_7", ]
            readonly property real brightness: Brightness.brightness

            icon: icons[Math.min(Math.floor(brightness * icons.length),icons.length - 1)]
            label: "Brilho"
            value: Brightness.brightness
            onMoved: v => Brightness.setBrightness(v)
        }

        // Notification history
        NotificationPanel {
            Layout.fillWidth: true
            Layout.preferredHeight: 280
            Layout.topMargin: 2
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
