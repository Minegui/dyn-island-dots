import qs.services
import qs.components
import qs.theme
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

// Content of the Bluetooth drawer: header (back / title / scan) and the list
// of known and discovered devices. The expanding container lives in
// ControlCenterView.
ColumnLayout {
    id: panel

    signal backRequested()

    spacing: 10

    // Connected first, then paired, then the rest by name. The comparator reads
    // device properties, so QML re-sorts when any of them change.
    // Discovered devices that only expose their MAC address are hidden unless
    // they are paired/connected (BLE beacons would otherwise flood the list).
    readonly property var sortedDevices: {
        const macLike = /^([0-9a-f]{2}[:-]){5}[0-9a-f]{2}$/i;
        const src = Bluetooth.devices;
        const out = [];
        for (let i = 0; i < src.length; i++) {
            const d = src[i];
            if (!d)
                continue;
            const known = d.connected || Bluetooth.isPaired(d);
            if (!known && (!d.name || macLike.test(d.name)))
                continue;
            out.push(d);
        }
        out.sort((a, b) => {
            if (a.connected !== b.connected)
                return a.connected ? -1 : 1;
            const pa = Bluetooth.isPaired(a), pb = Bluetooth.isPaired(b);
            if (pa !== pb)
                return pa ? -1 : 1;
            return Bluetooth.deviceLabel(a).localeCompare(Bluetooth.deviceLabel(b));
        });
        return out;
    }

    function symbolFor(icon: string): string {
        const i = icon || "";
        if (i.indexOf("headset") >= 0 || i.indexOf("headphone") >= 0)
            return "headphones";
        if (i.indexOf("speaker") >= 0)
            return "speaker";
        if (i.indexOf("keyboard") >= 0)
            return "keyboard";
        if (i.indexOf("mouse") >= 0)
            return "mouse";
        if (i.indexOf("gaming") >= 0)
            return "sports_esports";
        if (i.indexOf("phone") >= 0)
            return "smartphone";
        return "bluetooth";
    }

    function statusLabel(status: string): string {
        switch (status) {
        case "connected": return "Conectado";
        case "connecting": return "Conectando…";
        case "pairing": return "Pareando…";
        case "paired": return "Pareado";
        default: return "Disponível";
        }
    }

    // Header
    RowLayout {
        Layout.fillWidth: true
        spacing: 4

        IconButton {
            text: "arrow_back"
            fallbackText: "←"
            accessibleLabel: "Voltar"
            onClicked: panel.backRequested()
        }

        Text {
            Layout.fillWidth: true
            text: "Bluetooth"
            color: Colors.colFg0
            font.family: Fonts.sans
            font.pixelSize: 16
            font.weight: 600
        }

        // Highlighted (yellow) while scanning.
        IconButton {
            text: "bluetooth_searching"
            fallbackText: "⟳"
            accessibleLabel: Bluetooth.discovering ? "Parar busca" : "Buscar dispositivos"
            enabled: Bluetooth.powered
            enabledColor: Colors.colBrightBlue
            opacity: enabled ? 1 : 0.4
            checked: Bluetooth.discovering
            onClicked: Bluetooth.toggleDiscovery()
        }
    }

    // Device list (the empty-state text must not be a child of the ListView,
    // or it would live inside its scrolling content item)
    Item {
        Layout.fillWidth: true
        Layout.fillHeight: true

    ListView {
        id: list

        anchors.fill: parent
        clip: true
        spacing: 8
        boundsBehavior: Flickable.StopAtBounds
        model: Bluetooth.powered ? panel.sortedDevices : []

        delegate: Item {
            id: row

            required property var modelData
            readonly property var dev: modelData
            readonly property string status: Bluetooth.deviceStatus(dev)
            readonly property bool connected: status === "connected"
            readonly property int battery: Bluetooth.deviceBatteryPercent(dev)

            width: ListView.view.width
            height: 56

            Rectangle {
                anchors.fill: parent
                radius: 16
                color: row.connected
                    ? Colors.alpha(Colors.colBrightBlue, rowArea.containsMouse ? 0.35 : 0.25)
                    : Colors.alpha(Colors.colBg0, rowArea.containsMouse ? 0.8 : 0.6)
                scale: rowArea.pressed ? 0.98 : 1.0

                Behavior on color { ColorAnimation { duration: 150 } }
                Behavior on scale { NumberAnimation { duration: 100 } }
            }

            MouseArea {
                id: rowArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: Bluetooth.activateDevice(row.dev)
            }

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                spacing: 12

                Text {
                    text: panel.symbolFor(row.dev ? row.dev.icon : "")
                    color: row.connected ? Colors.colBrightBlue : Colors.colFg2
                    font.family: Fonts.symbols
                    font.pixelSize: 24
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 0

                    Text {
                        Layout.fillWidth: true
                        text: Bluetooth.deviceLabel(row.dev)
                        color: Colors.colFg0
                        elide: Text.ElideRight
                        font.family: Fonts.sans
                        font.pixelSize: 14
                        font.weight: 600
                    }

                    Text {
                        Layout.fillWidth: true
                        text: panel.statusLabel(row.status)
                        color: Colors.colFg4
                        elide: Text.ElideRight
                        font.family: Fonts.sans
                        font.pixelSize: 12
                    }
                }

                // Battery (only when the device reports it)
                RowLayout {
                    visible: row.battery >= 0
                    spacing: 2

                    Text {
                        text: Bluetooth.batteryIcon(row.battery)
                        color: row.battery <= Bluetooth.lowBatteryThreshold ? Colors.colBrightRed : Colors.colFg3
                        font.family: Fonts.symbols
                        font.pixelSize: 18
                    }

                    Text {
                        text: row.battery + "%"
                        color: Colors.colFg3
                        font.family: Fonts.sans
                        font.pixelSize: 12
                    }
                }
            }
        }

    }

        // Empty / off states
        Text {
            anchors.centerIn: parent
            width: parent.width - 32
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
            visible: list.count === 0
            color: Colors.colFg4
            font.family: Fonts.sans
            font.pixelSize: 13
            text: !Bluetooth.powered
                ? "Bluetooth desligado"
                : (Bluetooth.discovering
                    ? "Procurando dispositivos…"
                    : "Nenhum dispositivo. Toque na lupa para buscar.")
        }
    }
}
