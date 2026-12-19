pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// FileView content is __text in Quickshell 0.3.2.
Singleton {
    id: root

    // Backlight name differs per GPU/driver. Probe the common names and use
    // the first one that exists.
    readonly property string base: intelView.loaded ? "/sys/class/backlight/intel_backlight"
        : amdView.loaded ? "/sys/class/backlight/amdgpu_bl0"
        : acpiView.loaded ? "/sys/class/backlight/acpi_video0"
        : nvidiaView.loaded ? "/sys/class/backlight/nvidia_0"
        : "/sys/class/backlight/intel_backlight"

    function num(view) {
        const value = parseInt(view.__text);
        return isNaN(value) ? 0 : value;
    }

    readonly property int max: num(maxView)
    readonly property int current: num(curView)
    readonly property int percent: max > 0 ? Math.round(current / max * 100) : 0

    function setPercent(p) {
        const v = Math.max(1, Math.min(100, Math.round(p)));
        setter.command = ["brightnessctl", "-e4", "-n2", "set", v + "%"];
        setter.running = true;
    }

    FileView { id: intelView; path: "/sys/class/backlight/intel_backlight/max_brightness" }
    FileView { id: amdView; path: "/sys/class/backlight/amdgpu_bl0/max_brightness" }
    FileView { id: acpiView; path: "/sys/class/backlight/acpi_video0/max_brightness" }
    FileView { id: nvidiaView; path: "/sys/class/backlight/nvidia_0/max_brightness" }

    FileView {
        id: maxView
        path: root.base + "/max_brightness"
    }

    FileView {
        id: curView
        path: root.base + "/brightness"
        watchChanges: true
    }

    Process {
        id: setter
        onExited: curView.reload()
    }

    // sysfs may not notify; re-read while panel is open.
    Timer {
        interval: 1500
        repeat: true
        running: ShellState.openPanel === "notif"
        onTriggered: curView.reload()
    }
}
