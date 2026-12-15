pragma Singleton
import qs.services
import Quickshell
import Quickshell.Bluetooth
import QtQuick

Singleton {
    id: root

    property int lowBatteryThreshold: 20
    property bool drawerOpen: false

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool powered: adapter ? adapter.enabled : false
    readonly property bool discovering: adapter ? adapter.discovering : false

    // Lista de dispositivos exposta pelo adaptador (pareados/descobertos no BlueZ).
    readonly property var devices: (adapter && adapter.devices) ? adapter.devices.values : []

    // Dispositivo principal conectado (prioriza o primeiro conectado com bateria ou o primeiro conectado).
    readonly property var primaryDevice: {
        let fallback = null;
        for (let i = 0; i < root.devices.length; i++) {
            const dev = root.devices[i];
            if (!dev || !dev.connected)
                continue;
            if (dev.batteryAvailable)
                return dev;
            if (!fallback)
                fallback = dev;
        }
        return fallback;
    }

    readonly property bool hasConnectedDevice: primaryDevice !== null
    readonly property string activeDeviceName: primaryDevice ? root.deviceLabel(primaryDevice) : ""
    readonly property int activeBatteryPercent: root.deviceBatteryPercent(primaryDevice)

    // Rastreia IDs/endereços que já dispararam aviso de bateria baixa nesta sessão/conexão.
    property var _warnedLow: ({})
    property var _warnedCritical: ({})

    function deviceKey(dev): string {
        if (!dev)
            return "";
        return (dev.address || dev.name || dev.deviceName || "").toUpperCase();
    }

    function deviceLabel(dev): string {
        if (!dev)
            return "";
        return dev.name || dev.deviceName || dev.address || "Dispositivo Bluetooth";
    }

    function deviceBatteryPercent(dev): int {
        if (!dev || !dev.connected || !dev.batteryAvailable)
            return -1;
        return Math.round(dev.battery * 100);
    }

    function setPowered(enabled: bool): void {
        if (!root.adapter)
            return;
        root.adapter.enabled = enabled;
        if (!enabled)
            root.drawerOpen = false;
    }

    function togglePower(): void {
        root.setPowered(!root.powered);
    }

    function toggleDrawer(): void {
        root.drawerOpen = !root.drawerOpen;
    }

    function startDiscovery(): void {
        if (!root.adapter || !root.powered)
            return;
        root.adapter.discovering = true;
    }

    function stopDiscovery(): void {
        if (!root.adapter)
            return;
        root.adapter.discovering = false;
    }

    function toggleDiscovery(): void {
        if (!root.adapter || !root.powered)
            return;
        root.adapter.discovering = !root.adapter.discovering;
    }

    function connectDevice(dev): void {
        if (!dev)
            return;
        dev.connect();
    }

    function disconnectDevice(dev): void {
        if (!dev)
            return;
        dev.disconnect();
    }

    function toggleConnect(dev): void {
        if (!dev)
            return;
        if (dev.connected)
            dev.disconnect();
        else
            dev.connect();
    }

    // `paired` exists in newer Quickshell; older versions call it `bonded`.
    function isPaired(dev): bool {
        if (!dev)
            return false;
        return dev.paired !== undefined ? !!dev.paired : !!dev.bonded;
    }

    // "connected" | "connecting" | "pairing" | "paired" | "available"
    function deviceStatus(dev): string {
        if (!dev)
            return "available";
        if (dev.pairing)
            return "pairing";
        if (dev.connected)
            return "connected";
        if (dev.state === BluetoothDeviceState.Connecting)
            return "connecting";
        return root.isPaired(dev) ? "paired" : "available";
    }

    // Material Symbols battery glyph for a 0..100 percentage.
    function batteryIcon(pct: int): string {
        if (pct < 0)
            return "";
        if (pct >= 95)
            return "battery_full";
        return "battery_" + Math.min(6, Math.floor(pct / 100 * 7)) + "_bar";
    }

    // Click action for a device row: disconnect / connect / pair (+ connect).
    function activateDevice(dev): void {
        if (!dev)
            return;
        if (dev.connected) {
            dev.disconnect();
        } else if (root.isPaired(dev)) {
            dev.connect();
        } else {
            root._connectAfterPair[root.deviceKey(dev)] = true;
            dev.pair();
        }
    }

    // Devices we asked to pair; they are connected as soon as pairing succeeds.
    property var _connectAfterPair: ({})

    function _checkBatteries(): void {
        const nextLow = {};
        const nextCritical = {};

        for (let i = 0; i < root.devices.length; i++) {
            const dev = root.devices[i];
            const key = root.deviceKey(dev);
            if (!key || !dev.connected || !dev.batteryAvailable)
                continue;

            const pct = root.deviceBatteryPercent(dev);
            if (pct < 0)
                continue;

            const wasLow = !!root._warnedLow[key];
            const wasCritical = !!root._warnedCritical[key];

            // Reseta o aviso se a carga subir acima de uma margem segura.
            if (pct > root.lowBatteryThreshold + 5) {
                continue;
            }

            if (pct <= 10) {
                nextLow[key] = true;
                nextCritical[key] = true;
                if (!wasCritical) {
                    Notifications.show(
                        root.deviceLabel(dev) + " — bateria crítica",
                        "Restam " + pct + "% de bateria."
                    );
                }
            } else if (pct <= root.lowBatteryThreshold) {
                nextLow[key] = true;
                if (wasCritical)
                    nextCritical[key] = wasCritical;
                if (!wasLow) {
                    Notifications.show(
                        root.deviceLabel(dev) + " — bateria baixa",
                        "Restam " + pct + "% de bateria."
                    );
                }
            } else {
                if (wasLow)
                    nextLow[key] = true;
                if (wasCritical)
                    nextCritical[key] = true;
            }
        }

        root._warnedLow = nextLow;
        root._warnedCritical = nextCritical;
    }

    onDevicesChanged: root._checkBatteries()

    Instantiator {
        model: root.devices
        delegate: QtObject {
            required property var modelData
            readonly property bool isConnected: modelData ? modelData.connected : false
            readonly property bool isPaired: root.isPaired(modelData)
            readonly property real rawBattery: modelData ? modelData.battery : -1
            onIsPairedChanged: {
                const key = root.deviceKey(modelData);
                if (isPaired && root._connectAfterPair[key]) {
                    delete root._connectAfterPair[key];
                    modelData.connect();
                }
            }
            onIsConnectedChanged: root._checkBatteries()
            onRawBatteryChanged: root._checkBatteries()
        }
    }
}
