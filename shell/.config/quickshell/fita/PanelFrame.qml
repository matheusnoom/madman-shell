import QtQuick
import QtQuick.Shapes
import Quickshell

PanelWindow {
    id: win

    required property var modelData
    required property string screenName

    screen: modelData
    anchors {
        top: true
        right: true
    }
    margins {
        // Hyprland already offsets below bar (6px gap + 50px zone); margin covers only the rest.
        top: Tokens.panelTop - Tokens.shadowPadTop - (Tokens.islandGap + Tokens.islandZone)
        right: Tokens.panelRight - Tokens.shadowPadX
    }
    exclusiveZone: 0
    color: "transparent"
    aboveWindows: true
    focusable: true

    implicitWidth: Tokens.panelW + Tokens.shadowPadX * 2
    implicitHeight: body.implicitHeight + Tokens.shadowPadTop + Tokens.shadowPadBottom

    // "wall" has its own centered window (WallpaperWindow.qml), outside this frame.
    visible: ShellState.openPanel !== "" && ShellState.openPanel !== "launcher" && ShellState.openPanel !== "wall" && ShellState.panelScreen === screenName

    Component.onCompleted: ShellState.registerWindow(win)
    Component.onDestruction: ShellState.unregisterWindow(win)

    onVisibleChanged: {
        if (visible) {
            fadeIn.restart();
            slideIn.restart();
            keyRoot.forceActiveFocus();
        }
    }

    // Blocks appear in a short stagger when the panel opens.

    CascadeAnimator {
        id: cascade
    }

    function blocks(item, out) {
        for (const child of item.children) {
            const kids = child.cascadeChildren;
            if (kids === undefined || kids === null) {
                out.push(child);
                continue;
            }
            for (const kid of kids) {
                if (kid && kid.cascadeChildren !== undefined && kid.cascadeChildren !== null)
                    blocks(kid, out);
                else
                    out.push(kid);
            }
        }
        return out;
    }

    function runCascade() {
        if (!loader.item)
            return;
        cascade.play(blocks(loader.item, []), true);
    }

    Item {
        id: keyRoot
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: ShellState.close()
    }

    Item {
        id: anim
        anchors.fill: parent
        opacity: 0
        transform: Translate {
            id: slide
            y: -4
        }

        NumberAnimation {
            id: fadeIn
            target: anim
            property: "opacity"
            from: 0
            to: 1
            duration: Tokens.tBase
            easing.type: Tokens.easeOut
            easing.bezierCurve: Tokens.easeCurve
        }

        NumberAnimation {
            id: slideIn
            target: slide
            property: "y"
            from: -4
            to: 0
            duration: Tokens.tBase
            easing.type: Tokens.easeOut
            easing.bezierCurve: Tokens.easeCurve
        }

        Shadow {
            tx: body.x
            ty: body.y
            tw: body.width
            th: body.height
        }

        Rectangle {
            id: body
            x: Tokens.shadowPadX
            y: Tokens.shadowPadTop
            width: Tokens.panelW
            implicitHeight: loader.item ? loader.item.implicitHeight + Tokens.sp3 * 2 : 0
            height: implicitHeight
            radius: Tokens.rLg
            color: Tokens.cSurface
            border.width: 1
            border.color: Tokens.cLineStrong

            Loader {
                id: loader
                x: Tokens.sp3
                y: Tokens.sp3
                width: parent.width - Tokens.sp3 * 2
                active: win.visible
                onLoaded: {
                    win.runCascade();
                    scanAnim.restart();
                }
                source: {
                    switch (ShellState.openPanel) {
                    case "net":
                        return "NetworkPanel.qml";
                    case "vol":
                        return "VolumePanel.qml";
                    case "batt":
                        return "BatteryPanel.qml";
                    case "kbd":
                        return "KeyboardPanel.qml";
                    case "notif":
                        return "NotifPanel.qml";
                    default:
                        return "";
                    }
                }
            }

            Rectangle {
                id: scanClip
                x: 1
                y: 1
                width: parent.width - 2
                height: parent.height - 2
                radius: Tokens.rLg - 1
                clip: true
                color: "transparent"

                Item {
                    id: scan
                    y: -28
                    width: parent.width
                    height: 28
                    opacity: 0

                    Rectangle {
                        width: parent.width
                        height: 27
                        gradient: Gradient {
                            GradientStop {
                                position: 0
                                color: "transparent"
                            }
                            GradientStop {
                                position: 0.8
                                color: Tokens.cAccentTrail
                            }
                            GradientStop {
                                position: 1
                                color: Tokens.cAccentTrail
                            }
                        }
                    }

                    Rectangle {
                        y: 27
                        width: parent.width
                        height: 1
                        color: Tokens.cAccent
                    }
                }

                ParallelAnimation {
                    id: scanAnim

                    NumberAnimation {
                        target: scan
                        property: "y"
                        from: -28
                        to: scanClip.height
                        duration: Tokens.tScan
                        easing.type: Tokens.easeOut
                        easing.bezierCurve: Tokens.easeCurve
                    }

                    SequentialAnimation {
                        NumberAnimation {
                            target: scan
                            property: "opacity"
                            from: 0
                            to: 1
                            duration: Tokens.tScan * 0.12
                            easing.type: Easing.Linear
                        }
                        PauseAnimation {
                            duration: Tokens.tScan * 0.63
                        }
                        NumberAnimation {
                            target: scan
                            property: "opacity"
                            from: 1
                            to: 0
                            duration: Tokens.tScan * 0.25
                            easing.type: Easing.Linear
                        }
                    }
                }
            }

            Shape {
                id: ribbon
                x: Tokens.sp3
                y: -1
                width: parent.width - Tokens.sp3 * 2
                height: 1
                opacity: 0.7
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: Tokens.cAccent
                    strokeWidth: 1
                    strokeStyle: ShapePath.DashLine
                    dashPattern: [6, 6]
                    startX: 0
                    startY: 0.5
                    PathLine {
                        x: ribbon.width
                        y: 0.5
                    }
                }
            }

            Shape {
                width: 9
                height: 9
                anchors.right: parent.right
                anchors.rightMargin: -1
                anchors.bottom: parent.bottom
                anchors.bottomMargin: -1
                preferredRendererType: Shape.CurveRenderer

                ShapePath {
                    strokeColor: Tokens.cAccent
                    strokeWidth: 1
                    fillColor: "transparent"
                    capStyle: ShapePath.FlatCap
                    PathSvg {
                        path: "M8.5 0A8.5 8.5 0 0 1 0 8.5"
                    }
                }
            }
        }
    }
}
