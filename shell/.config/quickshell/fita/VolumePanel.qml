import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 0

    function sinkSub(node) {
        if (Audio.isBluetooth(node)) {
            const profile = node.properties["api.bluez5.profile"];
            return profile ? "Bluetooth · " + profile.toUpperCase() : "Bluetooth";
        }
        return node.properties["device.profile.description"] || "";
    }

    PanelHeader {
        title: "VOLUME"
        code: "02"

        Label {
            text: Audio.percent + "%"
            size: "micro"
            color: Tokens.cTextDim
            anchors.verticalCenter: parent.verticalCenter
        }

        IBtn {
            icon: Audio.muted ? "vol-mute" : "vol"
            pressed: Audio.muted
            onClicked: Audio.setMuted(!Audio.muted)
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    MeterRow {
        icon: Audio.muted ? "vol-mute" : (Audio.percent < 50 ? "vol-low" : "vol")
        value: Audio.volume
        interactive: true
        dimmed: Audio.muted
        onCommitted: v => Audio.setVolume(v)
    }

    PanelLabel {
        text: "SAÍDA"
    }

    Repeater {
        model: Audio.sinks

        Item {
            required property var modelData
            required property int index

            width: parent.width
            implicitHeight: sinkRow.implicitHeight

            PanelRow {
                id: sinkRow
                divider: index > 0
                selected: modelData === Audio.sink
                onClicked: Audio.setDefaultSink(modelData)

                SvgIcon {
                    name: Audio.isBluetooth(modelData) ? "head" : "vol-low"
                    color: sinkRow.textColor
                }

                Column {
                    Layout.fillWidth: true
                    spacing: 0

                    Label {
                        width: parent.width
                        text: Audio.label(modelData)
                        color: sinkRow.textColor
                        elide: Text.ElideRight
                    }

                    Label {
                        width: parent.width
                        visible: text !== ""
                        text: root.sinkSub(modelData)
                        size: "micro"
                        lineHeight: 1.35
                        color: sinkRow.subColor
                        elide: Text.ElideRight
                    }
                }

                SvgIcon {
                    name: "check"
                    color: Tokens.cAccent
                    opacity: sinkRow.selected ? 1 : 0
                }
            }
        }
    }

    PanelSection {
        PanelLabel {
            text: "ENTRADA"
        }

        MeterRow {
            icon: "mic"
            value: Audio.inputVolume
            interactive: true
            valueText: Audio.inputPercent + "%"
            onCommitted: v => Audio.setInputVolume(v)
        }
    }

    PanelSection {
        visible: Player.available

        Column {
            width: parent.width
            spacing: 10

            Item {
                width: parent.width
                height: Tokens.coverSize

                Rectangle {
                    id: cover
                    width: Tokens.coverSize
                    height: Tokens.coverSize
                    radius: Tokens.rSm
                    color: Tokens.cRaised
                    border.width: 1
                    border.color: Tokens.cLineStrong
                    clip: true

                    Image {
                        id: art
                        anchors.fill: parent
                        anchors.margins: 1
                        source: Player.artUrl
                        fillMode: Image.PreserveAspectCrop
                        visible: status === Image.Ready
                    }

                    Shape {
                        anchors.centerIn: parent
                        width: 36
                        height: 36
                        visible: !art.visible
                        preferredRendererType: Shape.CurveRenderer

                        ShapePath {
                            strokeColor: Tokens.cAccentHalf
                            strokeWidth: 1
                            fillColor: "transparent"
                            PathSvg {
                                path: "M3 15a12 12 0 1 0 24 0a12 12 0 1 0-24 0"
                            }
                        }
                        ShapePath {
                            strokeColor: Tokens.cAccentStrong
                            strokeWidth: 1
                            fillColor: "transparent"
                            PathSvg {
                                path: "M7.5 15a7.5 7.5 0 1 0 15 0a7.5 7.5 0 1 0-15 0"
                            }
                        }
                        ShapePath {
                            strokeColor: Tokens.cAccent
                            strokeWidth: 1
                            fillColor: "transparent"
                            PathSvg {
                                path: "M12.5 15a2.5 2.5 0 1 0 5 0a2.5 2.5 0 1 0-5 0"
                            }
                        }
                    }
                }

                Column {
                    anchors.left: cover.right
                    anchors.leftMargin: 10
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 0

                    Label {
                        width: parent.width
                        text: Player.title
                        color: Tokens.cText
                        elide: Text.ElideRight
                    }

                    Label {
                        width: parent.width
                        text: Player.album !== "" ? Player.artist + " · " + Player.album : Player.artist
                        size: "micro"
                        lineHeight: 1.35
                        color: Tokens.cTextFaint
                        elide: Text.ElideRight
                    }
                }
            }

            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Tokens.sp2

                IBtn {
                    icon: "prev"
                    onClicked: Player.previous()
                }

                IBtn {
                    icon: Player.playing ? "pause" : "play"
                    main: true
                    onClicked: Player.toggle()
                }

                IBtn {
                    icon: "next"
                    onClicked: Player.next()
                }
            }

            Item {
                width: parent.width
                height: Tokens.sliderH

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: Tokens.sp2
                    anchors.rightMargin: Tokens.sp2
                    spacing: Tokens.sp2

                    SegMeter {
                        Layout.fillWidth: true
                        value: Player.length > 0 ? Player.position / Player.length : 0
                        interactive: Player.length > 0
                        onCommitted: v => Player.seek(v)
                    }

                    Label {
                        text: Player.elapsed + " / " + Player.total
                        size: "micro"
                        color: Tokens.cTextDim
                    }
                }
            }
        }
    }
}
