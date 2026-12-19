import QtQuick
import QtQuick.Layouts

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 0

    readonly property var available: Net.networks.filter(n => !n.connected)

    property var pending: null

    function activate(network) {
        if (network.connected)
            return;
        if (!network.known && Net.secured(network)) {
            root.pending = network;
            psk.text = "";
            psk.forceActiveFocus();
            return;
        }
        network.connect();
    }

    function connectedSub() {
        const net = Net.activeNetwork;
        if (!net)
            return "";
        const parts = [];
        if (Net.band !== "")
            parts.push(Net.band);
        parts.push("\u2212" + Math.abs(Net.dbm(net)) + " dBm");
        if (Net.ip !== "")
            parts.push(Net.ip);
        return parts.join(" · ");
    }

    PanelHeader {
        title: "REDE"
        code: "01"

        Switch {
            anchors.verticalCenter: parent.verticalCenter
            checked: Net.wifiEnabled
            interactive: !!Net.wifiDevice
            onClicked: Net.setWifiEnabled(!Net.wifiEnabled)
        }
    }

    PanelRow {
        id: connected
        visible: !!Net.activeNetwork
        selected: true
        clickable: false

        SvgIcon {
            name: "wifi"
            color: connected.textColor
        }

        Column {
            Layout.fillWidth: true
            spacing: 0

            Label {
                width: parent.width
                text: Net.activeNetwork ? Net.activeNetwork.name : ""
                color: connected.textColor
                elide: Text.ElideRight
            }

            Label {
                width: parent.width
                text: root.connectedSub()
                size: "micro"
                lineHeight: 1.35
                color: connected.subColor
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }
        }

        SvgIcon {
            name: "check"
            color: Tokens.cAccent
        }
    }

    Column {
        id: avail
        width: parent.width
        spacing: 0

        // Stagger applies to list children, not the whole block.
        readonly property var cascadeChildren: availCol.children

        Item {
            width: parent.width
            height: availCol.implicitHeight
            opacity: Net.wifiEnabled ? 1 : 0.4

            Column {
                id: availCol
                width: parent.width
                spacing: 0

                PanelLabel {
                    text: "DISPONÍVEIS"
                }

                ListView {
                    id: netList
                    width: parent.width
                    height: Math.min(contentHeight, Tokens.netListMax)
                    clip: true
                    model: root.available
                    boundsBehavior: Flickable.StopAtBounds

                    delegate: Item {
                        id: netItem
                        required property var modelData
                        required property int index

                        width: ListView.view.width
                        implicitHeight: netRow.implicitHeight
                        height: implicitHeight
                        opacity: 0
                        transform: Translate {
                            id: netMove
                            y: 4
                        }

                        Component.onCompleted: netCascade.restart()

                        SequentialAnimation {
                            id: netCascade

                            PauseAnimation {
                                duration: Math.min(netItem.index, Tokens.cascadeMax) * Tokens.cascadeStep
                            }

                            ParallelAnimation {
                                NumberAnimation {
                                    target: netItem
                                    property: "opacity"
                                    from: 0
                                    to: 1
                                    duration: Tokens.tBase
                                    easing.type: Tokens.easeOut
                                    easing.bezierCurve: Tokens.easeCurve
                                }

                                NumberAnimation {
                                    target: netMove
                                    property: "y"
                                    from: 4
                                    to: 0
                                    duration: Tokens.tBase
                                    easing.type: Tokens.easeOut
                                    easing.bezierCurve: Tokens.easeCurve
                                }
                            }
                        }

                        PanelRow {
                            id: netRow
                            width: parent.width
                            clickable: Net.wifiEnabled
                            divider: netItem.index > 0
                            onClicked: root.activate(netItem.modelData)

                            SvgIcon {
                                name: "wifi"
                                color: netRow.textColor
                            }

                            Label {
                                Layout.fillWidth: true
                                text: netItem.modelData.name
                                color: netRow.textColor
                                elide: Text.ElideRight
                            }

                            Label {
                                text: "\u2212" + Math.abs(Net.dbm(netItem.modelData)) + " dBm"
                                size: "micro"
                                color: netRow.subColor
                            }

                            SvgIcon {
                                visible: Net.secured(netItem.modelData)
                                name: "lock"
                                size: Tokens.iconSm
                                color: netRow.textColor
                            }
                        }
                    }
                }

                Label {
                    width: parent.width
                    visible: Net.wifiEnabled && root.available.length === 0
                    text: "Nenhuma rede encontrada"
                    px: 12
                    color: Tokens.cTextFaint
                    horizontalAlignment: Text.AlignHCenter
                    topPadding: 6
                    bottomPadding: 6
                }
            }
        }
    }

    PanelLabel {
        visible: root.pending !== null
        text: "SENHA PARA " + (root.pending ? root.pending.name.toUpperCase() : "")
    }

    Item {
        width: parent.width
        height: root.pending !== null ? Tokens.rowH : 0
        visible: root.pending !== null

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 10
            anchors.rightMargin: 10
            spacing: Tokens.sp2

            Rectangle {
                Layout.fillWidth: true
                implicitHeight: Tokens.btnH
                radius: Tokens.rSm
                color: Tokens.cBar
                border.width: 1
                border.color: psk.activeFocus ? Tokens.cAccent : Tokens.cLineStrong

                TextInput {
                    id: psk
                    anchors.fill: parent
                    anchors.leftMargin: Tokens.sp2
                    anchors.rightMargin: Tokens.sp2
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    color: Tokens.cText
                    font.family: Tokens.fontUi
                    font.pixelSize: Tokens.btnFs
                    selectionColor: Tokens.cAccentDim
                    selectedTextColor: Tokens.cText
                    onAccepted: root.confirm()
                }
            }

            Btn {
                text: "Conectar"
                onClicked: root.confirm()
            }
        }
    }

    PanelSection {
        PanelRow {
            id: wired
            clickable: false

            SvgIcon {
                name: "eth"
                color: wired.textColor
            }

            Column {
                Layout.fillWidth: true
                spacing: 0

                Label {
                    width: parent.width
                    text: "Ethernet"
                    color: wired.textColor
                }

                Label {
                    width: parent.width
                    text: Net.wiredLabel()
                    size: "micro"
                    lineHeight: 1.35
                    color: wired.subColor
                    elide: Text.ElideRight
                }
            }
        }
    }

    function confirm() {
        if (!root.pending)
            return;
        const net = root.pending;
        root.pending = null;
        net.connectWithPsk(psk.text);
    }
}
