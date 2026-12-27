import QtQuick
import QtQuick.Effects
import "theme"

// Rounded-stroke icon (assets/icons/relogio/<name>.svg).
Image {
    property real s: 1
    property string name
    // These files are white and take the accent (or its ink); the others
    // carry their own colour.
    readonly property color tint: name === "arrow-right" ? Theme.accentInk : Theme.accent
    layer.enabled: name === "check" || name === "power" || name === "arrow-right"
    layer.effect: MultiEffect {
        colorization: 1
        colorizationColor: tint
    }
    width: Theme.iconSize * s
    height: width
    sourceSize.width: width * 2
    sourceSize.height: height * 2
    source: "../assets/icons/relogio/" + name + ".svg"
}
