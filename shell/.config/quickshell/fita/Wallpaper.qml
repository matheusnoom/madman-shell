pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Active wallpaper comes from awww query, never an optimistic index.
Singleton {
    id: root

    readonly property string dir: Quickshell.env("HOME") + "/Pictures/wallpapers"
    property var items: []
    property string currentPath: ""
    property int index: -1
    property string error: ""
    property bool busy: false
    property int pending: -1
    property int applying: -1
    property bool verifying: false
    property string applyError: ""
    property int verifySerial: 0

    readonly property string currentFile: currentPath === ""
        ? "" : currentPath.substring(currentPath.lastIndexOf("/") + 1)
    readonly property string caption: {
        const name = currentFile;
        const dot = name.lastIndexOf(".");
        return dot > 0 ? name.substring(0, dot) : name;
    }
    readonly property string counter: (index >= 0 ? index + 1 : "—") + " / " + items.length

    function refresh() {
        refreshList();
        refreshQuery();
    }

    function refreshList() {
        listProc.running = false;
        listProc.running = true;
    }

    function refreshQuery() {
        queryProc.running = false;
        queryProc.running = true;
    }

    function updateList(text) {
        const out = [];
        const seen = {};
        const lines = (text || "").split("\n");
        for (let i = 0; i < lines.length; i++) {
            const raw = lines[i].trim();
            const name = raw.substring(raw.lastIndexOf("/") + 1);
            if (name === "" || !/\.(jpe?g|png|webp|gif)$/i.test(name) || seen[name])
                continue;
            seen[name] = true;
            out.push(name);
        }
        out.sort((a, b) => a.localeCompare(b, "pt-BR"));
        items = out;
        recompute();
    }

    function updateQuery(text, ok) {
        // Daemon offline: keep known index and path.
        if (ok) {
            let path = "";
            const lines = (text || "").split("\n");
            for (let i = 0; i < lines.length; i++) {
                const match = lines[i].match(/image:\s*(.+?)\s*$/);
                if (match) {
                    path = match[1];
                    break;
                }
            }
            currentPath = path;
            recompute();
        }
        finishVerify(ok);
    }

    function recompute() {
        if (currentPath === "") {
            index = -1;
            return;
        }
        const file = currentPath.substring(currentPath.lastIndexOf("/") + 1);
        index = items.indexOf(file);
    }

    function pathFor(i) {
        return dir + "/" + items[i];
    }

    function step(delta) {
        if (items.length === 0)
            return;
        const base = index >= 0 ? index : 0;
        apply(base + delta);
    }

    function apply(i) {
        const count = items.length;
        if (count === 0)
            return;

        const target = ((i % count) + count) % count;
        if (busy) {
            pending = target;
            return;
        }
        if (target === index && currentPath !== "" && error === "")
            return;

        busy = true;
        pending = -1;
        applying = target;
        error = "";
        applyError = "";
        applyProc.running = false;
        applyProc.command = ["awww", "img", "--transition-type", "wave",
            "--transition-angle", "30", "--transition-duration", "1.8",
            "--transition-wave", "20,20", "--transition-fps", "60", pathFor(target)];
        applyProc.running = true;
    }

    function finishVerify(ok) {
        if (!verifying)
            return;

        verifying = false;
        busy = false;
        const target = applying;
        applying = -1;

        // Readback decides success: only if query points to target.
        if (!ok || index !== target) {
            const file = target >= 0 && target < items.length ? items[target] : "wallpaper";
            const detail = applyError.split("\n")[0];
            error = "Could not apply " + file + (detail !== "" ? ": " + detail : ".");
            Notifications.pushLocal("Sistema", "Wallpaper", error);
        } else {
            error = "";
        }

        verifySerial++;
        if (pending >= 0) {
            const next = pending;
            pending = -1;
            if (next !== index)
                apply(next);
        }
    }

    Component.onCompleted: refresh()

    Process {
        id: listProc

        command: ["find", root.dir, "-maxdepth", "1", "-type", "f"]

        stdout: StdioCollector {
            onStreamFinished: root.updateList(this.text)
        }
        stderr: StdioCollector {}
    }

    Process {
        id: queryProc

        command: ["awww", "query"]

        stdout: StdioCollector {
            id: queryOut
        }
        stderr: StdioCollector {}
        onExited: (exitCode, exitStatus) => root.updateQuery(queryOut.text, exitCode === 0)
    }

    Process {
        id: applyProc

        stdout: StdioCollector {}
        stderr: StdioCollector {
            id: applyErr
        }
        onExited: (exitCode, exitStatus) => {
            root.applyError = exitCode === 0 ? "" : (applyErr.text || "").trim();
            root.verifying = true;
            root.refreshQuery();
        }
    }
}
