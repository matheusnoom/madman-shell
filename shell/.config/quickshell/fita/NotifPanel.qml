import QtQuick
import Quickshell
import Quickshell.Io

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 0

    property bool powerMenu: false

    function screenshot() {
        shotProcess.command = [
            "sh", "-c",
            "mkdir -p \"$HOME/Pictures/Screenshots\" && grim \"$HOME/Pictures/Screenshots/$(date +%Y%m%d-%H%M%S).png\""
        ];
        shotProcess.running = true;
    }

    // Notify success only after grim exits with code 0.
    Process {
        id: shotProcess
        onExited: (exitCode, exitStatus) => {
            if (exitCode === 0)
                Notifications.pushLocal("Sistema", "Captura de tela", "Imagem salva em ~/Pictures/Screenshots.");
            else
                Notifications.pushLocal("Sistema", "Captura de tela", "Falha ao salvar (código " + exitCode + "). Instale o grim.");
        }
    }

    function lock() {
        Lock.lock();
    }

    function power(action) {
        root.powerMenu = false;
        ShellState.close();
        switch (action) {
        case "suspend":
            Lock.lockAndSuspend();
            break;
        case "reboot":
            Quickshell.execDetached(["systemctl", "reboot"]);
            break;
        case "poweroff":
            Quickshell.execDetached(["systemctl", "poweroff"]);
            break;
        case "logout":
            Quickshell.execDetached(["hyprctl", "dispatch", "exit"]);
            break;
        }
    }

    onVisibleChanged: if (!visible)
        root.powerMenu = false

    PanelHeader {
        title: "NOTIFICAÇÕES"
        code: Notifications.code

        Btn {
            text: "Limpar"
            ghost: true
            onClicked: Notifications.clear()
            anchors.verticalCenter: parent.verticalCenter
        }

        IBtn {
            icon: "moon"
            pressed: ShellState.dnd
            onClicked: ShellState.dnd = !ShellState.dnd
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Column {
        width: parent.width
        spacing: Tokens.sp2

        Repeater {
            model: Notifications.entries

            NotificationCard {
                dnd: ShellState.dnd
            }
        }
    }

    Label {
        width: parent.width
        visible: Notifications.entries.length === 0
        text: "Nenhuma notificação"
        px: 12
        color: Tokens.cTextFaint
        horizontalAlignment: Text.AlignHCenter
        topPadding: 22
        bottomPadding: 22
    }

    PanelSection {
        PanelLabel {
            text: "CONTROLES"
        }

        Item {
            width: parent.width
            height: quick.implicitHeight + Tokens.sp2

            Grid {
                id: quick
                width: parent.width
                columns: 4
                spacing: Tokens.sp2

                QuickButton {
                    width: (quick.width - Tokens.sp2 * 3) / 4
                    icon: "moon"
                    label: "DND"
                    pressed: ShellState.dnd
                    onClicked: ShellState.dnd = !ShellState.dnd
                }

                QuickButton {
                    width: (quick.width - Tokens.sp2 * 3) / 4
                    icon: "camera"
                    label: "Captura"
                    onClicked: root.screenshot()
                }

                QuickButton {
                    width: (quick.width - Tokens.sp2 * 3) / 4
                    icon: "lock"
                    label: "Bloquear"
                    onClicked: root.lock()
                }

                QuickButton {
                    width: (quick.width - Tokens.sp2 * 3) / 4
                    icon: "power"
                    label: "Energia"
                    pressed: root.powerMenu
                    onClicked: root.powerMenu = !root.powerMenu
                }
            }
        }

        Item {
            width: parent.width
            height: powerFlow.implicitHeight + Tokens.sp2
            visible: root.powerMenu

            Flow {
                id: powerFlow
                width: parent.width
                spacing: Tokens.sp2

                Btn {
                    text: "Suspender"
                    ghost: true
                    onClicked: root.power("suspend")
                }

                Btn {
                    text: "Reiniciar"
                    ghost: true
                    onClicked: root.power("reboot")
                }

                Btn {
                    text: "Desligar"
                    ghost: true
                    onClicked: root.power("poweroff")
                }

                Btn {
                    text: "Sair"
                    ghost: true
                    onClicked: root.power("logout")
                }
            }
        }

        MeterRow {
            icon: "sun"
            value: Brightness.percent / 100
            interactive: true
            valueText: Brightness.percent + "%"
            onCommitted: v => Brightness.setPercent(v * 100)
        }
    }
}
