//@ pragma IconTheme Adwaita

import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Scope {
    function focusedScreenName() {
        const monitor = Hyprland.focusedMonitor;
        if (!monitor)
            return "";
        const screens = Quickshell.screens;
        for (const screen of screens) {
            if (screen.name === monitor.name)
                return screen.name;
        }
        return "";
    }

    Variants {
        model: Quickshell.screens

        delegate: Scope {
            id: scr
            required property var modelData

            Bar {
                modelData: scr.modelData
            }

            PanelFrame {
                modelData: scr.modelData
                screenName: scr.modelData.name
            }

            WallpaperWindow {
                modelData: scr.modelData
                screenName: scr.modelData.name
            }

            LauncherWindow {
                modelData: scr.modelData
                screenName: scr.modelData.name
            }

            ToastWindow {
                modelData: scr.modelData
                screenName: scr.modelData.name
            }
        }
    }

    // Focus grab: clicking outside registered shell windows closes open panel or launcher.
    HyprlandFocusGrab {
        active: ShellState.anyOpen
        windows: ShellState.windows
        onCleared: ShellState.close()
    }

    IpcHandler {
        target: "fita"

        function toggleLauncher() {
            ShellState.toggle("launcher", focusedScreenName());
        }

        function togglePanel(name: string) {
            ShellState.toggle(name, focusedScreenName());
        }

        function close() {
            ShellState.close();
        }

        function setDnd(on: bool) {
            ShellState.dnd = on;
        }

        // keybinds.lua calls media keys here via IPC (MPRIS through Player).
        function playerNext() {
            Player.next();
        }

        function playerPrevious() {
            Player.previous();
        }

        function playerToggle() {
            Player.toggle();
        }

        function lock() {
            Lock.lock();
        }

        function lockSuspend() {
            Lock.lockAndSuspend();
        }
    }
}
