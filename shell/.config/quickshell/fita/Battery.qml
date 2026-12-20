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

    readonly property int rawPercent: present ? Math.max(0, Math.min(100, Math.round(device.percentage * 100))) : 0
    // Firmware often stops charging below 100% of the learned energy_full
    // (e.g. 96% "Full" on T480). With no charge limit in force, "full" is
    // 100% for the user; with a limit, show the honest capped percentage.
    readonly property int percent: full && !limitEnabled ? 100 : rawPercent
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
        const mins = Math.round(secs / 60);
        const h = Math.floor(mins / 60);
        const m = mins % 60;
        return "restam " + (h > 0 ? h + " h " : "") + m + " min";
    }

    // Battery name differs per machine (BAT0, BAT1, BATT). Probe the common
    // names. Dual-battery machines (e.g. T480) expose BAT0+BAT1: percent
    // from UPower already aggregates both, so health and charge limit must
    // aggregate too instead of reading only the first battery.
    readonly property string base: bat0View.loaded ? "/sys/class/power_supply/BAT0"
        : bat1View.loaded ? "/sys/class/power_supply/BAT1"
        : battView.loaded ? "/sys/class/power_supply/BATT"
        : "/sys/class/power_supply/BAT0"

    readonly property var presentBases: {
        const list = [];
        if (bat0View.loaded)
            list.push("/sys/class/power_supply/BAT0");
        if (bat1View.loaded)
            list.push("/sys/class/power_supply/BAT1");
        if (battView.loaded)
            list.push("/sys/class/power_supply/BATT");
        return list.length ? list : ["/sys/class/power_supply/BAT0"];
    }

    function num(view) {
        const value = parseInt(view.__text);
        return isNaN(value) ? -1 : value;
    }

    function energySum(view0, view1, viewB) {
        let total = 0;
        if (bat0View.loaded)
            total += Math.max(0, num(view0));
        if (bat1View.loaded)
            total += Math.max(0, num(view1));
        if (battView.loaded)
            total += Math.max(0, num(viewB));
        return total;
    }

    // Cycle count has no aggregate meaning across packs; keep primary battery.
    readonly property int cycles: num(cyclesView)
    readonly property int energyFull: energySum(full0View, full1View, fullBView)
    readonly property int energyDesign: energySum(design0View, design1View, designBView)
    // UPower reports no health here; derive it from energy_full / energy_full_design.
    // A healthy pack can exceed design capacity (factory margin), so clamp at 100%.
    readonly property int health: energyFull > 0 && energyDesign > 0 ? Math.min(100, Math.round(energyFull / energyDesign * 100)) : -1

    // Some drivers report 0 for "no end threshold"; treat it as disabled (100).
    function limitValue(view) {
        const n = num(view);
        return n === 0 ? 100 : n;
    }

    readonly property int chargeLimitRaw: {
        let limit = -1;
        const read = view => {
            const n = limitValue(view);
            if (n >= 0)
                limit = limit < 0 ? n : Math.min(limit, n);
        };
        if (bat0View.loaded)
            read(limit0View);
        if (bat1View.loaded)
            read(limit1View);
        if (battView.loaded)
            read(limitBView);
        return limit;
    }

    readonly property bool hasChargeLimit: chargeLimitRaw >= 0
    readonly property int chargeLimit: Math.max(0, chargeLimitRaw)
    readonly property bool limitEnabled: hasChargeLimit && chargeLimit < 100

    function setChargeLimit(enabled) {
        if (!hasChargeLimit)
            return;
        const value = enabled ? 80 : 100;
        // value is a literal 80/100 and paths come only from the fixed
        // candidate list above, so this shell string takes no user input.
        // Write every present battery: each pack keeps its own threshold.
        const writes = presentBases.map(p => "echo " + value + " > " + p + "/charge_control_end_threshold");
        writer.command = ["pkexec", "sh", "-c", writes.join("; ")];
        writer.running = true;
    }

    FileView { id: bat0View; path: "/sys/class/power_supply/BAT0/type" }
    FileView { id: bat1View; path: "/sys/class/power_supply/BAT1/type" }
    FileView { id: battView; path: "/sys/class/power_supply/BATT/type" }

    FileView {
        id: limit0View
        path: "/sys/class/power_supply/BAT0/charge_control_end_threshold"
        watchChanges: true
    }

    FileView {
        id: limit1View
        path: "/sys/class/power_supply/BAT1/charge_control_end_threshold"
        watchChanges: true
    }

    FileView {
        id: limitBView
        path: "/sys/class/power_supply/BATT/charge_control_end_threshold"
        watchChanges: true
    }

    FileView {
        id: cyclesView
        path: root.base + "/cycle_count"
    }

    FileView {
        id: full0View
        path: "/sys/class/power_supply/BAT0/energy_full"
    }

    FileView {
        id: full1View
        path: "/sys/class/power_supply/BAT1/energy_full"
    }

    FileView {
        id: fullBView
        path: "/sys/class/power_supply/BATT/energy_full"
    }

    FileView {
        id: design0View
        path: "/sys/class/power_supply/BAT0/energy_full_design"
    }

    FileView {
        id: design1View
        path: "/sys/class/power_supply/BAT1/energy_full_design"
    }

    FileView {
        id: designBView
        path: "/sys/class/power_supply/BATT/energy_full_design"
    }

    Process {
        id: writer
        onExited: (exitCode, exitStatus) => {
            limit0View.reload();
            limit1View.reload();
            limitBView.reload();
            if (exitCode !== 0) {
                Notifications.pushLocal("Sistema", "Charge limit", "Could not write to " + root.presentBases.join(", ") + " (code " + exitCode + "). pkexec needs a polkit agent to ask for the password.");
            }
        }
    }
}
