pragma Singleton
import QtQuick

// Design tokens of the "relógio janela" design. Components read colours,
// families, sizes, durations and curves from here instead of repeating
// literals. Sizes are px for a 1080-line screen; components multiply by
// their scale factor.
QtObject {
    // ---------- colour ----------
    readonly property color accent: "#ffc9b5"
    // "onAccent" in the palette: QML treats on<Prop> names as signal handlers.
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
    readonly property color selectedText: "#fbf6ff"
    readonly property color black: "#000000"
    // Fallback when no wallpaper is readable: a pastel gradient.
    readonly property color pastelA: "#f6cfdc"
    readonly property color pastelB: "#d6c6f4"
    readonly property color pastelC: "#b8d4f2"

    // Previous design; still read by components that are no longer on screen
    // (AuthPanel, SystemChrome, ClockDisplay, IconButton, CosmicScene).
    readonly property color secondary: "#cfc3e3"
    readonly property color quiet: "#a99dbf"
    readonly property color lilac: "#ffb4ab"
    readonly property color purple: "#ffc9b5"
    readonly property color graphite: "#1d1733"
    readonly property color menuActive: "#2b2347"
    readonly property color outline: "#4a4166"
    readonly property color surfaceEdge: "#3a3256"

    // ---------- type ----------
    readonly property FontLoader displayFont: FontLoader { source: "../../assets/fonts/BricolageGrotesque-ExtraBold.ttf" }
    readonly property FontLoader textFont: FontLoader { source: "../../assets/fonts/BricolageGrotesque-Medium.ttf" }
    readonly property string displayFamily: displayFont.status === FontLoader.Ready ? displayFont.font.family : "sans-serif"
    readonly property string textFamily: textFont.status === FontLoader.Ready ? textFont.font.family : "sans-serif"
    readonly property int displayWeight: Font.ExtraBold   // 800
    readonly property int textWeight: Font.Medium          // 500
    readonly property string sans: textFamily
    readonly property string display: displayFamily
    readonly property string mono: "Adwaita Mono"

    // ---------- layout (1080p base) ----------
    readonly property real marginLeft: 120
    readonly property real clockSize: 330
    readonly property real clockTracking: -10
    readonly property real clockBaseline: 770
    readonly property real dateSize: 26
    readonly property real dateGap: 30
    readonly property real pillGap: 26
    readonly property real nameSize: 18
    readonly property real fieldSize: 18
    readonly property real messageSize: 16
    readonly property real controlTextSize: 16
    readonly property real menuTextSize: 16
    readonly property real avatarInitialSize: 21

    // ---------- shapes ----------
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
    readonly property int blurSourceWidth: 480   // reduced wallpaper used only for the blur
    readonly property real blur: 1.0
    readonly property int blurMax: 64            // ~30 px on screen
    readonly property real grainOpacity: 0.06    // dither against banding on 16-bit surfaces

    // ---------- durations (ms) ----------
    readonly property int hoverDuration: 140
    readonly property int menuDuration: 160
    readonly property int exitDuration: 300
    readonly property real exitShift: 14
    readonly property int zoomDuration: 1300
    readonly property real zoomScale: 2.4
    readonly property int veilDelay: 350
    readonly property int veilDuration: 900
    readonly property int shakeDuration: 450
    readonly property int powerFadeDuration: 950

    // ---------- curves ----------
    // cubic-bezier(.7, 0, .2, 1) as an Easing.BezierSpline
    readonly property var zoomCurve: [0.7, 0.0, 0.2, 1.0, 1.0, 1.0]
    readonly property int exitEasing: Easing.OutCubic
    readonly property int veilEasing: Easing.InOutSine
}
