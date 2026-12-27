import QtQuick
import QtQuick.Effects
import "theme"

// "Relógio janela": the whole screen is the wallpaper, blurred and darkened;
// only the clock digits are a window onto the sharp wallpaper.
//
//   layer 1  sharp wallpaper
//   layer 2  the same wallpaper blurred + veil, rendered once into a layer
//   mask     the clock, inverted: where there is a digit, layer 1 shows
//
// The blur is computed once on a reduced copy; during the exit transition
// only the masking pass re-runs (the clock scales, the veil fades).
Item {
    id: scene

    property real s: 1
    property string wallpaperUrl: ""
    property real zoom: 1
    property real veilAmount: 1
    property date now: new Date()

    readonly property bool hasWallpaper: sharp.status === Image.Ready
    readonly property real baselineY: Theme.clockBaseline * s

    component ClockText: Text {
        color: "white"
        font.family: Theme.displayFamily
        font.weight: Theme.displayWeight
        font.pixelSize: Theme.clockSize * scene.s
        font.features: ({ "tnum": 1 })
        renderType: Text.CurveRendering
    }

    // Scales from the centre of the digits (half cap height).
    component ClockZoom: Scale {
        origin.x: digits.width / 2
        origin.y: hours.baselineOffset - Theme.clockSize * scene.s * 0.36
        xScale: scene.zoom
        yScale: scene.zoom
    }

    // ---------- fallback ----------
    Rectangle {
        id: pastel
        anchors.fill: parent
        visible: !scene.hasWallpaper
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Theme.pastelA }
            GradientStop { position: 0.55; color: Theme.pastelB }
            GradientStop { position: 1.0; color: Theme.pastelC }
        }
    }

    // ---------- layer 1: sharp ----------
    Image {
        id: sharp
        anchors.fill: parent
        source: scene.wallpaperUrl
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: scene.width
        asynchronous: false
        smooth: true
    }

    // ---------- layer 2: blurred + veil (rendered once) ----------
    Item {
        id: veilLayer
        anchors.fill: parent
        visible: false
        layer.enabled: true
        layer.smooth: true

        Image {
            id: blurSource
            anchors.fill: parent
            visible: false
            source: scene.wallpaperUrl
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: Theme.blurSourceWidth
            smooth: true
        }
        Rectangle {
            id: blurFallback
            anchors.fill: parent
            visible: false
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.pastelA }
                GradientStop { position: 0.55; color: Theme.pastelB }
                GradientStop { position: 1.0; color: Theme.pastelC }
            }
        }
        MultiEffect {
            anchors.fill: parent
            source: scene.hasWallpaper ? blurSource : blurFallback
            autoPaddingEnabled: false
            blurEnabled: true
            blur: Theme.blur
            blurMax: Theme.blurMax
        }
        Rectangle {
            anchors.fill: parent
            color: Theme.veil
            opacity: Theme.veilOpacity
        }
        // Grain: dithers the gradient on 16-bit (RGB565) surfaces.
        Image {
            anchors.fill: parent
            source: "../assets/icons/relogio/grain.png"
            fillMode: Image.Tile
            opacity: Theme.grainOpacity
            smooth: false
        }
    }

    // ---------- the mask: the clock, invisible, in a layer ----------
    Item {
        id: clockMask
        anchors.fill: parent
        visible: false
        layer.enabled: true

        // Hours, colon and minutes are separate so the colon has its own room
        // and height. Tabular digits keep every piece in place all day.
        Item {
            id: digits
            x: Theme.marginLeft * scene.s
            y: scene.baselineY - hours.baselineOffset
            width: minutes.x + minutes.width
            height: hours.height
            transform: ClockZoom {}

            ClockText {
                id: hours
                text: Qt.formatTime(scene.now, "HH")
            }
            ClockText {
                id: colon
                x: hours.width + Theme.clockColonGap * scene.s
                y: -Theme.clockColonLift * scene.s
                text: ":"
            }
            ClockText {
                id: minutes
                x: colon.x + colon.width + Theme.clockColonGap * scene.s
                text: Qt.formatTime(scene.now, "mm")
            }
        }
    }

    MultiEffect {
        anchors.fill: parent
        source: veilLayer
        maskEnabled: true
        maskInverted: true
        maskSource: clockMask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 0.6
        opacity: scene.veilAmount
        visible: opacity > 0
    }

    // Ticks on each minute boundary, not every second.
    Timer {
        running: true
        repeat: false
        interval: (60 - scene.now.getSeconds()) * 1000 - scene.now.getMilliseconds() + 50
        onTriggered: {
            scene.now = new Date();
            interval = (60 - scene.now.getSeconds()) * 1000 - scene.now.getMilliseconds() + 50;
            start();
        }
    }
}
