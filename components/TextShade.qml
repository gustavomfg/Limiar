import QtQuick
import QtQuick.Effects
import "theme"

// Soft veil-coloured shade behind text that sits directly on the wallpaper,
// so it stays readable on light images. Declare it before its target.
RectangularShadow {
    required property Text target
    property real s: 1

    x: target.x - Theme.shadeMargin * s
    y: target.y - Theme.shadeMargin * s
    width: target.contentWidth + 2 * Theme.shadeMargin * s
    height: target.contentHeight + 2 * Theme.shadeMargin * s
    radius: Theme.shadeMargin * s
    blur: Theme.shadeBlur * s
    color: Theme.veil
    opacity: Theme.shadeOpacity * target.opacity
    visible: target.visible && target.text.length > 0 && opacity > 0
}
