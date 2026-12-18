import QtQuick

Item {
    visible: false

    readonly property string userId: "umbra-fixture"
    readonly property string displayName: "Nocturne User"
    readonly property string hostname: "Nocturne · isolated"
    readonly property string sessionId: "hyprland-mock"
    readonly property string desktopSession: "Hyprland · mock"
    readonly property var availableSessions: ["hyprland-mock", "plasma-mock"]
    readonly property bool canPowerOff: false
    readonly property bool canReboot: false
}
