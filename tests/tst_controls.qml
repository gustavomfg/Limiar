import QtQuick
import QtTest
import "../components"
import "../components/theme"

// Top controls (layout, session, power), the glass menus, the copy and the
// clock scene's fallback.
TestCase {
    id: testCase

    name: "LimiarControls"
    when: windowShown
    visible: true
    width: 1280
    height: 720

    GreeterController {
        id: controller
    }

    TopControls {
        id: controls
        x: testCase.width - width - 40
        y: 40
        controller: controller
        keyboardLayout: "br,us"
        sessionOptions: [
            { id: "hyprland", name: "Hyprland" },
            { id: "plasma", name: "Plasma (Wayland)" }
        ]
        selectedSessionIndex: 0
        powerActionsEnabled: false
        powerUnavailableText: "Unavailable"
        onSessionChosen: index => selectedSessionIndex = index
    }

    ClockWindowScene {
        id: scene
        width: 320
        height: 180
        visible: false
        wallpaperUrl: ""
    }

    SignalSpy {
        id: sessionSpy
        target: controls
        signalName: "sessionChosen"
    }

    SignalSpy {
        id: powerSpy
        target: controls
        signalName: "powerActionRequested"
    }

    function init() {
        Strings.language = "en";
        controls.powerActionsEnabled = false;
        controls.selectedSessionIndex = 0;
    }

    function cleanup() {
        controls.dismissMenus();
        tryCompare(controls, "menuOpen", false);
        sessionSpy.clear();
        powerSpy.clear();
    }

    function test_labels() {
        compare(controls.layoutLabel, "br");
        compare(controls.sessionLabel, "Hyprland");
        controls.selectedSessionIndex = -1;
        controls.desktopSession = "Fallback";
        compare(controls.sessionLabel, "Fallback");
    }

    function test_sessionMenuByMouse() {
        const button = controls.sessionButton;
        mouseClick(button, button.width / 2, button.height / 2);
        verify(controls.sessionMenuOpen);
        verify(!controls.powerMenuOpen);
        // The menu takes focus; Down then Enter picks the second entry.
        keyClick(Qt.Key_Down);
        keyClick(Qt.Key_Return);
        compare(sessionSpy.count, 1);
        compare(sessionSpy.signalArguments[0][0], 1);
        compare(controls.sessionLabel, "Plasma (Wayland)");
        verify(!controls.sessionMenuOpen);
        verify(button.activeFocus);
    }

    function test_homeEndAndWrap() {
        controls.powerActionsEnabled = true;
        mouseClick(controls.powerButton, 10, 10);
        keyClick(Qt.Key_End);
        keyClick(Qt.Key_Return);
        compare(powerSpy.signalArguments[0][0], "poweroff");
        mouseClick(controls.powerButton, 10, 10);
        keyClick(Qt.Key_End);
        keyClick(Qt.Key_Home);
        keyClick(Qt.Key_Up);      // wraps to the last entry
        keyClick(Qt.Key_Space);
        compare(powerSpy.signalArguments[1][0], "poweroff");
        mouseClick(controls.powerButton, 10, 10);
        keyClick(Qt.Key_End);
        keyClick(Qt.Key_Home);
        keyClick(Qt.Key_Enter);
        compare(powerSpy.signalArguments[2][0], "suspend");
    }

    function test_tabClosesMenu() {
        mouseClick(controls.sessionButton, 10, 10);
        verify(controls.sessionMenuOpen);
        keyClick(Qt.Key_Tab);
        verify(!controls.sessionMenuOpen);
    }

    function test_escapeClosesMenuAndRestoresFocus() {
        const button = controls.sessionButton;
        mouseClick(button, button.width / 2, button.height / 2);
        verify(controls.sessionMenuOpen);
        keyClick(Qt.Key_Escape);
        verify(!controls.sessionMenuOpen);
        verify(button.activeFocus);
        compare(sessionSpy.count, 0);
    }

    function test_onlyOneMenuAtATime() {
        mouseClick(controls.sessionButton, 10, 10);
        verify(controls.sessionMenuOpen);
        mouseClick(controls.powerButton, 10, 10);
        verify(controls.powerMenuOpen);
        verify(!controls.sessionMenuOpen);
        verify(controls.dismissMenus());
        verify(!controls.dismissMenus());
    }

    function test_powerDisabledDoesNothing() {
        mouseClick(controls.powerButton, 10, 10);
        verify(controls.powerMenuOpen);
        keyClick(Qt.Key_Return);
        compare(powerSpy.count, 0);
        verify(controls.powerMenuOpen);
    }

    function test_powerEnabledEmitsAction() {
        controls.powerActionsEnabled = true;
        mouseClick(controls.powerButton, 10, 10);
        keyClick(Qt.Key_Down);
        keyClick(Qt.Key_Return);
        compare(powerSpy.count, 1);
        compare(powerSpy.signalArguments[0][0], "reboot");
        verify(!controls.powerMenuOpen);
    }

    function test_menusCloseWhenAuthenticating() {
        mouseClick(controls.sessionButton, 10, 10);
        verify(controls.sessionMenuOpen);
        controller.wake();
        tryCompare(controller, "phase", GreeterController.Auth, 1200);
        controller.presentPrompt("Password:", true, false);
        controller.requestAuthentication("u", "x");
        compare(controller.phase, GreeterController.Authenticating);
        verify(!controls.sessionMenuOpen);
        controller.returnToIdle();
        tryCompare(controller, "phase", GreeterController.Idle, 1200);
    }

    function test_singleSessionIsNotAMenu() {
        controls.sessionOptions = [{ id: "hyprland", name: "Hyprland" }];
        verify(!controls.sessionButton.enabled);
        controls.sessionOptions = [
            { id: "hyprland", name: "Hyprland" },
            { id: "plasma", name: "Plasma (Wayland)" }
        ];
        verify(controls.sessionButton.enabled);
    }

    function test_fieldPlaceholder() {
        compare(Strings.fieldPlaceholder(""), "Password");
        compare(Strings.fieldPlaceholder("Password: "), "Password");
        compare(Strings.fieldPlaceholder("Enter your password"), "Password");
        compare(Strings.fieldPlaceholder("Verification code:"), "Verification code");
        Strings.language = "pt-BR";
        compare(Strings.fieldPlaceholder("Senha:"), "Senha");
        compare(Strings.fieldPlaceholder("Password:"), "Senha");
    }

    function test_dateFollowsLanguage() {
        const day = new Date(2026, 11, 15);
        compare(Strings.date(day), "Tuesday, 15 December");
        Strings.language = "pt-BR";
        compare(Strings.date(day), "Terça-feira, 15 de dezembro");
        compare(Strings.power, "Energia");
    }

    function test_sceneFallsBackWithoutWallpaper() {
        verify(!scene.hasWallpaper);
        compare(scene.baselineY, Theme.clockBaseline);
        scene.s = 2;
        compare(scene.baselineY, Theme.clockBaseline * 2);
        scene.s = 1;
    }

    function luminance(c) {
        const f = v => v <= 0.04045 ? v / 12.92 : Math.pow((v + 0.055) / 1.055, 2.4);
        return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
    }

    function test_accentFollowsTheme() {
        verify(Qt.colorEqual(Theme.accent, "#ffc9b5"));
        verify(Qt.colorEqual(Theme.accentInk, "#3a1d14"));
        Theme.themeAccent = "c2c1ff";
        verify(Theme.themed);
        fuzzyCompare(Theme.accent, "#c2c1ff", 2);
        // Any hue stays readable: ink on the accent, accent on the glass.
        for (const hex of ["0000ff", "000000", "ffffff", "ff0000", "00ff00", "763940", "#808080"]) {
            Theme.themeAccent = hex;
            const accent = luminance(Theme.accent);
            verify((accent + 0.05) / (luminance(Theme.accentInk) + 0.05) >= 4.5, "ink on " + hex);
            verify((accent + 0.05) / (0.068 + 0.05) >= 3, "glass under " + hex);
        }
        for (const bad of ["", "red", "12345", "c2c1ff0"]) {
            Theme.themeAccent = bad;
            verify(Qt.colorEqual(Theme.accent, "#ffc9b5"));
        }
        Theme.themeAccent = "";
    }
}
