import QtQuick
import Quickshell

PanelWindow {
    id: root

    required property var modelData

    screen: modelData
    anchors {
        top: true
        left: true
        right: true
    }
    margins {
        top: Tokens.islandGap
        left: Tokens.islandGap
        right: Tokens.islandGap
    }
    implicitHeight: Tokens.barH + Tokens.shadowPadBottom
    exclusiveZone: Tokens.islandZone
    color: "transparent"
    aboveWindows: true

    mask: Region {
        item: island
    }

    Component.onCompleted: ShellState.registerWindow(root)
    Component.onDestruction: ShellState.unregisterWindow(root)

    Shadow {
        tx: island.x
        ty: island.y
        tw: island.width
        th: island.height
    }

    Rectangle {
        id: island
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Tokens.barH
        radius: Tokens.rLg
        color: Tokens.cBar
        border.width: 1
        border.color: Tokens.cLineStrong
    }

    Item {
        anchors.fill: island
        anchors.leftMargin: Tokens.barPadX
        anchors.rightMargin: Tokens.barPadX
        anchors.topMargin: 1
        anchors.bottomMargin: 1

        Row {
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            spacing: Tokens.modGap

            BarModule {
                id: brand
                panel: "launcher"
                screenName: root.screen.name
                padLeft: 8
                padRight: 10
                gap: 8

                SvgIcon {
                    name: "star"
                    size: 18
                    color: Tokens.cAccent
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            Workspaces {
                screen: root.screen
            }
        }

        BarModule {
            anchors.centerIn: parent
            panel: "wall"
            screenName: root.screen.name

            Row {
                spacing: 6

                Label {
                    text: Clock.time
                    size: "bar"
                    color: Tokens.cText
                    anchors.verticalCenter: parent.verticalCenter
                }

                Label {
                    text: Clock.seconds
                    size: "micro"
                    color: Tokens.cAccent
                    anchors.verticalCenter: parent.verticalCenter
                }

                Label {
                    text: Clock.date
                    size: "micro"
                    tracking: 0.08
                    color: Tokens.cTextFaint
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Row {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Tokens.modGap

            BarModule {
                id: search
                panel: "launcher"
                screenName: root.screen.name

                SvgIcon {
                    name: "search"
                    size: Tokens.iconBar
                    color: search.contentColor
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            BarModule {
                id: now
                panel: "vol"
                screenName: root.screen.name
                visible: Player.available

                Item {
                    width: 10
                    height: 12
                    anchors.verticalCenter: parent.verticalCenter

                    Row {
                        anchors.bottom: parent.bottom
                        spacing: 2

                        Rectangle {
                            width: 2
                            height: Player.playing ? 5 : 2
                            radius: 1
                            color: Player.playing ? Tokens.cAccent : Tokens.cTextFaint
                        }
                        Rectangle {
                            width: 2
                            height: Player.playing ? 11 : 2
                            radius: 1
                            color: Player.playing ? Tokens.cAccent : Tokens.cTextFaint
                        }
                        Rectangle {
                            width: 2
                            height: Player.playing ? 8 : 2
                            radius: 1
                            color: Player.playing ? Tokens.cAccent : Tokens.cTextFaint
                        }
                    }
                }

                Label {
                    text: Player.artist !== "" ? Player.artist + " — " + Player.title : Player.title
                    size: "bar"
                    width: Math.min(implicitWidth, 320)
                    elide: Text.ElideRight
                    color: Player.playing ? now.contentColor : Tokens.cTextFaint
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            BarModule {
                id: net
                panel: "net"
                screenName: root.screen.name
                off: Net.wifiDevice ? !Net.wifiEnabled : !(Net.wiredDevice && Net.wiredDevice.connected)
                visible: !!Net.wifiDevice || !!Net.wiredDevice

                SvgIcon {
                    name: Net.wifiDevice ? (Net.wifiEnabled ? "wifi" : "wifi-off") : "eth"
                    size: Tokens.iconBar
                    color: net.contentColor
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            BarModule {
                id: vol
                panel: "vol"
                screenName: root.screen.name
                off: Audio.muted

                SvgIcon {
                    name: Audio.muted || Audio.percent === 0 ? "vol-mute" : (Audio.percent < 50 ? "vol-low" : "vol")
                    size: Tokens.iconBar
                    color: vol.contentColor
                    anchors.verticalCenter: parent.verticalCenter
                }

                Label {
                    text: Audio.muted ? "0" : Audio.percent
                    size: "bar"
                    color: vol.valueColor
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            BarModule {
                id: batt
                panel: "batt"
                screenName: root.screen.name
                visible: Battery.present
                urgent: Battery.low

                SvgIcon {
                    name: Battery.icon
                    size: Tokens.iconBar
                    color: batt.contentColor
                    anchors.verticalCenter: parent.verticalCenter
                }

                Label {
                    text: Battery.percent + "%"
                    size: "bar"
                    color: batt.valueColor
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            BarModule {
                id: kbd
                panel: "kbd"
                screenName: root.screen.name

                SvgIcon {
                    name: "kbd"
                    size: Tokens.iconBar
                    color: kbd.contentColor
                    anchors.verticalCenter: parent.verticalCenter
                }

                Label {
                    text: Keyboard.barCode
                    size: "bar"
                    color: kbd.valueColor
                    anchors.verticalCenter: parent.verticalCenter
                }
            }

            BarModule {
                id: bell
                panel: "notif"
                screenName: root.screen.name

                SvgIcon {
                    name: ShellState.dnd ? "bell-off" : "bell"
                    size: Tokens.iconBar
                    color: bell.contentColor
                    anchors.verticalCenter: parent.verticalCenter
                }

                Rectangle {
                    visible: !ShellState.dnd && Notifications.unread > 0
                    height: Tokens.badgeH
                    width: Math.max(Tokens.badgeH, badge.implicitWidth + 10)
                    radius: Tokens.badgeH / 2
                    color: Notifications.hasUrgent ? Tokens.cUrgent : Tokens.cAccentDim
                    anchors.verticalCenter: parent.verticalCenter

                    Label {
                        id: badge
                        anchors.centerIn: parent
                        text: Notifications.unread
                        px: Tokens.badgeFs
                        color: Notifications.hasUrgent ? Tokens.cVoid : Tokens.cText
                    }
                }
            }
        }
    }
}
