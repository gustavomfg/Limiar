import QtQuick

Item {
    visible: false

    readonly property string userId: "limiar-fixture"
    readonly property string displayName: "Limiar User"
    readonly property string hostname: "Limiar · isolated"
    readonly property string sessionId: "hyprland-mock"
    readonly property string desktopSession: "Hyprland · mock"
    readonly property var availableSessions: ["hyprland-mock", "plasma-mock"]
    readonly property bool canPowerOff: false
    readonly property bool canReboot: false
}
