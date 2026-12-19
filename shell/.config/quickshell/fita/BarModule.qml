import QtQuick
import Quickshell.Widgets

Item {
    id: root

    property string panel: ""
    property string screenName: ""
    property bool off: false
    property bool urgent: false
    property int padLeft: 9
    property int padRight: 9
    property int gap: 7

    property alias hovered: click.containsMouse

    default property alias content: content.data

    signal clicked

    implicitWidth: Math.max(32, content.implicitWidth + padLeft + padRight)
    implicitHeight: Tokens.modH

    readonly property bool open: panel !== "" && ShellState.openPanel === panel && ShellState.panelScreen === screenName
    readonly property color contentColor: urgent ? Tokens.cUrgent : (off ? Tokens.cTextFaint : ((hovered || open) ? Tokens.cText : Tokens.cTextDim))
    readonly property color valueColor: urgent ? Tokens.cUrgent : (off ? Tokens.cTextFaint : Tokens.cText)

    ClippingRectangle {
        anchors.fill: parent
        radius: Tokens.rMd
        color: root.open ? Tokens.cActive : (root.hovered ? Tokens.cHover : "transparent")
        border.width: 1
        border.color: click.activeFocus ? Tokens.cAccent : "transparent"

        Behavior on color {
            ColorAnimation {
                duration: Tokens.tBase
                easing.type: Tokens.easeColor
            }
        }

        Rectangle {
            visible: root.open
            anchors.bottom: parent.bottom
            anchors.left: parent.left
            anchors.right: parent.right
            height: 2
            color: Tokens.cAccent
        }
    }

    Row {
        id: content
        anchors.centerIn: parent
        spacing: root.gap
    }

    FocusClick {
        id: click
        anchors.fill: parent
        activeFocusOnTab: true
        onActivated: {
            if (root.panel !== "")
                ShellState.toggle(root.panel, root.screenName);
            root.clicked();
        }
    }
}
