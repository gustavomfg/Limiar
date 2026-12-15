import QtQuick
import "theme"

// Rounded-stroke icon (assets/icons/relogio/<name>.svg).
Image {
    property real s: 1
    property string name
    width: Theme.iconSize * s
    height: width
    sourceSize.width: width * 2
    sourceSize.height: height * 2
    source: "../assets/icons/relogio/" + name + ".svg"
}
