import QtQuick

Rectangle {
    id: root

    property bool ghost: false
    property alias text: label.text
    property bool interactive: true

    signal clicked

    implicitWidth: label.implicitWidth + (ghost ? 16 : 24)
    implicitHeight: Tokens.btnH
    radius: Tokens.rSm
    color: click.containsMouse ? Tokens.cHover : "transparent"
    border.width: 1
    border.color: click.activeFocus ? Tokens.cAccent : (ghost ? "transparent" : Tokens.cLineStrong)

    Behavior on color {
        ColorAnimation {
            duration: Tokens.tBase
            easing.type: Tokens.easeColor
        }
    }

    Label {
        id: label
        px: Tokens.btnFs
        anchors.centerIn: parent
        color: click.containsMouse ? Tokens.cText : Tokens.cTextDim
    }

    FocusClick {
        id: click
        anchors.fill: parent
        enabled: root.interactive
        activeFocusOnTab: true
        onActivated: root.clicked()
    }
}
