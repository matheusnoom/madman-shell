import QtQuick
import QtQuick.Shapes
import Quickshell

// Separate centered carousel; no veil, outside click closes via shell focus grab.
PanelWindow {
    id: win

    required property var modelData
    required property string screenName

    screen: modelData
    anchors {
        top: true
        left: true
    }
    margins {
        top: Tokens.panelTop - Tokens.shadowPadTop - (Tokens.islandGap + Tokens.islandZone)
        left: Math.round((screen.width - implicitWidth) / 2)
    }
    exclusiveZone: 0
    color: "transparent"
    aboveWindows: true
    focusable: true

    implicitWidth: Tokens.carouselW + Tokens.shadowPadX * 2
    implicitHeight: body.height + Tokens.shadowPadBottom

    visible: ShellState.openPanel === "wall" && ShellState.panelScreen === screenName

    Component.onCompleted: ShellState.registerWindow(win)
    Component.onDestruction: ShellState.unregisterWindow(win)

    readonly property int step: Tokens.cardW + Tokens.cardGap

    onVisibleChanged: {
        if (visible) {
            Wallpaper.refresh();
            fadeIn.restart();
            slideIn.restart();
            scanAnim.restart();
            runCascade();
            keyRoot.forceActiveFocus();
        }
    }

    CascadeAnimator {
        id: cascade
    }

    function runCascade() {
        cascade.play(content.children, false);
    }

    Item {
        id: keyRoot
        anchors.fill: parent
        focus: true

        Keys.onEscapePressed: ShellState.close()
        Keys.onLeftPressed: Wallpaper.step(-1)
        Keys.onRightPressed: Wallpaper.step(1)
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
            width: Tokens.carouselW
            height: content.implicitHeight + Tokens.sp3 * 2
            radius: Tokens.rLg
            color: Tokens.cSurface
            border.width: 1
            border.color: Tokens.cLineStrong

            Column {
                id: content
                x: Tokens.sp3
                y: Tokens.sp3
                width: parent.width - Tokens.sp3 * 2

                PanelHeader {
                    title: "WALLPAPER"
                    code: "05"

                    Label {
                        text: "wave · 30° · 1,8s"
                        size: "micro"
                        tracking: 0.04
                        color: Tokens.cTextFaint
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                Item {
                    id: stage
                    width: parent.width
                    height: Tokens.cardH
                    clip: true

                    property real pressX: 0
                    property real dragDX: 0
                    property bool suppressClick: false

                    function indexAt(px) {
                        const center = width / 2;
                        const active = Wallpaper.index;
                        for (let i = 0; i < Wallpaper.items.length; i++) {
                            const scale = i === active ? 1 : 0.82;
                            const cx = center + (i - track.position) * win.step;
                            if (Math.abs(px - cx) <= Tokens.cardW * scale / 2)
                                return i;
                        }
                        return -1;
                    }

                    Item {
                        id: track
                        y: 0
                        property real position: Wallpaper.index >= 0 ? Wallpaper.index : 0
                        property bool dragging: false

                        x: (stage.width - Tokens.cardW) / 2 - position * win.step

                        Behavior on position {
                            enabled: !track.dragging
                            NumberAnimation {
                                duration: Tokens.tScan
                                easing.type: Tokens.easeOut
                                easing.bezierCurve: Tokens.easeCurve
                            }
                        }

                        Connections {
                            target: Wallpaper

                            function onIndexChanged() {
                                if (!track.dragging)
                                    track.position = Wallpaper.index >= 0 ? Wallpaper.index : 0;
                            }

                            function onErrorChanged() {
                                if (Wallpaper.error !== "" && !track.dragging)
                                    track.position = Wallpaper.index >= 0 ? Wallpaper.index : 0;
                            }

                            function onVerifySerialChanged() {
                                if (!track.dragging)
                                    track.position = Wallpaper.index >= 0 ? Wallpaper.index : 0;
                            }
                        }

                        Repeater {
                            model: Wallpaper.items

                            delegate: Rectangle {
                                id: card

                                required property int index
                                required property var modelData

                                x: index * win.step
                                width: Tokens.cardW
                                height: Tokens.cardH
                                radius: Tokens.rMd
                                color: Tokens.cRaised
                                clip: true
                                border.width: 1
                                border.color: index === Wallpaper.index ? Tokens.cAccentDim : Tokens.cLineStrong
                                scale: index === Wallpaper.index ? 1 : 0.82
                                opacity: index === Wallpaper.index ? 1 : 0.55

                                Behavior on scale {
                                    NumberAnimation {
                                        duration: Tokens.tScan
                                        easing.type: Tokens.easeOut
                                        easing.bezierCurve: Tokens.easeCurve
                                    }
                                }
                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: Tokens.tScan
                                        easing.type: Tokens.easeOut
                                        easing.bezierCurve: Tokens.easeCurve
                                    }
                                }
                                Behavior on border.color {
                                    ColorAnimation {
                                        duration: Tokens.tScan
                                        easing.type: Tokens.easeColor
                                    }
                                }

                                Image {
                                    anchors.fill: parent
                                    source: "file://" + Wallpaper.dir.split("/").map(encodeURIComponent).join("/") + "/" + encodeURIComponent(card.modelData)
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    cache: true
                                }
                            }
                        }
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        acceptedButtons: Qt.LeftButton

                        property int pressedIndex: -1

                        onPressed: mouse => {
                            stage.pressX = mouse.x;
                            stage.dragDX = 0;
                            stage.suppressClick = false;
                            pressedIndex = stage.indexAt(mouse.x);
                            track.dragging = true;
                        }

                        onPositionChanged: mouse => {
                            if (!pressed || stage.suppressClick)
                                return;
                            const dx = mouse.x - stage.pressX;
                            stage.pressX = mouse.x;
                            stage.dragDX += dx;
                            track.position = track.position - dx / win.step;
                        }

                        onReleased: mouse => {
                            track.dragging = false;
                            if (Math.abs(stage.dragDX) > 60 && Wallpaper.items.length > 1) {
                                stage.suppressClick = true;
                                Wallpaper.step(stage.dragDX < 0 ? 1 : -1);
                                return;
                            }
                            track.position = Wallpaper.index >= 0 ? Wallpaper.index : 0;
                        }

                        onClicked: mouse => {
                            if (stage.suppressClick) {
                                stage.suppressClick = false;
                                return;
                            }
                            if (pressedIndex >= 0)
                                Wallpaper.apply(pressedIndex);
                        }
                    }

                    WheelHandler {
                        onWheel: event => {
                            const dx = event.angleDelta.x;
                            const dy = event.angleDelta.y;
                            const delta = Math.abs(dx) >= Math.abs(dy) ? dx : dy;
                            if (Math.abs(delta) < 1)
                                return;
                            const now = Date.now();
                            if (now - wheelLock < 260)
                                return;
                            wheelLock = now;
                            Wallpaper.step(delta < 0 ? 1 : -1);
                        }
                    }

                    property real wheelLock: 0

                    IBtn {
                        anchors.left: parent.left
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "chevron-left"
                        visible: Wallpaper.items.length > 1
                        onClicked: Wallpaper.step(-1)
                    }

                    IBtn {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        icon: "chevron-right"
                        visible: Wallpaper.items.length > 1
                        onClicked: Wallpaper.step(1)
                    }
                }

                Item {
                    width: parent.width
                    height: 34

                    Label {
                        id: capName
                        anchors.left: parent.left
                        anchors.leftMargin: 2
                        anchors.verticalCenter: parent.verticalCenter
                        width: Math.max(0, parent.width - capCount.width - Tokens.sp2 - 4)
                        text: Wallpaper.caption !== "" ? Wallpaper.caption : "—"
                        size: "panel"
                        color: Tokens.cText
                        elide: Text.ElideRight
                    }

                    Label {
                        id: capCount
                        anchors.right: parent.right
                        anchors.rightMargin: 2
                        anchors.verticalCenter: parent.verticalCenter
                        text: Wallpaper.counter
                        size: "micro"
                        color: Tokens.cTextFaint
                    }
                }

                Item {
                    width: parent.width
                    height: 22

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: Tokens.sp2
                        spacing: 6

                        Repeater {
                            model: Wallpaper.items.length

                            delegate: Item {
                                id: dot
                                required property int index

                                width: 18
                                height: 14

                                readonly property bool active: index === Wallpaper.index

                                Rectangle {
                                    anchors.centerIn: parent
                                    width: 5
                                    height: 5
                                    radius: 2.5
                                    color: dot.active ? Tokens.cAccent : (dotHover.containsMouse ? Tokens.cTextDim : Tokens.cTextFaint)
                                    scale: dot.active ? 1.35 : 1

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: Tokens.tBase
                                            easing.type: Tokens.easeColor
                                        }
                                    }
                                    Behavior on scale {
                                        NumberAnimation {
                                            duration: Tokens.tBase
                                            easing.type: Tokens.easeOut
                                        }
                                    }
                                }

                                MouseArea {
                                    id: dotHover
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: Wallpaper.apply(dot.index)
                                }
                            }
                        }
                    }
                }

                Label {
                    width: parent.width
                    topPadding: Tokens.sp2
                    wrapMode: Text.Wrap
                    text: Wallpaper.error !== ""
                        ? Wallpaper.error
                        : (Wallpaper.items.length === 0
                            ? "Nenhum wallpaper em ~/Pictures/wallpapers."
                            : "Troca ao vivo a cada passo · loop nos extremos · Esc fecha.")
                    size: "micro"
                    color: Wallpaper.error !== "" ? Tokens.cUrgent : Tokens.cTextFaint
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
                            duration: Tokens.tScan / 2
                            easing.type: Easing.Linear
                        }
                        PauseAnimation {
                            duration: Tokens.tScan / 2
                        }
                        NumberAnimation {
                            target: scan
                            property: "opacity"
                            from: 1
                            to: 0
                            duration: Tokens.tScan / 2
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
