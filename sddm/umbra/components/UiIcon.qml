import QtQuick
import ".."

// Ícone em traço arredondado (icons/<name>.svg).
Image {
    property real s: 1
    property string name
    width: Theme.iconSize * s
    height: width
    sourceSize.width: width * 2
    sourceSize.height: height * 2
    source: "../icons/" + name + ".svg"
}
