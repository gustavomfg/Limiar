pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "greeter-model.js" as Model
import "theme"

// "Relógio janela": the wallpaper, blurred and darkened, fills the screen;
// only the clock digits show it sharp. Date, login pill and controls float
// on the glass, with no card.
//
// On SUCCESS: pill, date and controls fade and sink 14 px (300 ms); the clock
// grows 2.4x (1.3 s, cubic-bezier(.7,0,.2,1)) while the blurred veil fades
// (900 ms from 350 ms). The screen is then the sharp wallpaper, and that is
// the opaque frame the launch gate holds (`blackHold`) before greetd starts
// the session. Hyprland's first frame paints the same wallpaper.
FloatingWindow {
    id: window
    property string preferredOutput: Quickshell.env("LIMIAR_OUTPUT") || ""
    readonly property var primaryScreen: Model.selectScreen(Quickshell.screens, preferredOutput)
    onPrimaryScreenChanged: {
        if (primaryScreen)
            console.info("limiar-display: " + primaryScreen.name + " outputs=" + Quickshell.screens.length
                         + " scale=" + primaryScreen.devicePixelRatio);
    }
    property bool windowedPreview: false
    property int requestedWidth: 1280
    property int requestedHeight: 720
    property string captureDir: ""
    property bool debugMode: false
    property string username: "user"
    property string loginUser: username
    property string promptText: "Enter your password"
    property bool responseRequired: false
    property bool echoResponse: false
    // Provides desktopSession, the session label when no catalog is given.
    property var statusModel: null
    property bool previewShortcutsEnabled: false
    // Keyboard state from KeyboardStatus (shell-level, reads sysfs).
    property bool capsLockOn: false
    property string keyboardLayout: ""
    property string powerUnavailableText: "Unavailable"
    property string windowTitle: "Limiar"
    property var sessionOptions: []
    property int selectedSessionIndex: -1
    property var userOptions: []
    property int selectedUserIndex: -1
    property bool powerActionsEnabled: false
    // Administrative notice (no sessions, no users, launch module missing).
    property string noticeText: ""
    // Wallpaper file (absolute path). Empty or unreadable: pastel gradient.
    property string wallpaper: ""
    // AccountsService avatar of the selected user; missing: the initial.
    property string avatarDirectory: "/var/lib/AccountsService/icons"
    signal sessionChosen(int index)
    signal userChosen(int index)
    signal powerActionRequested(string action)

    // Restart / shut down fade the interface before the action runs.
    property real powerProgress: 0
    property string pendingPowerAction: ""
    readonly property bool powerTransitionActive: powerTransition.running || powerProgress > 0
    // `preview` plays the motion without the action being allowed (captures).
    function beginPowerTransition(action, preview) {
        if (action === "suspend") {
            // Suspend returns to this screen; no fade.
            powerActionRequested(action);
            return;
        }
        if (powerTransitionActive || (!powerActionsEnabled && !preview))
            return;
        topControls.dismissMenus();
        pendingPowerAction = action;
        powerTransition.restart();
    }
    NumberAnimation {
        id: powerTransition
        target: window
        property: "powerProgress"
        from: 0
        to: 1
        duration: Theme.powerFadeDuration
        easing.type: Easing.InOutCubic
        onFinished: {
            window.powerActionRequested(window.pendingPowerAction);
            powerRecovery.restart();
        }
    }
    // If the machine is still here (action refused or failed), come back.
    Timer {
        id: powerRecovery
        interval: 8000
        onTriggered: powerReturn.restart()
    }
    NumberAnimation {
        id: powerReturn
        target: window
        property: "powerProgress"
        to: 0
        duration: 460
        easing.type: Easing.InOutCubic
    }

    readonly property alias controller: greeterController
    readonly property alias captureTarget: canvas
    readonly property alias authPanel: loginPill
    readonly property alias chrome: topControls
    // The QQuickWindow behind this Quickshell window; the launch gate attaches
    // presentation feedback to its wl_surface.
    readonly property var presentationWindow: canvas.Window.window
    readonly property bool blackHeld: blackHold.visible
    implicitWidth: windowedPreview ? requestedWidth : (primaryScreen ? primaryScreen.width : 1920)
    implicitHeight: windowedPreview ? requestedHeight : (primaryScreen ? primaryScreen.height : 1080)
    screen: primaryScreen
    fullscreen: !windowedPreview
    color: Theme.black
    title: window.windowTitle
    // Skips the clock zoom; the veil still fades into the wallpaper.
    property bool reducedMotion: false

    readonly property string wallpaperUrl: wallpaper.length > 0 ? (wallpaper.indexOf("://") > 0 ? wallpaper : "file://" + wallpaper) : ""

    // ---------- exit transition (SUCCESS) ----------
    property real exitUi: 1          // pill, date, controls
    property real exitShift: 0
    property real clockZoom: 1
    property real veilAmount: 1
    property bool exitDone: false
    readonly property real uiPresence: exitUi * (1 - powerProgress)

    function resetExit() {
        exitTimeline.stop();
        exitUi = 1;
        exitShift = 0;
        clockZoom = 1;
        veilAmount = 1;
        exitDone = false;
    }
    ParallelAnimation {
        id: exitTimeline
        NumberAnimation {
            target: window; property: "exitUi"; to: 0
            duration: Theme.exitDuration; easing.type: Theme.exitEasing
        }
        NumberAnimation {
            target: window; property: "exitShift"; to: Theme.exitShift
            duration: Theme.exitDuration; easing.type: Theme.exitEasing
        }
        NumberAnimation {
            target: window; property: "clockZoom"; to: window.reducedMotion ? 1 : Theme.zoomScale
            duration: window.reducedMotion ? 1 : Theme.zoomDuration
            easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.zoomCurve
        }
        SequentialAnimation {
            PauseAnimation { duration: window.reducedMotion ? 0 : Theme.veilDelay }
            NumberAnimation {
                target: window; property: "veilAmount"; to: 0
                duration: window.reducedMotion ? 400 : Theme.veilDuration
                easing.type: Theme.veilEasing
            }
        }
        onFinished: window.exitDone = true
    }

    GreeterController {
        id: greeterController
    }


    Item {
        id: canvas
        layer.enabled: window.captureDir.length > 0
        width: window.captureDir ? window.requestedWidth : parent.width
        height: window.captureDir ? window.requestedHeight : parent.height
        focus: true
        readonly property real s: Math.max(.5, height / 1080)
        Component.onCompleted: forceActiveFocus()
        Keys.onPressed: event => {
            if (window.powerTransitionActive) {
                event.accepted = true;
                return;
            }
            if (window.previewShortcutsEnabled && event.key === Qt.Key_Q && (event.modifiers & Qt.ControlModifier)) {
                Qt.quit();
                event.accepted = true;
                return;
            }
            if (event.key === Qt.Key_Escape) {
                if (!topControls.dismissMenus() && !greeterController.isIdle)
                    greeterController.returnToIdle();
                event.accepted = true;
                return;
            }
            if (greeterController.isIdle && event.key !== Qt.Key_Tab && event.key !== Qt.Key_Backtab) {
                const commandModifier = event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier);
                // Space only wakes; other printable keys start the response.
                const initialText = Model.wakeSeedText(event.text, commandModifier !== 0);
                loginPill.wakeWithInitialText(initialText);
                event.accepted = true;
            }
        }

        ClockWindowScene {
            id: scene
            anchors.fill: parent
            s: canvas.s
            wallpaperUrl: window.wallpaperUrl
            zoom: window.clockZoom
            veilAmount: window.veilAmount
        }

        MouseArea {
            anchors.fill: parent
            onClicked: {
                if (!topControls.dismissMenus() && greeterController.isIdle)
                    greeterController.wake();
                else if (greeterController.acceptsKeyboardInput)
                    loginPill.focusInput();
            }
        }

        Item {
            id: ui
            anchors.fill: parent
            opacity: window.uiPresence
            visible: opacity > .001
            transform: Translate { y: window.exitShift * canvas.s }

            TextShade {
                target: dateLabel
                s: canvas.s
            }

            Text {
                id: dateLabel
                x: Theme.marginLeft * canvas.s
                y: scene.baselineY + Theme.dateGap * canvas.s
                text: Strings.date(scene.now)
                color: Theme.textSoft
                font.family: Theme.textFamily
                font.weight: Theme.textWeight
                font.pixelSize: Theme.dateSize * canvas.s
            }

            LoginPill {
                id: loginPill
                x: Theme.marginLeft * canvas.s
                y: dateLabel.y + dateLabel.height + Theme.pillGap * canvas.s
                controller: greeterController
                username: window.username
                loginUser: window.loginUser
                avatar: window.loginUser.length > 0 && window.avatarDirectory.length > 0 ? window.avatarDirectory + "/" + window.loginUser : ""
                // Changing users cancels a parked prompt; only from idle.
                canCycleUser: window.userOptions.length > 1 && greeterController.isIdle
                onUserCycleRequested: window.userChosen((window.selectedUserIndex + 1) % window.userOptions.length)
                promptText: window.promptText
                responseRequired: window.responseRequired
                echoResponse: window.echoResponse
                scaleFactor: canvas.s
                capsLockOn: window.capsLockOn
                reducedMotion: window.reducedMotion
                previewShortcutsEnabled: window.previewShortcutsEnabled
            }

            TopControls {
                id: topControls
                anchors.top: parent.top
                anchors.topMargin: Theme.controlsTop * canvas.s
                anchors.right: parent.right
                anchors.rightMargin: Theme.controlsRight * canvas.s
                scaleFactor: canvas.s
                controller: greeterController
                keyboardLayout: window.keyboardLayout
                desktopSession: window.statusModel ? window.statusModel.desktopSession : ""
                sessionOptions: window.sessionOptions
                selectedSessionIndex: window.selectedSessionIndex
                userOptions: window.userOptions
                selectedUserIndex: window.selectedUserIndex
                userSelectionEnabled: greeterController.isIdle
                powerActionsEnabled: window.powerActionsEnabled
                powerUnavailableText: window.powerUnavailableText
                onSessionChosen: index => window.sessionChosen(index)
                onUserChosen: index => window.userChosen(index)
                onPowerActionRequested: action => window.beginPowerTransition(action, false)
                enabled: greeterController.phase !== GreeterController.Success
            }

            TextShade {
                target: noticeLabel
                s: canvas.s
            }

            Text {
                id: noticeLabel
                objectName: "noticeText"
                visible: window.noticeText.length > 0
                x: Theme.marginLeft * canvas.s
                width: canvas.width - 2 * Theme.marginLeft * canvas.s
                y: canvas.height - height - 40 * canvas.s
                wrapMode: Text.WordWrap
                textFormat: Text.PlainText
                text: window.noticeText
                color: Theme.errorText
                font.family: Theme.textFamily
                font.pixelSize: Theme.messageSize * canvas.s
            }
        }

        MouseArea {
            // Swallow pointer input while the power fade plays.
            anchors.fill: parent
            z: 999
            visible: window.powerTransitionActive
            acceptedButtons: Qt.AllButtons
            hoverEnabled: true
        }

        Item {
            id: blackHold
            // Immutable opaque final scene after SUCCESS: the sharp wallpaper
            // the transition ended on (or the pastel fallback). Nothing from
            // earlier frames can show through while the launch gate runs.
            anchors.fill: parent
            z: 1000
            visible: greeterController.successComplete && window.exitDone
            Rectangle {
                anchors.fill: parent
                color: Theme.black
            }
            Rectangle {
                anchors.fill: parent
                visible: holdImage.status !== Image.Ready
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0.0; color: Theme.pastelA }
                    GradientStop { position: 0.55; color: Theme.pastelB }
                    GradientStop { position: 1.0; color: Theme.pastelC }
                }
            }
            Image {
                id: holdImage
                anchors.fill: parent
                source: window.wallpaperUrl
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: canvas.width
                asynchronous: false
            }
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                hoverEnabled: true
                cursorShape: Qt.BlankCursor
            }
        }

        Text {
            visible: window.debugMode
            x: 16
            y: parent.height - 16
            z: 1001
            text: "PREVIEW  ·  " + canvas.width + " × " + canvas.height + "  ·  phase " + greeterController.phase
            color: Theme.placeholder
            font.family: Theme.mono
            font.pixelSize: 10
        }
    }

    Connections {
        target: greeterController
        function onFocusInputRequested() {
            loginPill.focusInput();
        }
        function onClearInputRequested() {
            loginPill.clearInput();
        }
        function onPhaseChanged() {
            const phase = greeterController.phase;
            if (phase === GreeterController.Success) {
                if (!exitTimeline.running && !window.exitDone)
                    exitTimeline.restart();
            } else {
                window.resetExit();
            }
            if (phase === GreeterController.Authenticating || phase === GreeterController.Success || phase === GreeterController.Idle)
                canvas.forceActiveFocus();
            else if (phase === GreeterController.Failure)
                loginPill.focusInput();
        }
    }
}
