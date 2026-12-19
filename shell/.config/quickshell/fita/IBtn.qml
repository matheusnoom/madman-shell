import QtQuick

Rectangle {
    id: root

    property string icon: ""
    property bool pressed: false
    property bool main: false
    property bool interactive: true

    signal clicked

    implicitWidth: Tokens.ibtnSize
    implicitHeight: Tokens.ibtnSize
    radius: Tokens.rSm
    color: click.containsMouse ? Tokens.cHover : "transparent"
    border.width: 1
    border.color: click.activeFocus ? Tokens.cAccent : (pressed ? Tokens.cAccentDim : "transparent")

    Behavior on color {
        ColorAnimation {
            duration: Tokens.tBase
            easing.type: Tokens.easeColor
        }
    }

    SvgIcon {
        anchors.centerIn: parent
        name: root.icon
        size: Tokens.iconPanel
        color: root.pressed ? Tokens.cAccent : (root.main ? Tokens.cText : Tokens.cTextDim)
    }

    FocusClick {
        id: click
        anchors.fill: parent
        enabled: root.interactive
        activeFocusOnTab: true
        onActivated: root.clicked()
    }
}
