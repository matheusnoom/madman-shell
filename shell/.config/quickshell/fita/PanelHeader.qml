import QtQuick

Item {
    id: root

    property string title: ""
    property string code: ""

    default property alias extra: extra.data

    width: parent ? parent.width : 0
    implicitHeight: Tokens.headH + 10 + 1 + Tokens.sp2

    Row {
        id: head
        anchors.left: parent.left
        anchors.top: parent.top
        height: Tokens.headH
        spacing: Tokens.sp2

        Label {
            text: root.title
            size: "micro"
            tracking: Tokens.lsLabel
            color: Tokens.cTextDim
            anchors.verticalCenter: parent.verticalCenter
        }

        Label {
            text: root.code
            size: "micro"
            tracking: 0.04
            color: Tokens.cCode
            visible: root.code !== ""
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    Row {
        id: extra
        anchors.right: parent.right
        anchors.top: parent.top
        height: Tokens.headH
        spacing: Tokens.sp2
    }

    Rectangle {
        anchors.top: head.bottom
        anchors.topMargin: 10
        anchors.left: parent.left
        anchors.right: parent.right
        height: 1
        color: Tokens.cLine
    }
}
