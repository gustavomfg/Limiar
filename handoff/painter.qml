// Limiar handoff: o wallpaper nítido na camada background, nos primeiros
// segundos do Hyprland. O Caelestia abre o próprio wallpaper por cima
// (camada mais nova) e este processo sai sozinho.
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: shell
    readonly property string wallpaper: Quickshell.env("LIMIAR_HANDOFF_WALLPAPER") || ""

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "limiar-handoff"
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"

            Image {
                anchors.fill: parent
                source: shell.wallpaper.length > 0 ? "file://" + shell.wallpaper : ""
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: parent.width
                asynchronous: false
                cache: false
            }
        }
    }

    Timer {
        interval: 10000
        running: true
        onTriggered: Qt.quit()
    }
}
