import QtQuick
import ".."

// Os números do relógio. Não são desenhados na tela: o Main usa este item
// como máscara invertida do véu, então cada dígito vira uma janela para o
// wallpaper nítido.
Item {
    id: clock

    property real s: 1
    property real zoom: 1
    property date now: new Date()

    // Linha de base do texto, em coordenadas do item (para posicionar a data).
    readonly property real baselineY: Theme.clockBaseline * s
    readonly property real textLeft: digits.x

    Text {
        id: digits
        x: Theme.marginLeft * clock.s
        y: clock.baselineY - baselineOffset
        text: Qt.formatTime(clock.now, "HH:mm")
        color: "white"
        font.family: Theme.displayFamily
        font.weight: Theme.displayWeight
        font.pixelSize: Theme.clockSize * clock.s
        font.letterSpacing: Theme.clockTracking * clock.s
        renderType: Text.CurveRendering

        // Escala a partir do centro dos dígitos (meia altura das versais).
        transform: Scale {
            origin.x: digits.contentWidth / 2
            origin.y: digits.baselineOffset - Theme.clockSize * clock.s * 0.36
            xScale: clock.zoom
            yScale: clock.zoom
        }
    }

    // Atualiza na virada de cada minuto, não a cada segundo.
    Timer {
        id: tick
        running: true
        repeat: false
        interval: 1000
        onTriggered: {
            clock.now = new Date()
            interval = (60 - clock.now.getSeconds()) * 1000 - clock.now.getMilliseconds() + 50
            start()
        }
        Component.onCompleted: {
            interval = (60 - clock.now.getSeconds()) * 1000 - clock.now.getMilliseconds() + 50
        }
    }
}
