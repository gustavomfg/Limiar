pragma ComponentBehavior: Bound
import QtQuick
import "theme"

// Top-right controls: keyboard layout, session and power, on the same glass
// as the login pill. Same API as the previous SystemChrome (menu flags,
// dismissMenus, sessionChosen/userChosen/powerActionRequested), so the shells
// and the preview capture keep working.
Item {
    id: root

    property real scaleFactor: 1
    readonly property real s: scaleFactor
    property var controller
    // XKB layout(s) Cage was started with, e.g. "br" or "us,br". Cage offers
    // no way to switch groups from the greeter, so this pill only shows it.
    property string keyboardLayout: ""
    property string desktopSession: ""
    property var sessionOptions: []      // [{ id, name }]
    property int selectedSessionIndex: -1
    property var userOptions: []         // [{ id, displayName }]
    property int selectedUserIndex: -1
    property bool userSelectionEnabled: true
    property bool powerActionsEnabled: false
    property string powerUnavailableText: "Unavailable"
    property bool powerMenuOpen: false
    property bool sessionMenuOpen: false
    property bool userMenuOpen: false    // kept for API compatibility; users cycle on the pill
    signal sessionChosen(int index)
    signal userChosen(int index)
    signal powerActionRequested(string action)

    readonly property alias sessionButton: sessionButton
    readonly property alias powerButton: powerButton
    readonly property bool menuOpen: powerMenuOpen || sessionMenuOpen

    width: row.width
    height: Theme.controlHeight * s

    // Returns true when a menu was open, so Esc/clicks can stop there.
    function dismissMenus() {
        const wasOpen = powerMenuOpen || sessionMenuOpen || userMenuOpen;
        powerMenuOpen = false;
        sessionMenuOpen = false;
        userMenuOpen = false;
        return wasOpen;
    }

    // Two-way: the flags may also be set from outside (preview capture).
    onSessionMenuOpenChanged: sessionMenu.open = sessionMenuOpen
    onPowerMenuOpenChanged: powerMenu.open = powerMenuOpen

    readonly property string sessionLabel: selectedSessionIndex >= 0 && selectedSessionIndex < sessionOptions.length
                                           ? sessionOptions[selectedSessionIndex].name
                                           : desktopSession
    readonly property string layoutLabel: (keyboardLayout.split(",")[0] || "").trim()

    Connections {
        target: root.controller
        function onPhaseChanged() {
            if (root.controller.phase === GreeterController.Success || root.controller.phase === GreeterController.Authenticating)
                root.dismissMenus();
        }
    }

    Row {
        id: row
        spacing: Theme.controlsSpacing * root.s

        // Read-only: shows the layout used to type the password.
        Rectangle {
            visible: root.layoutLabel.length > 0
            height: Theme.controlHeight * root.s
            width: Math.max(height, layoutText.implicitWidth + 2 * Theme.controlPadding * root.s)
            radius: height / 2
            color: Theme.glass
            Accessible.role: Accessible.StaticText
            Accessible.name: Strings.keyboardLayout + ": " + root.keyboardLayout
            UiText {
                id: layoutText
                s: root.s
                anchors.centerIn: parent
                text: root.layoutLabel
            }
        }

        GlassButton {
            id: sessionButton
            s: root.s
            visible: root.sessionLabel.length > 0
            width: sessionRow.width + 2 * Theme.controlPadding * root.s
            menuOpen: root.sessionMenuOpen
            enabled: root.sessionOptions.length > 1
            Accessible.role: Accessible.ButtonMenu
            Accessible.name: Strings.session + ": " + root.sessionLabel
            onActivated: {
                root.powerMenuOpen = false;
                if (root.sessionMenuOpen)
                    sessionMenu.close();
                else
                    sessionMenu.toggle(root.selectedSessionIndex);
            }
            Row {
                id: sessionRow
                anchors.centerIn: parent
                spacing: 8 * root.s
                UiText {
                    s: root.s
                    anchors.verticalCenter: parent.verticalCenter
                    text: root.sessionLabel
                }
                UiIcon {
                    s: root.s
                    visible: sessionButton.enabled
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevron-down"
                    width: 16 * root.s
                    rotation: root.sessionMenuOpen ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: Theme.menuDuration; easing.type: Easing.OutCubic } }
                }
            }
        }

        GlassButton {
            id: powerButton
            s: root.s
            width: height
            menuOpen: root.powerMenuOpen
            Accessible.role: Accessible.ButtonMenu
            Accessible.name: Strings.power
            onActivated: {
                root.sessionMenuOpen = false;
                if (root.powerMenuOpen)
                    powerMenu.close();
                else
                    powerMenu.toggle(0);
            }
            UiIcon {
                s: root.s
                anchors.centerIn: parent
                name: "power"
            }
        }
    }

    GlassMenu {
        id: sessionMenu
        s: root.s
        opener: sessionButton
        anchors.top: row.bottom
        anchors.topMargin: 10 * root.s
        anchors.right: row.right
        onOpenChanged: root.sessionMenuOpen = open
        entries: root.sessionOptions.map((option, i) => ({ text: option.name, checked: i === root.selectedSessionIndex }))
        onChosen: index => {
            root.sessionChosen(index);
            close();
        }
    }

    GlassMenu {
        id: powerMenu
        s: root.s
        opener: powerButton
        anchors.top: row.bottom
        anchors.topMargin: 10 * root.s
        anchors.right: row.right
        width: 220 * root.s
        onOpenChanged: root.powerMenuOpen = open
        caption: root.powerActionsEnabled ? "" : root.powerUnavailableText
        readonly property var actions: [
            { text: Strings.sleep, icon: "moon", action: "suspend", enabled: root.powerActionsEnabled },
            { text: Strings.restart, icon: "restart", action: "reboot", enabled: root.powerActionsEnabled },
            { text: Strings.shutDown, icon: "power-soft", action: "poweroff", enabled: root.powerActionsEnabled }
        ]
        entries: actions
        onChosen: index => {
            if (!root.powerActionsEnabled)
                return;
            const action = actions[index].action;
            close();
            root.powerActionRequested(action);
        }
    }
}
