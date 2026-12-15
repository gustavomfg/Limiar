import QtQuick
import "theme"

Text {
    property real s: 1
    color: Theme.text
    font.family: Theme.textFamily
    font.weight: Theme.textWeight
    font.pixelSize: Theme.controlTextSize * s
}
