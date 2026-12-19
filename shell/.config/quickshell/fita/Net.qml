pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking

Singleton {
    id: root

    readonly property bool wifiEnabled: Networking.wifiEnabled

    readonly property var wifiDevice: {
        const devices = Networking.devices.values;
        for (const d of devices) {
            if (d.type === DeviceType.Wifi)
                return d;
        }
        return null;
    }

    readonly property var wiredDevice: {
        const devices = Networking.devices.values;
        for (const d of devices) {
            if (d.type === DeviceType.Wired)
                return d;
        }
        return null;
    }

    readonly property var activeNetwork: {
        if (!wifiDevice)
            return null;
        const nets = wifiDevice.networks.values;
        for (const n of nets) {
            if (n.connected)
                return n;
        }
        return null;
    }

    readonly property var networks: {
        if (!wifiDevice)
            return [];
        const list = [...wifiDevice.networks.values];
        list.sort((a, b) => (b.connected - a.connected) || (b.signalStrength - a.signalStrength));
        return list;
    }

    readonly property bool connected: !!activeNetwork || (wiredDevice ? wiredDevice.connected : false)

    // Frequency and IP come from nmcli/ip.
    property var info: ({
        band: "",
        ip: ""
    })

    readonly property string band: info.band
    readonly property string ip: info.ip

    readonly property string infoScript: `
        dev="$1"
        [ -z "$dev" ] && exit 0
        freq=$(nmcli -t -f ACTIVE,FREQ device wifi list ifname "$dev" 2>/dev/null | awk -F: '$1=="yes"{print $2; exit}')
        band=""
        if [ -n "$freq" ]; then
            mhz=\${freq%% *}
            if [ "$mhz" -ge 5925 ]; then band="6 GHz"
            elif [ "$mhz" -ge 4900 ]; then band="5 GHz"
            elif [ "$mhz" -ge 2400 ]; then band="2.4 GHz"
            fi
        fi
        ip4=$(ip -4 -o addr show dev "$dev" scope global 2>/dev/null | awk '{print $4; exit}')
        printf "%s|%s\\n" "$band" "$ip4"
    `

    function parseInfo(text) {
        const parts = (text || "").trim().split("|");
        info = {
            band: parts[0] || "",
            ip: parts[1] || ""
        };
    }

    function refreshInfo() {
        if (!activeNetwork || !wifiDevice) {
            info = {
                band: "",
                ip: ""
            };
            return;
        }
        infoProc.running = false;
        infoProc.running = true;
    }

    onActiveNetworkChanged: refreshInfo()

    Timer {
        interval: 5000
        repeat: true
        running: root.activeNetwork !== null
        onTriggered: root.refreshInfo()
    }

    Process {
        id: infoProc
        command: ["sh", "-c", root.infoScript, "sh", root.wifiDevice ? root.wifiDevice.name : ""]
        stdout: StdioCollector {
            onStreamFinished: root.parseInfo(this.text)
        }
        stderr: StdioCollector {}
    }

    function setWifiEnabled(on) {
        Networking.wifiEnabled = on;
    }

    function syncScanner() {
        if (wifiDevice)
            wifiDevice.scannerEnabled = ShellState.openPanel === "net";
    }

    onWifiDeviceChanged: {
        syncScanner();
        refreshInfo();
    }

    Connections {
        target: ShellState
        function onOpenPanelChanged() {
            root.syncScanner();
            if (ShellState.openPanel === "net")
                root.refreshInfo();
        }
    }

    function dbm(network) {
        return Math.round(-100 + network.signalStrength * 70);
    }

    function secured(network) {
        return network.security !== WifiSecurityType.Open;
    }

    function wiredLabel() {
        if (!wiredDevice)
            return "sem interface";
        return wiredDevice.name + " · " + (wiredDevice.connected ? (wiredDevice.address || "conectado") : "não conectado");
    }
}
