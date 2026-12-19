import QtQuick

Rectangle {
    property alias text: label.text

    implicitWidth: label.implicitWidth + 8
    implicitHeight: label.implicitHeight + 4
    color: "transparent"
    border.width: 1
    border.color: Tokens.cLineStrong
    radius: 3

    Label {
        id: label
        anchors.centerIn: parent
        px: 10
        color: Tokens.cTextDim
    }
}
