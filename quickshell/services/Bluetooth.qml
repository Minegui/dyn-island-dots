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
            readonly property real rawBattery: modelData ? modelData.battery : -1
            onIsConnectedChanged: root._checkBatteries()
            onRawBatteryChanged: root._checkBatteries()
        }
    }
}
