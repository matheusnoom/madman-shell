import QtQuick
import Quickshell
import Quickshell.Services.Greetd

// Boot greeter uses greetd because no session compositor exists yet for WlSessionLock.
// Without GREETD_SOCK, show error state without hanging.
Scope {
    id: root

    property string loginUsername: ""

    property string pendingPassword: ""
    // True only between a greetd prompt that needs a response and our reply.
    property bool awaitingResponse: false
    property bool wrongPassword: false
    property bool authError: false
    property int lockSerial: 0
    property int errorSerial: 0

    function startSession() {
        if (!Greetd.available) {
            root.authError = true;
            root.errorSerial++;
            return;
        }
        sessionStarter.tries = 0;
        sessionStarter.restart();
    }

    Component.onCompleted: {
        root.lockSerial++;
    }

    // createSession requires Inactive; authFailure returns to Inactive async, so poll until ready.
    Timer {
        id: sessionStarter
        property int tries: 0
        interval: 200
        repeat: true
        running: false
        onTriggered: {
            tries++;
            if (tries > 50) {
                root.authError = true;
                root.errorSerial++;
                stop();
                return;
            }
            if (!Greetd.available) {
                root.authError = true;
                root.errorSerial++;
                stop();
                return;
            }
            if (Greetd.state !== GreetdState.Inactive)
                return;
            if (root.loginUsername === "" || root.loginUsername === "greeter") {
                root.authError = true;
                root.errorSerial++;
                stop();
                return;
            }
            Greetd.createSession(root.loginUsername);
            stop();
        }
    }

    Connections {
        target: Greetd

        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (error) {
                root.pendingPassword = "";
                root.awaitingResponse = false;
                root.authError = true;
                root.errorSerial++;
                return;
            }
            root.awaitingResponse = responseRequired;
            // Password typed before the prompt arrives is answered here.
            if (responseRequired && root.pendingPassword !== "") {
                const password = root.pendingPassword;
                root.pendingPassword = "";
                root.awaitingResponse = false;
                Greetd.respond(password);
            }
        }

        function onAuthFailure(message) {
            root.pendingPassword = "";
            root.awaitingResponse = false;
            root.wrongPassword = true;
            root.authError = false;
            root.errorSerial++;
            root.lockSerial++;
            // Do not recreate session here; next submit uses the typed username.
        }

        function onReadyToLaunch() {
            root.awaitingResponse = false;
            Greetd.launch(["env", "PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin", "start-hyprland"]);
        }

        function onLaunched() {
            Qt.quit();
        }

        function onError(error) {
            root.pendingPassword = "";
            root.awaitingResponse = false;
            root.authError = true;
            root.errorSerial++;
        }
    }

    Variants {
        model: Quickshell.screens

        delegate: Scope {
            id: scr
            required property var modelData

            PanelWindow {
                id: win

                screen: scr.modelData
                anchors {
                    top: true
                    bottom: true
                    left: true
                    right: true
                }
                exclusiveZone: 0
                color: "transparent"
                focusable: true

                LockSurface {
                    lockSurface: win
                    userEditable: true
                    ready: Greetd.available
                    wrongPassword: root.wrongPassword
                    authError: root.authError
                    batteryText: ""
                    lockSerial: root.lockSerial
                    errorSerial: root.errorSerial
                    // Installed fallback image; the greeter user has no
                    // ~/Pictures/wallpapers of their own.
                    wallpaperSource: Quickshell.env("FITA_GREETER_WALLPAPER") || "/usr/share/fita-greeter/wallpaper.png"

                    onSubmitCredentials: (username, password) => {
                        root.loginUsername = username;
                        root.wrongPassword = false;
                        root.authError = false;
                        if (username === "" || username === "greeter") {
                            root.authError = true;
                            root.errorSerial++;
                            return;
                        }
                        root.pendingPassword = password;
                        if (!Greetd.available) {
                            root.pendingPassword = "";
                            root.authError = true;
                            root.errorSerial++;
                        } else if (Greetd.state === GreetdState.Authenticating && root.awaitingResponse) {
                            const pending = root.pendingPassword;
                            root.pendingPassword = "";
                            root.awaitingResponse = false;
                            Greetd.respond(pending);
                        } else if (Greetd.state === GreetdState.Inactive) {
                            root.startSession();
                        }
                    }

                    onPasswordEdited: {
                        root.wrongPassword = false;
                        root.authError = false;
                        root.pendingPassword = "";
                    }
                }
            }
        }
    }
}
