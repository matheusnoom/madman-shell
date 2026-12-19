import QtQuick
import QtQuick.Layouts

// DND opacity sits on an inner wrapper; panel cascade animates root opacity and would break binding.
Rectangle {
    id: root

    required property var modelData

    property bool dnd: false
    property bool toast: false
    property string timeOverride: ""
    property int lifetime: 5000

    function restartDrain() {
        if (root.toast)
            drain.restart();
    }

    width: parent ? parent.width : 0
    implicitHeight: content.implicitHeight + 10 + 12
    radius: Tokens.rMd
    color: toast ? Tokens.cSurface : Tokens.cRaised
    border.width: 1
    border.color: toast ? Tokens.cLineStrong : Tokens.cLine

    Item {
        anchors.fill: parent
        opacity: root.dnd ? 0.45 : 1

        Rectangle {
            x: 6
            y: 12
            width: 2
            height: parent.height - 24
            radius: 1
            color: root.modelData.urgent ? Tokens.cUrgent : (root.modelData.unread ? Tokens.cAccent : Tokens.cLineStrong)
        }

        Rectangle {
            visible: root.toast
            anchors.left: parent.left
            anchors.leftMargin: 14
            anchors.right: parent.right
            anchors.rightMargin: 10
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 4
            height: 1
            color: Tokens.cAccent
            opacity: 0.8
            transformOrigin: Item.Left
            transform: Scale {
                id: drainScale
                xScale: 1
                yScale: 1
            }

            NumberAnimation {
                id: drain
                target: drainScale
                property: "xScale"
                from: 1
                to: 0
                duration: Tokens.animations ? root.lifetime : 0
                easing.type: Easing.Linear
            }
        }

        Column {
            id: content
            x: 16
            y: 10
            width: parent.width - 16 - 12
            spacing: 0

            RowLayout {
                width: parent.width
                spacing: Tokens.sp2

                Label {
                    Layout.fillWidth: true
                    text: root.modelData.app.toUpperCase()
                    size: "micro"
                    tracking: Tokens.lsLabel
                    color: root.modelData.urgent ? Tokens.cUrgent : Tokens.cTextFaint
                    elide: Text.ElideRight
                }

                Label {
                    text: root.timeOverride !== "" ? root.timeOverride : root.modelData.time
                    size: "micro"
                    color: Tokens.cTextFaint
                }
            }

            Label {
                width: parent.width
                text: root.modelData.summary
                color: Tokens.cText
                topPadding: 2
                wrapMode: Text.Wrap
                maximumLineCount: 2
                elide: Text.ElideRight
            }

            Label {
                width: parent.width
                visible: root.modelData.body !== ""
                text: root.modelData.body
                px: Tokens.btnFs
                color: Tokens.cTextDim
                topPadding: 1
                wrapMode: Text.Wrap
                maximumLineCount: 4
                elide: Text.ElideRight
            }

            Flow {
                width: parent.width
                visible: !root.toast
                spacing: Tokens.sp2
                topPadding: Tokens.sp2

                Repeater {
                    model: root.modelData.actions

                    Btn {
                        required property var modelData

                        text: modelData.text
                        onClicked: {
                            console.log("fita: notification action", root.modelData.id, modelData.text);
                            Notifications.invoke(root.modelData, modelData);
                        }
                    }
                }

                Btn {
                    visible: root.modelData.unread
                    text: "Marcar como lida"
                    ghost: true
                    onClicked: {
                        console.log("fita: mark as read", root.modelData.id);
                        Notifications.markRead(root.modelData);
                    }
                }

                Btn {
                    text: "Dispensar"
                    ghost: true
                    onClicked: {
                        console.log("fita: dismiss", root.modelData.id);
                        Notifications.dismiss(root.modelData);
                    }
                }
            }
        }
    }
}
