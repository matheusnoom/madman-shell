import QtQuick
import QtQuick.Layouts

Column {
    id: root

    width: parent ? parent.width : 0
    spacing: 0

    // Tab focus enters rows below PanelFrame's handler, so close on Esc here.
    Keys.onEscapePressed: ShellState.close()

    PanelHeader {
        title: "TECLADO"
        code: "04"

        Label {
            text: Keyboard.headVal
            size: "micro"
            color: Tokens.cTextDim
            anchors.verticalCenter: parent.verticalCenter
        }
    }

    PanelLabel {
        text: "PRESET GLOBAL"
    }

    Repeater {
        model: Keyboard.presets

        delegate: PanelRow {
            id: presetRow
            required property var modelData

            selected: Keyboard.activeId === modelData.id
            onClicked: Keyboard.apply(modelData.id)

            SvgIcon {
                name: "kbd"
                size: Tokens.iconPanel
                color: presetRow.textColor
                Layout.alignment: Qt.AlignVCenter
            }

            Column {
                Layout.fillWidth: true
                spacing: 0

                Label {
                    text: presetRow.modelData.name
                    color: presetRow.textColor
                }

                Label {
                    text: presetRow.modelData.sub
                    size: "micro"
                    color: presetRow.subColor
                }
            }

            Label {
                text: presetRow.modelData.val
                size: "micro"
                color: presetRow.textColor
                Layout.alignment: Qt.AlignVCenter
            }

            SvgIcon {
                name: "check"
                size: Tokens.iconSm
                color: Tokens.cAccent
                visible: presetRow.selected
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }

    Label {
        width: parent.width
        text: Keyboard.error !== "" ? Keyboard.error : "Aplica a todos os teclados conectados."
        size: "micro"
        color: Keyboard.error !== "" ? Tokens.cUrgent : Tokens.cTextFaint
        wrapMode: Text.Wrap
        topPadding: Tokens.sp3
        bottomPadding: Tokens.sp3
    }
}
