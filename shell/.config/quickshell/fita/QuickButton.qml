import QtQuick

Rectangle {
    id: root

    property string icon: ""
    property string label: ""
    property bool pressed: false

    signal clicked

    implicitHeight: Tokens.quickH
    radius: Tokens.rMd
    color: pressed ? Tokens.cAccentSoft : (click.containsMouse ? Tokens.cHover : "transparent")
    border.width: 1
    border.color: click.activeFocus ? Tokens.cAccent : (pressed ? Tokens.cAccentDim : Tokens.cLineStrong)

    Behavior on color {
        ColorAnimation {
            duration: Tokens.tBase
            easing.type: Tokens.easeColor
        }
    }

    readonly property color textColor: pressed ? Tokens.cAccent : (click.containsMouse ? Tokens.cText : Tokens.cTextDim)

    Column {
        anchors.centerIn: parent
        spacing: 3

        SvgIcon {
            name: root.icon
            size: Tokens.iconPanel
            color: root.textColor
            anchors.horizontalCenter: parent.horizontalCenter
        }

        Label {
            text: root.label
            size: "micro"
            color: root.textColor
            anchors.horizontalCenter: parent.horizontalCenter
        }
    }

    FocusClick {
        id: click
        anchors.fill: parent
        activeFocusOnTab: true
        onActivated: root.clicked()
    }
}
