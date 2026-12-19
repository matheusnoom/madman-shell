pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Services.UPower
import Quickshell.Io

// FileView content is __text in Quickshell 0.3.2.
Singleton {
    id: root

    readonly property var device: UPower.displayDevice
    readonly property bool present: !!device && device.ready && device.isLaptopBattery

    readonly property int percent: present ? Math.round(device.percentage * 100) : 0
    readonly property bool charging: present && device.state === UPowerDeviceState.Charging
    readonly property bool full: present && device.state === UPowerDeviceState.FullyCharged
    readonly property bool low: present && !charging && percent <= 15

    readonly property string icon: {
        if (charging)
            return "batt-charge";
        if (percent >= 60)
            return "batt-full";
        if (percent >= 30)
            return "batt-mid";
        return "batt-low";
    }

    readonly property string stateLine: {
        if (!present)
            return "";
        switch (device.state) {
        case UPowerDeviceState.Charging:
            return "carregando";
        case UPowerDeviceState.Discharging:
            return "descarregando";
        case UPowerDeviceState.FullyCharged:
            return "completa";
        case UPowerDeviceState.Empty:
            return "vazia";
        default:
            return "em espera";
        }
    }

    readonly property string timeLine: {
        if (!present)
            return "";
        const secs = charging ? device.timeToFull : device.timeToEmpty;
        if (secs <= 0)
            return full ? "" : "restam —";
        const h = Math.floor(secs / 3600);
        const m = Math.round((secs % 3600) / 60);
        return "restam " + (h > 0 ? h + " h " : "") + m + " min";
    }

    // Battery name differs per machine (BAT0, BAT1, BATT). Probe the common
    // names and use the first one that exists.
    readonly property string base: bat0View.loaded ? "/sys/class/power_supply/BAT0"
        : bat1View.loaded ? "/sys/class/power_supply/BAT1"
        : battView.loaded ? "/sys/class/power_supply/BATT"
        : "/sys/class/power_supply/BAT0"
    readonly property string limitPath: base + "/charge_control_end_threshold"

    function num(view) {
        const value = parseInt(view.__text);
        return isNaN(value) ? -1 : value;
    }

    readonly property int cycles: num(cyclesView)
    readonly property int energyFull: num(fullView)
    readonly property int energyDesign: num(designView)
    // UPower reports no health here; derive it from energy_full / energy_full_design.
    readonly property int health: energyFull > 0 && energyDesign > 0 ? Math.round(energyFull / energyDesign * 100) : -1

    readonly property bool hasChargeLimit: limitView.loaded && num(limitView) >= 0
    readonly property int chargeLimit: Math.max(0, num(limitView))
    readonly property bool limitEnabled: hasChargeLimit && chargeLimit < 100

    function setChargeLimit(enabled) {
        if (!hasChargeLimit)
            return;
        const value = enabled ? 80 : 100;
        // value is a literal 80/100 and limitPath comes only from the fixed
        // candidate list above, so this shell string takes no user input.
        writer.command = ["pkexec", "sh", "-c", "echo " + value + " > " + limitPath];
        writer.running = true;
    }

    FileView { id: bat0View; path: "/sys/class/power_supply/BAT0/type" }
    FileView { id: bat1View; path: "/sys/class/power_supply/BAT1/type" }
    FileView { id: battView; path: "/sys/class/power_supply/BATT/type" }

    FileView {
        id: limitView
        path: root.limitPath
        watchChanges: true
    }

    FileView {
        id: cyclesView
        path: root.base + "/cycle_count"
    }

    FileView {
        id: fullView
        path: root.base + "/energy_full"
    }

    FileView {
        id: designView
        path: root.base + "/energy_full_design"
    }

    Process {
        id: writer
        onExited: (exitCode, exitStatus) => {
            limitView.reload();
            if (exitCode !== 0) {
                Notifications.pushLocal("Sistema", "Charge limit", "Could not write to " + root.limitPath + " (code " + exitCode + "). pkexec needs a polkit agent to ask for the password.");
            }
        }
    }
}
