import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 0

    readonly property var profiles: [
        { label: "Economia", value: PowerProfile.PowerSaver },
        { label: "Equilibrado", value: PowerProfile.Balanced },
        { label: "Desempenho", value: PowerProfile.Performance }
    ]

    PanelHeader {
        title: "BATERIA"
        code: "03"
    }

    Item {
        width: parent.width
        height: pct.implicitHeight + 2 + 12

        Label {
            id: pct
            x: 10
            y: 2
            text: Battery.percent
            px: 40
            tracking: -0.02
            color: Tokens.cText
        }

        Label {
            anchors.left: pct.right
            anchors.leftMargin: 3
            anchors.baseline: pct.baseline
            text: "%"
            px: 16
            color: Tokens.cTextDim
        }

        Label {
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.verticalCenter: parent.verticalCenter
            text: Battery.stateLine + "\n" + Battery.timeLine
            size: "micro"
            lineHeight: 1.5
            horizontalAlignment: Text.AlignRight
            color: Tokens.cTextFaint
        }
    }

    SegMeter {
        x: 10
        width: parent.width - 20
        value: Battery.percent / 100
        segHeight: Tokens.bsegH
        onColor: Battery.low ? Tokens.cUrgent : Tokens.cAccent
    }

    PanelLabel {
        text: "PERFIL DE ENERGIA"
    }

    Rectangle {
        x: 10
        width: parent.width - 20
        height: Tokens.profileH
        radius: Tokens.rMd
        color: "transparent"
        border.width: 1
        border.color: Tokens.cLineStrong

        Row {
            anchors.fill: parent
            anchors.margins: 1

            Repeater {
                model: root.profiles

                Item {
                    id: profile
                    required property var modelData
                    required property int index

                    width: parent.width / 3
                    height: parent.height

                    Rectangle {
                        anchors.fill: parent
                        color: profile.modelData.value === PowerProfiles.profile ? Tokens.cActive : (click.containsMouse ? Tokens.cHover : "transparent")

                        Behavior on color {
                            ColorAnimation {
                                duration: Tokens.tBase
                                easing.type: Tokens.easeColor
                            }
                        }

                        Rectangle {
                            visible: profile.modelData.value === PowerProfiles.profile
                            anchors.bottom: parent.bottom
                            anchors.left: parent.left
                            anchors.right: parent.right
                            height: 2
                            color: Tokens.cAccent
                        }
                    }

                    Rectangle {
                        visible: profile.index > 0
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: 1
                        color: Tokens.cLineStrong
                    }

                    Label {
                        anchors.centerIn: parent
                        text: profile.modelData.label
                        px: Tokens.btnFs
                        color: profile.modelData.value === PowerProfiles.profile || click.containsMouse ? Tokens.cText : Tokens.cTextDim
                    }

                    FocusClick {
                        id: click
                        anchors.fill: parent
                        activeFocusOnTab: true
                        onActivated: PowerProfiles.profile = profile.modelData.value
                    }
                }
            }
        }
    }

    PanelSection {
        PanelRow {
            id: limit
            clickable: false
            visible: Battery.hasChargeLimit

            Column {
                Layout.fillWidth: true
                spacing: 0

                Label {
                    width: parent.width
                    text: "Limite de carga"
                    color: limit.textColor
                }

                Label {
                    width: parent.width
                    text: Battery.limitEnabled ? "carregar até " + Battery.chargeLimit + "%" : "sem limite"
                    size: "micro"
                    lineHeight: 1.35
                    color: limit.subColor
                }
            }

            Switch {
                checked: Battery.limitEnabled
                onClicked: Battery.setChargeLimit(!Battery.limitEnabled)
            }
        }

        PanelRow {
            id: health
            clickable: false
            divider: Battery.hasChargeLimit
            visible: Battery.health >= 0 || Battery.cycles >= 0

            Column {
                Layout.fillWidth: true
                spacing: 0

                Label {
                    width: parent.width
                    text: "Saúde"
                    color: health.textColor
                }

                Label {
                    width: parent.width
                    visible: Battery.cycles >= 0
                    text: Battery.cycles + " ciclos"
                    size: "micro"
                    lineHeight: 1.35
                    color: health.subColor
                }
            }

            Label {
                visible: Battery.health >= 0
                text: Battery.health + "%"
                size: "micro"
                color: health.subColor
            }
        }
    }
}
