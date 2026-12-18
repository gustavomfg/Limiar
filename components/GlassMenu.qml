import QtQuick
import "theme"

// Glass drop-down list. Arrows and Home/End move, Enter/Space choose, Esc closes.
Rectangle {
    id: menu

    property real s: 1
    property bool open: false
    property var entries: []       // [{ text, icon, checked, enabled }]
    property string caption: ""    // optional note under the entries
    property int current: 0
    property Item opener
    signal chosen(int index)

    function toggle(start) {
        if (open) { close(); return }
        current = Math.max(0, start)
        open = true
        forceActiveFocus()
    }
    function close() {
        open = false
        if (opener) opener.forceActiveFocus()
    }

    width: Theme.menuWidth * s
    height: column.height + 12 * s
    radius: Theme.menuRadius * s
    color: Theme.glass
    visible: opacity > 0
    opacity: open ? 1 : 0
    Behavior on opacity { NumberAnimation { duration: Theme.menuDuration; easing.type: Easing.OutCubic } }
    transform: Translate {
        y: menu.open ? 0 : -6 * menu.s
        Behavior on y { NumberAnimation { duration: Theme.menuDuration; easing.type: Easing.OutCubic } }
    }

    Keys.onUpPressed: current = (current + entries.length - 1) % entries.length
    Keys.onDownPressed: current = (current + 1) % entries.length
    Keys.onPressed: (event) => {
        if (event.key === Qt.Key_Home) { current = 0; event.accepted = true }
        else if (event.key === Qt.Key_End) { current = Math.max(0, entries.length - 1); event.accepted = true }
    }
    Keys.onReturnPressed: chosen(current)
    Keys.onEnterPressed: chosen(current)
    Keys.onSpacePressed: chosen(current)
    Keys.onEscapePressed: close()
    Keys.onTabPressed: (event) => { open = false; event.accepted = false }
    Keys.onBacktabPressed: (event) => { open = false; event.accepted = false }
    onActiveFocusChanged: if (!activeFocus && open && !(opener && opener.activeFocus)) open = false

    Column {
        id: column
        y: 6 * menu.s
        width: parent.width
        Repeater {
            model: menu.entries
            delegate: Rectangle {
                id: item
                required property var modelData
                required property int index
                x: 6 * menu.s
                width: column.width - 12 * menu.s
                height: Theme.menuItemHeight * menu.s
                radius: height / 2
                opacity: item.modelData.enabled === false ? 0.45 : 1
                color: menu.current === index ? Qt.rgba(1, 1, 1, menu.activeFocus ? 0.14 : 0.08) : "transparent"
                Behavior on color { ColorAnimation { duration: Theme.hoverDuration } }

                UiIcon {
                    id: leading
                    s: menu.s
                    visible: !!item.modelData.icon
                    x: 14 * menu.s
                    anchors.verticalCenter: parent.verticalCenter
                    name: item.modelData.icon || "check"
                }
                UiText {
                    s: menu.s
                    x: leading.visible ? leading.x + leading.width + 12 * menu.s : 18 * menu.s
                    anchors.verticalCenter: parent.verticalCenter
                    width: parent.width - x - 40 * menu.s
                    elide: Text.ElideRight
                    text: item.modelData.text
                    font.pixelSize: Theme.menuTextSize * menu.s
                }
                UiIcon {
                    s: menu.s
                    visible: !!item.modelData.checked
                    anchors.right: parent.right
                    anchors.rightMargin: 14 * menu.s
                    anchors.verticalCenter: parent.verticalCenter
                    name: "check"
                    width: 18 * menu.s
                }
                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onEntered: menu.current = item.index
                    onClicked: menu.chosen(item.index)
                }
            }
        }
        UiText {
            s: menu.s
            visible: menu.caption.length > 0
            x: 20 * menu.s
            width: parent.width - 40 * menu.s
            topPadding: 6 * menu.s
            bottomPadding: 4 * menu.s
            wrapMode: Text.WordWrap
            text: menu.caption
            color: Theme.placeholder
            font.pixelSize: 13 * menu.s
        }
    }
}
