import QtQuick

// Lock form: user and password fields, error message and shake.
// Parent is LockSurface, which supplies sizes and forwards signals.
Item {
    id: form

    property real cqw: 1
    property string userText: ""
    property bool userEditable: false
    property bool wrongPassword: false
    property bool authError: false
    property bool ready: false
    property bool primary: true
    property int errorSerial: 0
    property int userPx: 1
    property int userFieldPx: 1
    property int fieldPx: 1
    property int msgPx: 1

    signal submitPassword(string password)
    signal submitCredentials(string username, string password)
    signal passwordEdited()

    anchors.horizontalCenter: parent.horizontalCenter
    y: parent.height * 0.64 - height / 2
    width: Math.min(Tokens.panelW * 0.88, parent.width * 0.92)
    height: authColumn.height

    function focusField() {
        if (!primary)
            return;
        field.forceActiveFocus();
    }

    function focusFirst() {
        if (!primary || !ready)
            return;
        if (userEditable && userField.text.trim() === "")
            userField.forceActiveFocus();
        else
            field.forceActiveFocus();
    }

    function clearPassword() {
        field.text = "";
    }

    function restartFocusRetry() {
        focusRetry.restart();
    }

    function submit() {
        if (!primary)
            return;
        const password = field.text;
        field.text = "";
        if (userEditable)
            submitCredentials(userField.text.trim(), password);
        else
            submitPassword(password);
    }

    onErrorSerialChanged: {
        if (!primary)
            return;
        shakeAnim.restart();
        focusFirst();
    }

    // One short retry for a late compositor keyboard-enter event.
    Timer {
        id: focusRetry
        interval: 300
        repeat: false
        onTriggered: {
            if (form.primary && form.ready && !field.activeFocus && !userField.activeFocus)
                form.focusFirst();
        }
    }

    Column {
        id: authColumn
        anchors.left: parent.left
        anchors.right: parent.right
        spacing: 0

        Text {
            visible: form.userEditable
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "USUÁRIO"
            color: Tokens.cAccent
            font.family: Tokens.fontUi
            font.pixelSize: Tokens.fsMicro
            font.letterSpacing: Tokens.fsMicro * 0.4
            leftPadding: Tokens.fsMicro * 0.4
            bottomPadding: form.cqw * 0.6
        }

        Rectangle {
            visible: form.userEditable
            width: parent.width
            height: Math.max(36, Math.round(form.cqw * 2.0))
            radius: Tokens.rLg
            color: Tokens.cBarGlass
            border.width: 1
            border.color: (form.wrongPassword || form.authError) ? Tokens.cAccent : Tokens.cLineStrong

            TextInput {
                id: userField
                anchors.fill: parent
                anchors.leftMargin: Tokens.sp3
                anchors.rightMargin: Tokens.sp3
                verticalAlignment: TextInput.AlignVCenter
                horizontalAlignment: TextInput.AlignHCenter
                color: Tokens.cCream
                selectionColor: Tokens.cAccent
                selectedTextColor: Tokens.cVoid
                font.family: Tokens.fontUi
                font.pixelSize: form.userFieldPx
                font.letterSpacing: form.userFieldPx * 0.06

                cursorDelegate: Rectangle {
                    width: 2
                    height: Math.round(form.userFieldPx * 1.2)
                    color: Tokens.cAccent
                    visible: userField.activeFocus
                }
                inputMethodHints: Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase | Qt.ImhPreferLowercase
                onTextEdited: form.passwordEdited()
                Keys.onEscapePressed: (event) => { text = ""; event.accepted = true; }
                Keys.onReturnPressed: (event) => { form.focusField(); event.accepted = true; }
                Keys.onEnterPressed: (event) => { form.focusField(); event.accepted = true; }
                Keys.onTabPressed: (event) => { form.focusField(); event.accepted = true; }
            }

            MouseArea {
                anchors.fill: parent
                onClicked: userField.forceActiveFocus()
            }
        }

        Text {
            visible: !form.userEditable
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: form.userText
            color: Tokens.cCream
            font.family: Tokens.fontUi
            font.pixelSize: form.userPx
            font.letterSpacing: form.userPx * 0.06
            bottomPadding: form.cqw * 0.5
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            text: "SENHA"
            color: Tokens.cAccent
            font.family: Tokens.fontUi
            font.pixelSize: Tokens.fsMicro
            font.letterSpacing: Tokens.fsMicro * 0.4
            leftPadding: Tokens.fsMicro * 0.4
            topPadding: form.userEditable ? form.cqw * 0.6 : 0
            bottomPadding: form.cqw * 0.6
        }

        Item {
            id: fieldWrap
            width: parent.width
            height: Math.max(36, Math.round(form.cqw * 2.0))
            property real shakeOffset: 0
            transform: Translate { x: fieldWrap.shakeOffset }

            Rectangle {
                id: pill
                anchors.fill: parent
                radius: Tokens.rLg
                color: Tokens.cBarGlass
                border.width: 1
                border.color: (form.wrongPassword || form.authError || field.activeFocus) ? Tokens.cAccent : Tokens.cLineStrong

                MouseArea {
                    anchors.fill: parent
                    onClicked: form.focusField()
                }

                TextInput {
                    id: field
                    anchors.fill: parent
                    anchors.leftMargin: form.cqw * 1.0
                    anchors.rightMargin: form.cqw * 1.0
                    enabled: form.primary
                    readOnly: !form.primary
                    activeFocusOnTab: false
                    focus: false
                    horizontalAlignment: TextInput.AlignHCenter
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "\u2022"
                    color: Tokens.cText
                    selectionColor: Tokens.cAccent
                    selectedTextColor: Tokens.cVoid
                    font.family: Tokens.fontUi
                    font.pixelSize: form.fieldPx
                    font.letterSpacing: form.fieldPx * 0.3
                    clip: true
                    inputMethodHints: Qt.ImhSensitiveData | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase

                    cursorDelegate: Rectangle {
                        width: 2
                        height: Math.round(form.fieldPx * 1.15)
                        color: Tokens.cAccent
                        visible: field.activeFocus
                    }

                    onTextEdited: form.passwordEdited()

                    Keys.onEscapePressed: event => {
                        field.text = "";
                        form.passwordEdited();
                        event.accepted = true;
                    }

                    onAccepted: form.submit()
                }
            }
        }

        Text {
            width: parent.width
            horizontalAlignment: Text.AlignHCenter
            topPadding: form.cqw * 0.7
            text: form.authError ? "ERRO NA AUTENTICAÇÃO · SERVIÇO INDISPONÍVEL"
                : (form.wrongPassword ? "SENHA INCORRETA · TENTE NOVAMENTE" : "")
            color: (form.authError || form.wrongPassword) ? Tokens.cAccent : Tokens.cTextDim
            font.family: Tokens.fontUi
            font.pixelSize: form.msgPx
            font.letterSpacing: form.msgPx * 0.18
            leftPadding: form.msgPx * 0.18
            height: form.msgPx * 1.6 + topPadding
            verticalAlignment: Text.AlignTop
        }
    }

    SequentialAnimation {
        id: shakeAnim
        NumberAnimation { target: fieldWrap; property: "shakeOffset"; to: -Math.max(6, form.cqw * 0.45); duration: Math.max(1, Tokens.tBase / 2); easing.type: Tokens.easeOut; easing.bezierCurve: Tokens.easeCurve }
        NumberAnimation { target: fieldWrap; property: "shakeOffset"; to: Math.max(5, form.cqw * 0.4); duration: Math.max(1, Tokens.tBase / 2); easing.type: Tokens.easeOut; easing.bezierCurve: Tokens.easeCurve }
        NumberAnimation { target: fieldWrap; property: "shakeOffset"; to: -Math.max(3, form.cqw * 0.25); duration: Math.max(1, Tokens.tBase / 2); easing.type: Tokens.easeOut; easing.bezierCurve: Tokens.easeCurve }
        NumberAnimation { target: fieldWrap; property: "shakeOffset"; to: 0; duration: Math.max(1, Tokens.tBase / 2); easing.type: Tokens.easeOut; easing.bezierCurve: Tokens.easeCurve }
    }
}
