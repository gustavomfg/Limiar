// UMBRA handoff: pinta o wallpaper nítido no primeiro instante do Hyprland,
// o mesmo frame em que o greeter terminou. Fica na camada "background"; o
// Caelestia abre o próprio wallpaper por cima e este processo sai sozinho.
import QtQuick
import Quickshell
import Quickshell.Wayland

ShellRoot {
    id: shell

    // Mesmo arquivo que o greeter mostrou; fora da sessão do SDDM, o do Caelestia.
    readonly property string wallpaper: {
        var env = Quickshell.env("UMBRA_HANDOFF_WALLPAPER")
        return env && env.length > 0 ? env : "/var/lib/umbra/current"
    }

    Variants {
        model: Quickshell.screens
        PanelWindow {
            required property var modelData
            screen: modelData
            WlrLayershell.layer: WlrLayer.Background
            WlrLayershell.namespace: "umbra-handoff"
            exclusionMode: ExclusionMode.Ignore
            anchors { top: true; bottom: true; left: true; right: true }
            color: "transparent"

            Image {
                anchors.fill: parent
                source: "file://" + shell.wallpaper
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: parent.width
                asynchronous: false
                cache: false
            }
        }
    }

    // O Caelestia já cobriu a tela bem antes disso.
    Timer {
        interval: 10000
        running: true
        onTriggered: Qt.quit()
    }
}
