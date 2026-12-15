import QtQuick
import ".."

// Pílula de vidro de 48 px usada nos controles do topo.
Rectangle {
    id: button

    property real s: 1
    property bool menuOpen: false
    signal activated()

    height: Theme.controlHeight * s
    radius: height / 2
    color: mouse.containsMouse || menuOpen ? Theme.glassHover : Theme.glass
    border.width: activeFocus ? Theme.ringWidth * s : 0
    border.color: Theme.accent
    activeFocusOnTab: true
    Behavior on color { ColorAnimation { duration: Theme.hoverDuration } }

    Keys.onReturnPressed: activated()
    Keys.onEnterPressed: activated()
    Keys.onSpacePressed: activated()

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: button.activated()
    }
}
