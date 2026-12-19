import QtQuick
import QtQuick.Layouts

Rectangle {
    id: root

    property bool selected: false
    property bool clickable: true
    property bool divider: false

    signal clicked

    default property alias content: content.data

    width: parent ? parent.width : 0
    implicitHeight: Math.max(Tokens.rowH, content.implicitHeight + 10)
    radius: Tokens.rMd
    color: root.selected ? Tokens.cActive : (click.containsMouse ? Tokens.cHover : "transparent")
    border.width: 1
    border.color: click.activeFocus ? Tokens.cAccent : "transparent"

    readonly property color textColor: (click.containsMouse || root.selected) ? Tokens.cText : Tokens.cTextDim
    readonly property color subColor: (click.containsMouse || root.selected) ? Tokens.cTextDim : Tokens.cTextFaint

    Behavior on color {
        ColorAnimation {
            duration: Tokens.tBase
            easing.type: Tokens.easeColor
        }
    }

    Rectangle {
        visible: root.divider
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: Tokens.cLine
    }

    RowLayout {
        id: content
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        anchors.topMargin: 5
        anchors.bottomMargin: 5
        spacing: Tokens.sp2
    }

    FocusClick {
        id: click
        anchors.fill: parent
        enabled: root.clickable
        activeFocusOnTab: true
        onActivated: root.clicked()
    }
}
