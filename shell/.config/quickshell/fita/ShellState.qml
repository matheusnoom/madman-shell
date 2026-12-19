pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: root

    // "" | "net" | "vol" | "batt" | "kbd" | "notif" | "wall" | "launcher"
    property string openPanel: ""
    property string panelScreen: ""
    property bool dnd: false

    readonly property bool anyOpen: openPanel !== ""
    readonly property bool launcherOpen: openPanel === "launcher"

    // Windows in the focus grab; clicking outside any of them closes panels.
    property var windows: []

    function open(name, screenName) {
        openPanel = name;
        panelScreen = screenName || panelScreen;
    }

    function toggle(name, screenName) {
        if (openPanel === name && (!screenName || panelScreen === screenName)) {
            close();
        } else {
            open(name, screenName);
        }
    }

    function close() {
        openPanel = "";
    }

    function registerWindow(window) {
        if (windows.indexOf(window) === -1)
            windows = windows.concat([window]);
    }

    function unregisterWindow(window) {
        windows = windows.filter(w => w !== window);
    }
}
