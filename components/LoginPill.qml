pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Effects
import "theme"

// Login pill: avatar, name, response field and the sign-in button.
// Same API as the previous AuthPanel (focusInput, clearInput,
// wakeWithInitialText, submit, inputField), so the controller, the greetd
// bridge and the preview capture keep working unchanged.
FocusScope {
    id: root

    property var controller
    property string username: "user"
    property string loginUser: username
    property string avatar: ""
    property bool canCycleUser: false
    property string promptText: "Enter your password"
    property bool responseRequired: true
    property bool echoResponse: false
    property real scaleFactor: 1
    property bool capsLockOn: false
    property bool previewShortcutsEnabled: false
    // LIMIAR_REDUCED_MOTION: the caret stays solid instead of blinking.
    property bool reducedMotion: false
    property alias inputField: field
    signal userCycleRequested

    readonly property real s: scaleFactor
    // Dot count kept after Enter clears the field, so they can wait for PAM
    // and shake on rejection. Only a length; never the secret.
    property int heldDots: 0
    readonly property bool authenticating: controller.phase === GreeterController.Authenticating || controller.phase === GreeterController.Success
    readonly property bool error: controller.failureNoticeVisible
    readonly property bool focused: field.activeFocus && controller.acceptsKeyboardInput
    readonly property string message: controller.statusMessageVisible && controller.phase !== GreeterController.Failure
                                      ? controller.statusMessage
                                      : error ? Strings.wrongPassword
                                      : capsLockOn ? Strings.capsLockOn : ""
    readonly property bool messageIsError: error || (controller.statusMessageVisible && controller.statusMessageIsError)

    implicitWidth: Theme.pillWidth * s
    implicitHeight: Theme.pillHeight * s + messageArea.height

    function focusInput() {
        field.forceActiveFocus();
    }
    function clearInput() {
        field.clear();
    }
    function wakeWithInitialText(text) {
        if (!controller.isIdle)
            return;
        controller.wake();
        if (text.length === 0)
            return;
        field.insert(field.cursorPosition, text);
        controller.noteKey();
    }
    function submit(previewSuccess) {
        if (!controller.acceptsKeyboardInput || !responseRequired)
            return;
        let response = field.text;
        heldDots = echoResponse ? 0 : field.length;
        if (previewSuccess && previewShortcutsEnabled)
            controller.requestPreviewSuccess(loginUser, response);
        else
            controller.requestAuthentication(loginUser, response);
        field.clear();
        response = "";
    }

    Connections {
        target: root.controller
        function onPhaseChanged() {
            const phase = root.controller.phase;
            if (phase === GreeterController.Failure) {
                shake.restart();
            } else if (phase === GreeterController.Idle || phase === GreeterController.ReturnToIdle || phase === GreeterController.Wake) {
                root.heldDots = 0;
            }
        }
    }

    Rectangle {
        id: body
        width: Theme.pillWidth * root.s
        height: Theme.pillHeight * root.s
        radius: Theme.pillRadius * root.s
        color: Theme.glass
        transform: Translate { id: shakeShift }

        // Outline: faint on focus, stronger while there is text, full on error.
        // The focus line sits just inside the pill, with glass on both sides:
        // on the edge, a faint line blends into light wallpapers.
        Rectangle {
            objectName: "outline"
            readonly property real strength: !root.focused ? 0 : field.length > 0 ? Theme.focusTypingOpacity : Theme.focusOpacity
            anchors.fill: parent
            anchors.margins: root.error ? 0 : Theme.focusInset * root.s
            radius: parent.radius - anchors.margins
            color: "transparent"
            border.width: root.error ? Theme.ringWidth * root.s : Math.max(1, Theme.focusWidth * root.s)
            border.color: root.error ? Theme.error : Qt.alpha(Theme.accent, strength)
            Behavior on border.color { ColorAnimation { duration: Theme.hoverDuration } }
        }

        MouseArea {
            // A click anywhere on the pill wakes the greeter and focuses the field.
            anchors.fill: parent
            onClicked: {
                if (root.controller.isIdle)
                    root.controller.wake();
                else if (root.controller.acceptsKeyboardInput)
                    root.focusInput();
            }
        }

        // ---------- avatar ----------
        Rectangle {
            id: avatarCircle
            x: Theme.pillInset * root.s
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.avatarSize * root.s
            height: width
            radius: width / 2
            color: Theme.accent

            Text {
                anchors.centerIn: parent
                visible: avatarImage.status !== Image.Ready
                text: root.username.length > 0 ? root.username.charAt(0).toUpperCase() : "?"
                color: Theme.accentInk
                font.family: Theme.displayFamily
                font.weight: Theme.displayWeight
                font.pixelSize: Theme.avatarInitialSize * root.s
            }
            Image {
                id: avatarImage
                anchors.fill: parent
                visible: false
                source: root.avatar.length > 0 ? "file://" + root.avatar : ""
                sourceSize: Qt.size(width * 2, height * 2)
                fillMode: Image.PreserveAspectCrop
                smooth: true
            }
            Rectangle {
                id: avatarMask
                anchors.fill: parent
                radius: width / 2
                visible: false
                layer.enabled: true
            }
            MultiEffect {
                anchors.fill: parent
                visible: avatarImage.status === Image.Ready
                source: avatarImage
                maskEnabled: true
                maskSource: avatarMask
                maskThresholdMin: 0.5
                maskSpreadAtMin: 1.0
            }
        }

        // ---------- name ----------
        Text {
            id: nameLabel
            objectName: "nameLabel"
            anchors.left: avatarCircle.right
            anchors.leftMargin: 14 * root.s
            anchors.verticalCenter: parent.verticalCenter
            width: Math.min(implicitWidth, 150 * root.s)
            elide: Text.ElideRight
            text: root.username
            color: Theme.text
            font.family: Theme.textFamily
            font.weight: Theme.textWeight
            font.pixelSize: Theme.nameSize * root.s
            MouseArea {
                anchors.fill: parent
                enabled: root.canCycleUser
                cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
                onClicked: root.userCycleRequested()
            }
        }

        Rectangle {
            id: divider
            anchors.left: nameLabel.right
            anchors.leftMargin: 16 * root.s
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(1, root.s)
            height: 26 * root.s
            color: Theme.divider
        }

        // ---------- response ----------
        Item {
            id: fieldArea
            anchors.left: divider.right
            anchors.leftMargin: 16 * root.s
            anchors.right: submitButton.left
            anchors.rightMargin: 12 * root.s
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height
            clip: true

            TextInput {
                id: field
                anchors.fill: parent
                verticalAlignment: TextInput.AlignVCenter
                enabled: root.controller.acceptsKeyboardInput
                activeFocusOnTab: true
                activeFocusOnPress: true
                echoMode: root.echoResponse ? TextInput.Normal : TextInput.Password
                passwordCharacter: "•"
                passwordMaskDelay: 0
                maximumLength: 256
                color: Theme.text
                selectionColor: Theme.selection
                selectedTextColor: Theme.selectedText
                font.family: Theme.textFamily
                font.weight: Theme.textWeight
                font.pixelSize: Theme.fieldSize * root.s
                font.letterSpacing: root.echoResponse ? 0 : 1.5 * root.s
                // Own caret: Qt does not blink a custom delegate, and the
                // greeter may run without a platform theme (cursorFlashTime).
                cursorDelegate: Rectangle {
                    id: caret
                    width: Math.max(1, Math.round(Theme.caretWidth * root.s))
                    color: Theme.accent
                    visible: root.focused
                    readonly property bool blinking: visible && !field.typing && !root.reducedMotion
                    onBlinkingChanged: if (!blinking) opacity = 1
                    // ~1 s cycle: lit, soft fade out, off, soft fade in.
                    SequentialAnimation on opacity {
                        running: caret.blinking
                        loops: Animation.Infinite
                        PropertyAction { value: 1 }
                        PauseAnimation { duration: Theme.caretBlinkPeriod * .35 }
                        NumberAnimation { to: 0; duration: Theme.caretBlinkPeriod * .15; easing.type: Easing.InOutSine }
                        PauseAnimation { duration: Theme.caretBlinkPeriod * .35 }
                        NumberAnimation { to: 1; duration: Theme.caretBlinkPeriod * .15; easing.type: Easing.InOutSine }
                    }
                }
                // True while keys arrive; the caret holds still until
                // caretRestDelay passes without typing or moving it.
                property bool typing: false
                function noteActivity() {
                    typing = true;
                    caretRest.restart();
                }
                Timer {
                    id: caretRest
                    interval: Theme.caretRestDelay
                    onTriggered: field.typing = false
                }
                onCursorPositionChanged: if (activeFocus) noteActivity()
                onActiveFocusChanged: if (!activeFocus) { caretRest.stop(); typing = false; }
                inputMethodHints: root.echoResponse
                                  ? Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                                  : Qt.ImhHiddenText | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                Accessible.role: Accessible.EditableText
                Accessible.name: Strings.fieldPlaceholder(root.promptText)
                Accessible.passwordEdit: !root.echoResponse
                onTextChanged: if (length > 0) root.heldDots = 0
                onTextEdited: {
                    noteActivity();
                    root.controller.noteKey();
                }
                onAccepted: root.submit()
                Keys.onPressed: event => {
                    if (event.key === Qt.Key_Escape) {
                        root.controller.returnToIdle();
                        event.accepted = true;
                    } else if (root.previewShortcutsEnabled && event.key === Qt.Key_Q && (event.modifiers & Qt.ControlModifier)) {
                        Qt.quit();
                        event.accepted = true;
                    } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && (event.modifiers & Qt.ControlModifier)) {
                        root.submit(true);
                        event.accepted = true;
                    }
                }
            }
            // Held dots while PAM works; they shake away on rejection.
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: field.length === 0 && root.heldDots > 0
                text: "•".repeat(Math.min(root.heldDots, 40))
                color: Theme.text
                opacity: .55
                font: field.font
            }
            Text {
                anchors.verticalCenter: parent.verticalCenter
                visible: field.length === 0 && root.heldDots === 0
                text: Strings.fieldPlaceholder(root.promptText)
                elide: Text.ElideRight
                width: parent.width
                color: Theme.placeholder
                font.family: Theme.textFamily
                font.weight: Theme.textWeight
                font.pixelSize: Theme.fieldSize * root.s
            }
        }

        // ---------- sign in ----------
        Rectangle {
            id: submitButton
            objectName: "submitButton"
            anchors.right: parent.right
            anchors.rightMargin: Theme.pillInset * root.s
            anchors.verticalCenter: parent.verticalCenter
            width: Theme.buttonSize * root.s
            height: width
            radius: width / 2
            color: Theme.accent
            opacity: field.length > 0 || root.authenticating ? 1 : Theme.emptyButtonOpacity
            scale: submitMouse.pressed ? 0.94 : 1
            Behavior on opacity { NumberAnimation { duration: Theme.hoverDuration } }
            Behavior on scale { NumberAnimation { duration: 90 } }
            Accessible.role: Accessible.Button
            Accessible.name: Strings.signIn

            Image {
                anchors.centerIn: parent
                width: 22 * root.s
                height: width
                sourceSize: Qt.size(width * 2, height * 2)
                source: "../assets/icons/relogio/arrow-right.svg"
                // While PAM works the arrow breathes instead of a spinner.
                property real breath: 1
                opacity: breath
                SequentialAnimation on breath {
                    running: root.authenticating
                    loops: Animation.Infinite
                    alwaysRunToEnd: true
                    NumberAnimation { to: .35; duration: 420; easing.type: Easing.InOutSine }
                    NumberAnimation { to: 1; duration: 420; easing.type: Easing.InOutSine }
                }
            }
            MouseArea {
                id: submitMouse
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (root.controller.isIdle)
                        root.controller.wake();
                    else
                        root.submit();
                }
            }
        }
    }

    // ---------- message (error, PAM message, Caps Lock) ----------
    Item {
        id: messageArea
        anchors.top: body.bottom
        width: body.width
        height: 44 * root.s

        TextShade {
            target: messageLabel
            s: root.s
        }

        Text {
            id: messageLabel
            x: 24 * root.s
            y: 14 * root.s
            width: parent.width - x
            elide: Text.ElideRight
            textFormat: Text.PlainText
            text: root.message
            color: root.messageIsError ? Theme.errorText : Theme.placeholder
            font.family: Theme.textFamily
            font.weight: Theme.textWeight
            font.pixelSize: Theme.messageSize * root.s
            opacity: root.message.length > 0 && !root.authenticating ? 1 : 0
            Behavior on opacity { NumberAnimation { duration: 180 } }
        }
    }

    // Damped shake (450 ms); the held dots fade with it.
    SequentialAnimation {
        id: shake
        readonly property real a: 14 * root.s
        NumberAnimation { target: shakeShift; property: "x"; to: -shake.a;        duration: 55; easing.type: Easing.OutSine }
        NumberAnimation { target: shakeShift; property: "x"; to:  shake.a * 0.8;  duration: 75; easing.type: Easing.InOutSine }
        NumberAnimation { target: shakeShift; property: "x"; to: -shake.a * 0.55; duration: 75; easing.type: Easing.InOutSine }
        NumberAnimation { target: shakeShift; property: "x"; to:  shake.a * 0.33; duration: 75; easing.type: Easing.InOutSine }
        NumberAnimation { target: shakeShift; property: "x"; to: -shake.a * 0.15; duration: 75; easing.type: Easing.InOutSine }
        NumberAnimation { target: shakeShift; property: "x"; to: 0;               duration: 95; easing.type: Easing.OutSine }
        ScriptAction { script: root.heldDots = 0 }
    }
}
