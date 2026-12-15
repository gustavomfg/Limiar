import QtQuick
import ".."

// A ponte para o desktop: a transição que leva o greeter até o wallpaper
// nítido, o mesmo que o Hyprland pinta no primeiro frame.
//
//   1. pílula, data e controles somem (fade + descem 14 px, 300 ms);
//   2. o relógio cresce ~2.4x (1.3 s, cubic-bezier(.7,0,.2,1)) enquanto o
//      véu borrado some (900 ms, a partir de 350 ms);
//   3. `arrived` dispara: só então o Main chama sddm.login().
//
// Se a senha estiver errada, `revert()` traz tudo de volta e emite `returned`.
Item {
    id: bar

    required property Item target   // precisa de uiOpacity, uiShift, clockScale, veilAmount
    readonly property bool running: forward.running || back.running

    signal arrived()
    signal returned()

    function play() { back.stop(); forward.start() }
    function revert() { forward.stop(); back.start() }

    ParallelAnimation {
        id: forward
        NumberAnimation {
            target: bar.target; property: "uiOpacity"; to: 0
            duration: Theme.exitDuration; easing.type: Theme.exitEasing
        }
        NumberAnimation {
            target: bar.target; property: "uiShift"; to: Theme.exitShift
            duration: Theme.exitDuration; easing.type: Theme.exitEasing
        }
        NumberAnimation {
            target: bar.target; property: "clockScale"; to: Theme.zoomScale
            duration: Theme.zoomDuration
            easing.type: Easing.BezierSpline; easing.bezierCurve: Theme.zoomCurve
        }
        SequentialAnimation {
            PauseAnimation { duration: Theme.veilDelay }
            NumberAnimation {
                target: bar.target; property: "veilAmount"; to: 0
                duration: Theme.veilDuration; easing.type: Theme.veilEasing
            }
        }
        onFinished: bar.arrived()
    }

    ParallelAnimation {
        id: back
        NumberAnimation { target: bar.target; property: "clockScale"; to: 1; duration: Theme.revertDuration; easing.type: Theme.revertEasing }
        NumberAnimation { target: bar.target; property: "veilAmount"; to: 1; duration: Theme.revertDuration * 0.7; easing.type: Theme.revertEasing }
        SequentialAnimation {
            PauseAnimation { duration: Theme.revertDuration * 0.4 }
            ParallelAnimation {
                NumberAnimation { target: bar.target; property: "uiOpacity"; to: 1; duration: Theme.exitDuration; easing.type: Theme.revertEasing }
                NumberAnimation { target: bar.target; property: "uiShift"; to: 0; duration: Theme.exitDuration; easing.type: Theme.revertEasing }
            }
        }
        onFinished: bar.returned()
    }
}
