import QtQuick

// Lock clock, date and bottom status row (suspend chip, battery text).
Item {
    id: clockRoot

    property bool viaSuspend: false
    property string batteryText: ""
    property real cqw: 1
    property int clockPx: 1
    property int clockSecPx: 1
    property int datePx: 1
    property int msgPx: 1

    Item {
        id: clockBlock
        anchors.top: parent.top
        anchors.topMargin: clockRoot.height * 0.065 - clockRoot.clockPx * 0.21
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.max(clockRow.width, clockDate.width)
        height: clockRow.height + clockRoot.cqw * 1.0 + clockDate.height

        Row {
            id: clockRow
            anchors.top: parent.top
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: clockRoot.cqw * 0.35

            Text {
                id: clockTime
                text: Clock.time
                color: Tokens.cText
                font.family: Tokens.fontUi
                font.pixelSize: clockRoot.clockPx
                font.weight: Font.DemiBold
                font.letterSpacing: clockRoot.clockPx * 0.04
            }

            Text {
                text: Clock.seconds
                color: Tokens.cAccent
                font.family: Tokens.fontUi
                font.pixelSize: clockRoot.clockSecPx
                font.letterSpacing: clockRoot.clockSecPx * 0.04
                anchors.top: parent.top
                anchors.topMargin: clockRoot.cqw * 0.15
            }
        }

        Text {
            id: clockDate
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.top: clockRow.bottom
            anchors.topMargin: clockRoot.cqw * 1.0 - clockRoot.clockPx * 0.18
            text: Clock.date
            color: Tokens.cCream
            font.family: Tokens.fontUi
            font.pixelSize: clockRoot.datePx
            font.letterSpacing: clockRoot.datePx * 0.34
        }
    }

    Item {
        id: status
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: clockRoot.cqw * 2.2
        anchors.rightMargin: clockRoot.cqw * 2.2
        anchors.bottomMargin: clockRoot.cqw * 1.8
        height: chip.implicitHeight

        Rectangle {
            id: chip
            visible: clockRoot.viaSuspend
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            radius: 999
            color: "transparent"
            border.width: 1
            border.color: Tokens.cAccentDim
            implicitWidth: chipText.implicitWidth + clockRoot.cqw * 1.6
            implicitHeight: chipText.implicitHeight + clockRoot.cqw * 0.7

            Text {
                id: chipText
                anchors.centerIn: parent
                text: "SUSPENSO \u2192 BLOQUEADO"
                color: Tokens.cAccent
                font.family: Tokens.fontUi
                font.pixelSize: clockRoot.msgPx
                font.letterSpacing: clockRoot.msgPx * 0.22
            }
        }

        Text {
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            visible: clockRoot.batteryText !== ""
            text: clockRoot.batteryText
            color: Tokens.cTextDim
            font.family: Tokens.fontUi
            font.pixelSize: clockRoot.msgPx
            font.letterSpacing: clockRoot.msgPx * 0.22
        }
    }
}
