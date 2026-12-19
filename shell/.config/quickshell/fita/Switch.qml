import QtQuick

// Parent owns state: clicks only emit clicked, keeping display bound to data source.
Item {
    id: root

    property bool checked: false
    property bool interactive: true

    signal clicked

    implicitWidth: Tokens.switchW
    implicitHeight: Tokens.switchH

    Rectangle {
        id: track
        anchors.fill: parent
        radius: Tokens.switchH / 2
        color: root.checked ? Tokens.cAccentDim : Tokens.cLineStrong
        border.width: 1
        border.color: click.activeFocus ? Tokens.cAccent : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: Tokens.tBase
                easing.type: Tokens.easeColor
            }
        }

        Rectangle {
            id: pin
            width: Tokens.switchPin
            height: Tokens.switchPin
            radius: Tokens.switchPin / 2
            y: 2
            x: root.checked ? Tokens.switchW - Tokens.switchPin - 2 : 2
            color: root.checked ? Tokens.cAccent : Tokens.cTextDim

            Behavior on x {
                NumberAnimation {
                    duration: Tokens.tBase
                    easing.type: Tokens.easeOut
                    easing.bezierCurve: Tokens.easeCurve
                }
            }
            Behavior on color {
                ColorAnimation {
                    duration: Tokens.tBase
                    easing.type: Tokens.easeColor
                }
            }
        }
    }

    FocusClick {
        id: click
        anchors.fill: parent
        enabled: root.interactive
        activeFocusOnTab: true
        onActivated: root.clicked()
    }
}
