import QtQuick
import QtQuick.Layouts
import Quickshell

PanelWindow {
    id: win

    required property var modelData
    required property string screenName

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
        bottom: true
    }
    exclusiveZone: 0
    color: "transparent"
    focusable: true

    visible: ShellState.openPanel === "launcher" && ShellState.panelScreen === screenName

    Component.onCompleted: {
        ShellState.registerWindow(win);
        win.rebuild();
    }
    Component.onDestruction: ShellState.unregisterWindow(win)

    onVisibleChanged: {
        if (visible) {
            query = "";
            win.filter();
            fadeIn.restart();
            slideIn.restart();
            scaleIn.restart();
            veilIn.restart();
            field.forceActiveFocus();
        }
    }

    property var all: []
    property var filtered: []
    property string query: ""

    function norm(text) {
        return (text || "").toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
    }

    function rebuild() {
        const list = DesktopEntries.applications.values.filter(e => !e.noDisplay);
        list.sort((a, b) => a.name.localeCompare(b.name, "pt-BR"));
        all = list;
        filter();
    }

    function filter() {
        const tokens = norm(query.trim()).split(/\s+/).filter(t => t !== "");
        filtered = all.filter(entry => {
            const hay = norm(entry.name + " " + entry.genericName + " " + entry.comment + " " + entry.keywords);
            return tokens.every(t => hay.indexOf(t) !== -1);
        });
        list.currentIndex = filtered.length > 0 ? 0 : -1;
    }

    function iconFor(entry) {
        const cats = (entry.categories || "") + ";" + (entry.genericName || "");
        if (/TerminalEmulator/i.test(cats))
            return "term";
        if (/WebBrowser/i.test(cats))
            return "globe";
        if (/FileManager/i.test(cats))
            return "folder";
        if (/AudioVideo|Player|Video/i.test(cats))
            return "film";
        if (/Graphics|Photography|Viewer|Image/i.test(cats))
            return "img";
        if (/Calculator/i.test(cats))
            return "calc";
        if (/TextEditor|Development|IDE/i.test(cats))
            return "file";
        if (/Settings|Preferences|System/i.test(cats))
            return "sliders";
        return "file";
    }

    function launch(entry) {
        ShellState.close();
        if (entry.runInTerminal) {
            // Terminal=true: run through $TERMINAL (default kitty).
            const term = Quickshell.env("TERMINAL") || "kitty";
            Quickshell.execDetached([term, "--"].concat(entry.command));
            return;
        }
        entry.execute();
    }

    function move(step) {
        const count = filtered.length;
        if (count === 0)
            return;
        list.currentIndex = (list.currentIndex + step + count) % count;
        list.positionViewAtIndex(list.currentIndex, ListView.Contain);
    }

    Rectangle {
        id: veil
        anchors.fill: parent
        color: Tokens.cVeil
        opacity: 0

        NumberAnimation {
            id: veilIn
            target: veil
            property: "opacity"
            from: 0
            to: 1
            duration: Tokens.tBase
            easing.type: Tokens.easeOut
            easing.bezierCurve: Tokens.easeCurve
        }

        MouseArea {
            anchors.fill: parent
            onClicked: ShellState.close()
        }
    }

    Item {
        id: anim
        x: (parent.width - width) / 2
        y: parent.height * 0.16
        width: Math.min(Tokens.launcherW, parent.width - 32)
        height: box.implicitHeight + Tokens.shadowPadTop + Tokens.shadowPadBottom
        opacity: 0
        transform: [
            Translate {
                id: slide
                y: -4
            },
            Scale {
                id: scale
                xScale: 0.98
                yScale: 0.98
            }
        ]

        NumberAnimation {
            id: fadeIn
            target: anim
            property: "opacity"
            from: 0
            to: 1
            duration: Tokens.tLaunch
            easing.type: Tokens.easeOut
            easing.bezierCurve: Tokens.easeCurve
        }

        NumberAnimation {
            id: slideIn
            target: slide
            property: "y"
            from: -4
            to: 0
            duration: Tokens.tLaunch
            easing.type: Tokens.easeOut
            easing.bezierCurve: Tokens.easeCurve
        }

        ParallelAnimation {
            id: scaleIn

            NumberAnimation {
                target: scale
                property: "xScale"
                from: 0.98
                to: 1
                duration: Tokens.tLaunch
                easing.type: Tokens.easeOut
                easing.bezierCurve: Tokens.easeCurve
            }

            NumberAnimation {
                target: scale
                property: "yScale"
                from: 0.98
                to: 1
                duration: Tokens.tLaunch
                easing.type: Tokens.easeOut
                easing.bezierCurve: Tokens.easeCurve
            }
        }

        Shadow {
            tx: box.x
            ty: box.y
            tw: box.width
            th: box.height
        }

        Rectangle {
            id: box
            x: 0
            y: Tokens.shadowPadTop
            width: parent.width
            implicitHeight: layout.implicitHeight
            height: implicitHeight
            radius: Tokens.rLg
            color: Tokens.cSurface
            border.width: 1
            border.color: Tokens.cLineStrong
            clip: true

            ColumnLayout {
                id: layout
                anchors.fill: parent
                spacing: 0

                TextInput {
                    id: field
                    Layout.fillWidth: true
                    Layout.preferredHeight: Tokens.launcherFieldH
                    leftPadding: Tokens.sp4
                    rightPadding: Tokens.sp4
                    verticalAlignment: TextInput.AlignVCenter
                    color: Tokens.cText
                    font.family: Tokens.fontUi
                    font.pixelSize: Tokens.launcherFieldFs
                    selectionColor: Tokens.cAccentDim
                    selectedTextColor: Tokens.cText
                    clip: true

                    text: win.query
                    onTextChanged: {
                        win.query = text;
                        win.filter();
                    }

                    Keys.onPressed: event => {
                        switch (event.key) {
                        case Qt.Key_Down:
                            win.move(1);
                            event.accepted = true;
                            break;
                        case Qt.Key_Up:
                            win.move(-1);
                            event.accepted = true;
                            break;
                        case Qt.Key_Return:
                        case Qt.Key_Enter:
                            if (list.currentIndex >= 0)
                                win.launch(win.filtered[list.currentIndex]);
                            event.accepted = true;
                            break;
                        case Qt.Key_Escape:
                            ShellState.close();
                            event.accepted = true;
                            break;
                        }
                    }

                    Text {
                        anchors.fill: parent
                        anchors.leftMargin: Tokens.sp4
                        anchors.rightMargin: Tokens.sp4
                        verticalAlignment: Text.AlignVCenter
                        visible: field.text === ""
                        text: "Buscar aplicativo…"
                        color: Tokens.cTextFaint
                        font.family: Tokens.fontUi
                        font.pixelSize: Tokens.launcherFieldFs
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Tokens.cLine
                }

                ListView {
                    id: list
                    Layout.fillWidth: true
                    Layout.preferredHeight: Math.min(contentHeight, Tokens.launcherListMax)
                    clip: true
                    model: win.filtered
                    boundsBehavior: Flickable.StopAtBounds
                    topMargin: Tokens.sp1
                    bottomMargin: Tokens.sp1

                    delegate: Item {
                        id: item
                        required property var modelData
                        required property int index

                        width: ListView.view.width
                        height: Tokens.launcherItemH

                        readonly property bool selected: list.currentIndex === index

                        Rectangle {
                            anchors.fill: parent
                            radius: Tokens.rMd
                            color: item.selected ? Tokens.cActive : (hover.containsMouse ? Tokens.cHover : "transparent")

                            Behavior on color {
                                ColorAnimation {
                                    duration: Tokens.tBase
                                    easing.type: Tokens.easeColor
                                }
                            }

                            Rectangle {
                                visible: item.selected
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                width: 2
                                color: Tokens.cAccent
                            }
                        }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 12
                            anchors.rightMargin: 12
                            spacing: 12

                            Rectangle {
                                implicitWidth: Tokens.launcherAppIcon
                                implicitHeight: Tokens.launcherAppIcon
                                radius: Tokens.rSm
                                color: Tokens.cRaised
                                border.width: 1
                                border.color: Tokens.cLineStrong

                                SvgIcon {
                                    anchors.centerIn: parent
                                    name: win.iconFor(item.modelData)
                                    size: 16
                                    color: Tokens.cTextDim
                                }
                            }

                            Label {
                                text: item.modelData.name
                                color: item.selected ? Tokens.cText : Tokens.cTextDim
                            }

                            Label {
                                Layout.fillWidth: true
                                Layout.leftMargin: -2
                                text: item.modelData.genericName || item.modelData.comment || ""
                                size: "micro"
                                color: item.selected ? Tokens.cTextDim : Tokens.cTextFaint
                                elide: Text.ElideRight
                            }

                            Kbd {
                                visible: item.selected
                                text: "↵"
                            }
                        }

                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: win.launch(item.modelData)
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: Tokens.cLine
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 40
                    Layout.leftMargin: Tokens.sp4
                    Layout.rightMargin: Tokens.sp4
                    spacing: Tokens.sp3

                    Row {
                        spacing: 1

                        Kbd {
                            text: "↑"
                        }
                        Kbd {
                            text: "↓"
                        }
                        Label {
                            text: " navegar"
                            size: "micro"
                            color: Tokens.cTextFaint
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Row {
                        spacing: 1

                        Kbd {
                            text: "↵"
                        }
                        Label {
                            text: " abrir"
                            size: "micro"
                            color: Tokens.cTextFaint
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Row {
                        spacing: 1

                        Kbd {
                            text: "esc"
                        }
                        Label {
                            text: " fechar"
                            size: "micro"
                            color: Tokens.cTextFaint
                            anchors.verticalCenter: parent.verticalCenter
                        }
                    }

                    Item {
                        Layout.fillWidth: true
                    }

                    Label {
                        text: win.filtered.length + (win.filtered.length === 1 ? " resultado" : " resultados")
                        size: "micro"
                        color: Tokens.cTextFaint
                    }
                }
            }
        }
    }

    Connections {
        target: DesktopEntries
        function onApplicationsChanged() {
            win.rebuild();
        }
    }
}
