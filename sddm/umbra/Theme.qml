pragma Singleton
import QtQuick

// Todos os tokens do tema "relógio janela".
// Medidas em px para uma tela de 1080 linhas; os componentes multiplicam por `s`.
QtObject {
    // ---------- cores ----------
    readonly property color accent: "#ffc9b5"
    // "onAccent" da paleta: em QML "on<Prop>" é handler de sinal, por isso accentInk.
    readonly property color accentInk: "#3a1d14"
    readonly property color glass: Qt.rgba(29 / 255, 23 / 255, 51 / 255, 0.62)
    readonly property color glassHover: Qt.rgba(62 / 255, 52 / 255, 96 / 255, 0.72)
    readonly property color veil: "#1d1733"
    readonly property real veilOpacity: 0.60
    readonly property color text: "#fbf6ff"
    readonly property color textSoft: "#f3ecff"
    readonly property color placeholder: "#cfc3e3"
    readonly property color divider: Qt.rgba(251 / 255, 246 / 255, 255 / 255, 0.20)
    readonly property color error: "#ffb4ab"
    readonly property color errorText: "#ffd8d2"
    readonly property color selection: Qt.rgba(255 / 255, 201 / 255, 181 / 255, 0.35)

    // Fallback quando não há wallpaper: gradiente pastel.
    readonly property color pastelA: "#f6cfdc"
    readonly property color pastelB: "#d6c6f4"
    readonly property color pastelC: "#b8d4f2"

    // ---------- fontes ----------
    readonly property FontLoader displayFont: FontLoader { source: "fonts/BricolageGrotesque-ExtraBold.ttf" }
    readonly property FontLoader textFont: FontLoader { source: "fonts/BricolageGrotesque-Medium.ttf" }
    readonly property string displayFamily: displayFont.status === FontLoader.Ready ? displayFont.font.family : "sans-serif"
    readonly property string textFamily: textFont.status === FontLoader.Ready ? textFont.font.family : "sans-serif"
    readonly property int displayWeight: Font.ExtraBold   // 800
    readonly property int textWeight: Font.Medium          // 500

    // ---------- tipografia e layout (base 1080p) ----------
    readonly property real marginLeft: 120
    readonly property real clockSize: 330
    readonly property real clockTracking: -10
    readonly property real clockBaseline: 770
    readonly property real dateSize: 26
    readonly property real dateGap: 30          // linha de base do relógio -> topo da data
    readonly property real pillGap: 26          // data -> pílula
    readonly property real nameSize: 18
    readonly property real avatarInitialSize: 21
    readonly property real fieldSize: 18
    readonly property real messageSize: 16
    readonly property real controlTextSize: 16
    readonly property real menuTextSize: 16

    // ---------- formas ----------
    readonly property real pillWidth: 560
    readonly property real pillHeight: 68
    readonly property real pillRadius: 34
    readonly property real pillInset: 10
    readonly property real avatarSize: 48
    readonly property real buttonSize: 48
    readonly property real controlHeight: 48
    readonly property real controlPadding: 18
    readonly property real controlsTop: 44
    readonly property real controlsRight: 56
    readonly property real controlsSpacing: 10
    readonly property real menuRadius: 22
    readonly property real menuItemHeight: 44
    readonly property real menuWidth: 240
    readonly property real iconSize: 20
    readonly property real ringWidth: 2
    readonly property real emptyButtonOpacity: 0.55

    // ---------- blur ----------
    readonly property int blurSourceWidth: 480   // wallpaper reduzido usado só no blur
    readonly property real blur: 1.0
    readonly property int blurMax: 64            // ~30 px na tela
    readonly property real grainOpacity: 0.06    // dithering do véu

    // ---------- durações (ms) ----------
    readonly property int hoverDuration: 140
    readonly property int menuDuration: 160
    readonly property int exitDuration: 300
    readonly property real exitShift: 14
    readonly property int zoomDuration: 1300
    readonly property real zoomScale: 2.4
    readonly property int veilDelay: 350
    readonly property int veilDuration: 900
    readonly property int revertDuration: 500
    readonly property int shakeDuration: 450

    // ---------- curvas ----------
    // cubic-bezier(.7, 0, .2, 1) no formato do Easing.BezierSpline
    readonly property var zoomCurve: [0.7, 0.0, 0.2, 1.0, 1.0, 1.0]
    readonly property int exitEasing: Easing.OutCubic
    readonly property int veilEasing: Easing.InOutSine
    readonly property int revertEasing: Easing.OutCubic
}
