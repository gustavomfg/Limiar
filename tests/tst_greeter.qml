import QtQuick
import QtTest
import "../components"
import "../components/theme"

// Login pill and controller states of the "relógio janela" design, driven by
// the preview authenticator (Enter fails, Ctrl+Enter succeeds).
TestCase {
    id: testCase

    name: "NocturneGreeter"
    when: windowShown
    visible: true
    width: 1280
    height: 720

    GreeterController {
        id: controller
    }

    PreviewAuthenticator {
        id: previewBackend
        controller: controller
    }

    AuthenticatorBridge {
        id: boundary
        controller: controller
        backend: previewBackend
        selectedUser: "preview-user"
        selectedSession: "preview-session"
    }

    LoginPill {
        id: pill
        x: 40
        y: 40
        controller: controller
        username: "Ana Lima"
        loginUser: "preview-user"
        previewShortcutsEnabled: true
        promptText: boundary.promptText
        responseRequired: boundary.responseRequired
        echoResponse: boundary.echoResponse
    }

    SignalSpy {
        id: responseSpy
        target: controller
        signalName: "authenticationResponseSubmitted"
    }

    SignalSpy {
        id: cycleSpy
        target: pill
        signalName: "userCycleRequested"
    }

    Connections {
        target: controller
        function onFocusInputRequested() {
            pill.focusInput();
        }
        function onClearInputRequested() {
            pill.clearInput();
        }
        function onPhaseChanged() {
            if (controller.phase === GreeterController.Authenticating || controller.phase === GreeterController.Success || controller.phase === GreeterController.Idle)
                testCase.forceActiveFocus();
            else if (controller.phase === GreeterController.Failure)
                pill.focusInput();
        }
    }

    function init() {
        Strings.language = "en";
        pill.capsLockOn = false;
        pill.canCycleUser = false;
    }

    function cleanup() {
        if (!controller.isIdle)
            controller.returnToIdle();
        tryCompare(controller, "phase", GreeterController.Idle, 1200);
        pill.inputField.clear();
        responseSpy.clear();
        cycleSpy.clear();
    }

    function wakeAndWait() {
        controller.wake();
        tryCompare(controller, "phase", GreeterController.Auth, 1200);
        verify(pill.inputField.activeFocus);
    }

    function test_initialIdle() {
        compare(controller.phase, GreeterController.Idle);
        verify(!controller.acceptsKeyboardInput);
        verify(!pill.inputField.enabled);
        compare(pill.message, "");
    }

    function test_firstKeyAtIdleIsRetained() {
        pill.wakeWithInitialText("a");
        compare(controller.phase, GreeterController.Wake);
        compare(pill.inputField.text, "a");
        verify(pill.inputField.activeFocus);
        compare(pill.inputField.echoMode, TextInput.Password);
        controller.returnToIdle();
        tryCompare(controller, "phase", GreeterController.Idle, 1200);
        compare(pill.inputField.text, "");
    }

    function test_keyboardInputAndFailure() {
        wakeAndWait();
        keyClick(Qt.Key_A);
        keyClick(Qt.Key_B);
        compare(pill.inputField.text, "ab");

        keyClick(Qt.Key_Return);
        compare(controller.phase, GreeterController.Authenticating);
        compare(pill.inputField.text, "");
        compare(responseSpy.count, 1);
        // Only the dot count survives the submit, never the text.
        compare(pill.heldDots, 2);
        verify(pill.authenticating);

        tryCompare(controller, "phase", GreeterController.Failure, 1200);
        verify(pill.error);
        compare(pill.message, Strings.wrongPassword);
        verify(pill.messageIsError);
        verify(pill.inputField.activeFocus);
        tryCompare(pill, "heldDots", 0, 1000);
        tryCompare(controller, "phase", GreeterController.Auth, 1200);
    }

    function test_retypeDuringFailureRecovery() {
        wakeAndWait();
        keyClick(Qt.Key_A);
        keyClick(Qt.Key_Return);
        tryCompare(controller, "phase", GreeterController.Failure, 1200);
        verify(controller.acceptsKeyboardInput);
        keyClick(Qt.Key_B);
        compare(pill.inputField.text, "b");
        compare(pill.heldDots, 0);
        tryCompare(controller, "phase", GreeterController.Auth, 1200);
        keyClick(Qt.Key_Return);
        compare(controller.phase, GreeterController.Authenticating);
        compare(responseSpy.count, 2);
        tryCompare(controller, "phase", GreeterController.Failure, 1200);
    }

    function test_fiveConsecutiveFailuresRecover() {
        wakeAndWait();
        for (let attempt = 0; attempt < 5; ++attempt) {
            pill.inputField.text = "wrong";
            pill.submit();
            compare(controller.phase, GreeterController.Authenticating);
            compare(pill.inputField.text, "");
            tryCompare(controller, "phase", GreeterController.Failure, 1200);
            verify(pill.inputField.activeFocus);
            tryCompare(controller, "phase", GreeterController.Auth, 1200);
        }
        compare(responseSpy.count, 5);
    }

    function test_ctrlEnterPreviewSuccess() {
        wakeAndWait();
        keyClick(Qt.Key_A);
        keyClick(Qt.Key_Return, Qt.ControlModifier);
        compare(controller.phase, GreeterController.Authenticating);
        compare(pill.inputField.text, "");
        compare(pill.heldDots, 1);
        tryCompare(controller, "phase", GreeterController.Success, 1200);
        verify(pill.authenticating);
        compare(pill.message, "");
    }

    function test_escapeFromFocusedInput() {
        wakeAndWait();
        keyClick(Qt.Key_A);
        keyClick(Qt.Key_Escape);
        compare(controller.phase, GreeterController.ReturnToIdle);
        compare(pill.inputField.text, "");
        tryCompare(controller, "phase", GreeterController.Idle, 1200);
    }

    function test_escapeCancelsAuthenticatingWithoutLateFailure() {
        wakeAndWait();
        controller.requestAuthentication("preview-user", "pending");
        compare(controller.phase, GreeterController.Authenticating);
        controller.returnToIdle();
        wait(1000);
        compare(controller.phase, GreeterController.Idle);
        compare(controller.statusMessage, "");
        compare(pill.heldDots, 0);
        verify(!pill.error);
    }

    function test_emptyAndRepeatedSubmit() {
        wakeAndWait();
        pill.submit();
        pill.submit();
        compare(controller.phase, GreeterController.Authenticating);
        compare(responseSpy.count, 1);
        tryCompare(controller, "phase", GreeterController.Failure, 1200);
    }

    function test_mouseWakesFocusesAndSubmits() {
        const button = findChild(pill, "submitButton");
        verify(button !== null);
        // At idle the button only wakes the greeter.
        mouseClick(button, button.width / 2, button.height / 2);
        compare(controller.phase, GreeterController.Wake);
        compare(responseSpy.count, 0);
        tryCompare(controller, "phase", GreeterController.Auth, 1200);

        testCase.forceActiveFocus();
        verify(!pill.inputField.activeFocus);
        mouseClick(pill.inputField, 20, pill.inputField.height / 2);
        verify(pill.inputField.activeFocus);
        keyClick(Qt.Key_A);
        verify(button.opacity > Theme.emptyButtonOpacity);
        mouseClick(button, button.width / 2, button.height / 2);
        compare(controller.phase, GreeterController.Authenticating);
        compare(responseSpy.count, 1);
    }

    function test_longResponseIsCapped() {
        wakeAndWait();
        for (let i = 0; i < 260; ++i)
            keyClick(Qt.Key_X);
        compare(pill.inputField.length, 256);
        compare(pill.inputField.echoMode, TextInput.Password);
    }

    function test_capsLockMessage() {
        wakeAndWait();
        pill.capsLockOn = true;
        compare(pill.message, Strings.capsLockOn);
        verify(!pill.messageIsError);
        Strings.language = "pt-BR";
        compare(pill.message, "Caps Lock ativado");
    }

    function test_visibleResponseForNonSecretPrompt() {
        pill.echoResponse = true;
        compare(pill.inputField.echoMode, TextInput.Normal);
        pill.echoResponse = Qt.binding(() => boundary.echoResponse);
        compare(pill.inputField.echoMode, TextInput.Password);
    }

    function test_userCycleOnlyWhenAllowed() {
        const name = findChild(pill, "nameLabel");
        verify(name !== null);
        compare(name.text, "Ana Lima");
        mouseClick(name, 5, name.height / 2);
        compare(cycleSpy.count, 0);
        pill.canCycleUser = true;
        mouseClick(name, 5, name.height / 2);
        compare(cycleSpy.count, 1);
    }

}
