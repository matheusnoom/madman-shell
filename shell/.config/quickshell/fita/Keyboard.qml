pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

// Use hyprctl eval: hyprctl keyword is rejected in Lua config.
Singleton {
    id: root

    readonly property var presets: [
        {
            id: "thinkpad",
            name: "ThinkPad",
            layout: "br",
            variant: "thinkpad",
            model: "thinkpad60",
            bar: "BR",
            headVal: "BR · ABNT2",
            val: "ABNT2",
            sub: "br · thinkpad · thinkpad60"
        },
        {
            id: "ext65",
            name: "65% externo",
            layout: "us",
            variant: "altgr-intl",
            model: "pc105",
            bar: "US",
            headVal: "US · INTL",
            val: "US INTL",
            sub: "us · altgr-intl · pc105"
        }
    ]

    property string activeId: ""
    property bool busy: false
    property string error: ""

    readonly property var activePreset: preset(activeId)
    readonly property string barCode: activePreset ? activePreset.bar : "—"
    readonly property string headVal: activePreset ? activePreset.headVal : "—"

    property string pendingId: ""
    property string applyOutput: ""

    function preset(id) {
        for (let i = 0; i < presets.length; i++) {
            if (presets[i].id === id)
                return presets[i];
        }
        return null;
    }

    function optionsCommand() {
        return ["sh", "-c", "hyprctl getoption input:kb_layout -j; hyprctl getoption input:kb_variant -j; hyprctl getoption input:kb_model -j"];
    }

    // One JSON line per option (str field).
    function parseOptions(text) {
        const lines = text.split("\n").filter(line => line.trim().startsWith("{"));
        if (lines.length < 3)
            return null;

        const values = [];
        for (let i = 0; i < 3; i++) {
            try {
                const option = JSON.parse(lines[i]);
                if (typeof option.str !== "string")
                    return null;
                values.push(option.str);
            } catch (e) {
                return null;
            }
        }

        return {
            layout: values[0],
            variant: values[1],
            model: values[2]
        };
    }

    function matchPreset(options) {
        if (!options)
            return "";

        for (let i = 0; i < presets.length; i++) {
            const item = presets[i];
            if (item.layout === options.layout
                    && item.variant === options.variant
                    && item.model === options.model)
                return item.id;
        }
        return "";
    }

    function refresh() {
        if (busy)
            return;

        readProc.running = false;
        readProc.command = optionsCommand();
        readProc.running = true;
    }

    function apply(id) {
        if (busy || id === activeId)
            return;

        const target = preset(id);
        if (!target)
            return;

        busy = true;
        error = "";
        pendingId = id;
        applyOutput = "";

        // Values are internal constants; quotes are escaped by construction.
        const code = 'hl.config({ input = { kb_layout = "' + target.layout
            + '", kb_variant = "' + target.variant
            + '", kb_model = "' + target.model + '" } })';
        applyProc.running = false;
        applyProc.command = ["hyprctl", "eval", code];
        applyProc.running = true;
    }

    function finishApply(options) {        if (pendingId === "")
            return;

        const target = preset(pendingId);
        activeId = matchPreset(options);
        const applied = applyOutput === "ok" && activeId === pendingId;

        if (applied) {
            error = "";
        } else {
            error = "Could not apply " + (target ? target.name : "the preset") + ".";
            Notifications.pushLocal("Sistema", "Keyboard", error);
        }

        pendingId = "";
        busy = false;
    }

    Process {
        id: readProc
        stdout: StdioCollector {
            onStreamFinished: {
                const options = root.parseOptions(this.text);
                root.activeId = root.matchPreset(options);
            }
        }
        stderr: StdioCollector {}
    }

    Process {
        id: applyProc
        stdout: StdioCollector {
            id: applyOut
        }
        stderr: StdioCollector {}
        onExited: (exitCode, exitStatus) => {
            root.applyOutput = applyOut.text.trim();
            // Read back state: stdout "ok" does not prove all three values applied.
            verifyProc.running = false;
            verifyProc.command = root.optionsCommand();
            verifyProc.running = true;
        }
    }

    Process {
        id: verifyProc
        stdout: StdioCollector {
            onStreamFinished: root.finishApply(root.parseOptions(this.text))
        }
        stderr: StdioCollector {}
    }

    Connections {
        target: Hyprland

        function onRawEvent(event) {
            if (root.busy)
                return;
            if (event.name === "activelayout" || event.name === "configreloaded")
                root.refresh();
        }
    }

    Component.onCompleted: root.refresh()
}
