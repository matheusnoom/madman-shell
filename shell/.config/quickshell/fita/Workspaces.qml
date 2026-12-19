import QtQuick
import Quickshell
import Quickshell.Hyprland

Row {
    id: root

    required property var screen

    spacing: 2
    leftPadding: 6

    readonly property var monitor: Hyprland.monitorFor(screen)
    readonly property int activeId: monitor && monitor.activeWorkspace ? monitor.activeWorkspace.id : (Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : -1)

    function find(id) {
        const list = Hyprland.workspaces.values;
        for (const ws of list) {
            if (ws.id === id)
                return ws;
        }
        return null;
    }

    Repeater {
        model: 5

        Item {
            id: wsItem
            required property int index

            readonly property int id: index + 1
            readonly property var ws: root.find(id)
            readonly property bool active: root.activeId === id
            readonly property bool occupied: !!ws && ws.toplevels.count > 0
            readonly property bool urgent: !!ws && ws.urgent

            width: 30
            height: Tokens.modH

            Rectangle {
                anchors.fill: parent
                radius: Tokens.rSm
                color: click.containsMouse ? Tokens.cHover : "transparent"
                border.width: 1
                border.color: click.activeFocus ? Tokens.cAccent : "transparent"

                Behavior on color {
                    ColorAnimation {
                        duration: Tokens.tBase
                        easing.type: Tokens.easeColor
                    }
                }
            }

            Rectangle {
                id: box
                anchors.fill: parent
                radius: Tokens.rSm
                color: "transparent"
                border.width: 1
                border.color: Tokens.cAccentDim
                visible: wsItem.active
                opacity: 0
                transform: Scale {
                    id: boxScale
                    xScale: 1.3
                    yScale: 1.3
                }

                ParallelAnimation {
                    id: boxAnim

                    NumberAnimation {
                        target: box
                        property: "opacity"
                        from: 0
                        to: 1
                        duration: Tokens.tWs
                        easing.type: Tokens.easeOut
                        easing.bezierCurve: Tokens.easeCurve
                    }

                    NumberAnimation {
                        target: boxScale
                        property: "xScale"
                        from: 1.3
                        to: 1
                        duration: Tokens.tWs
                        easing.type: Tokens.easeOut
                        easing.bezierCurve: Tokens.easeCurve
                    }

                    NumberAnimation {
                        target: boxScale
                        property: "yScale"
                        from: 1.3
                        to: 1
                        duration: Tokens.tWs
                        easing.type: Tokens.easeOut
                        easing.bezierCurve: Tokens.easeCurve
                    }
                }
            }

            onActiveChanged: if (wsItem.active)
                boxAnim.restart()

            Component.onCompleted: if (wsItem.active)
                boxAnim.restart()

            Label {
                anchors.centerIn: parent
                text: wsItem.id
                size: "bar"
                color: wsItem.active ? Tokens.cAccent : (wsItem.occupied ? Tokens.cTextDim : Tokens.cTextFaint)
            }

            Rectangle {
                visible: wsItem.urgent
                width: 5
                height: 5
                radius: 2.5
                color: Tokens.cUrgent
                anchors.top: parent.top
                anchors.topMargin: 5
                anchors.right: parent.right
                anchors.rightMargin: 4
            }

            FocusClick {
                id: click
                anchors.fill: parent
                activeFocusOnTab: true
                // Current Hyprland expects a Lua dispatcher in dispatch.
                onActivated: Hyprland.dispatch("hl.dsp.focus({ workspace = " + wsItem.id + " })")
            }
        }
    }
}
