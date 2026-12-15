import QtQuick
import ".."

// Canto superior direito: layout do teclado, sessão e energia.
Item {
    id: controls

    property real s: 1
    property string layoutName: ""
    property var sessions: []           // nomes
    property int sessionIndex: 0
    property bool canSuspend: true
    property bool canReboot: true
    property bool canPowerOff: true

    property alias layoutButton: layoutButton
    property alias sessionButton: sessionButton
    property alias powerButton: powerButton
    property alias sessionMenu: sessionMenu
    property alias powerMenu: powerMenu
    readonly property bool menuOpen: sessionMenu.open || powerMenu.open

    signal layoutCycleRequested()
    signal sessionSelected(int index)
    signal suspendRequested()
    signal rebootRequested()
    signal powerOffRequested()

    width: row.width
    height: Theme.controlHeight * s

    function closeMenus() {
        sessionMenu.open = false
        powerMenu.open = false
    }

    Row {
        id: row
        spacing: Theme.controlsSpacing * controls.s

        GlassButton {
            id: layoutButton
            s: controls.s
            width: Math.max(height, layoutLabel.implicitWidth + 2 * Theme.controlPadding * controls.s)
            Accessible.role: Accessible.Button
            Accessible.name: "Layout do teclado: " + controls.layoutName
            onActivated: { controls.closeMenus(); controls.layoutCycleRequested() }
            UiText {
                id: layoutLabel
                s: controls.s
                anchors.centerIn: parent
                text: controls.layoutName
            }
        }

        GlassButton {
            id: sessionButton
            s: controls.s
            width: sessionRow.width + 2 * Theme.controlPadding * controls.s
            menuOpen: sessionMenu.open
            Accessible.role: Accessible.ButtonMenu
            Accessible.name: "Sessão: " + sessionLabel.text
            onActivated: {
                powerMenu.open = false
                sessionMenu.toggle(controls.sessionIndex)
            }
            Row {
                id: sessionRow
                anchors.centerIn: parent
                spacing: 8 * controls.s
                UiText {
                    id: sessionLabel
                    s: controls.s
                    anchors.verticalCenter: parent.verticalCenter
                    text: controls.sessions[controls.sessionIndex] || "Sessão"
                }
                UiIcon {
                    s: controls.s
                    anchors.verticalCenter: parent.verticalCenter
                    name: "chevron-down"
                    width: 16 * controls.s
                    rotation: sessionMenu.open ? 180 : 0
                    Behavior on rotation { NumberAnimation { duration: Theme.menuDuration; easing.type: Easing.OutCubic } }
                }
            }
        }

        GlassButton {
            id: powerButton
            s: controls.s
            width: height
            menuOpen: powerMenu.open
            Accessible.role: Accessible.ButtonMenu
            Accessible.name: "Energia"
            onActivated: {
                sessionMenu.open = false
                powerMenu.toggle(0)
            }
            UiIcon {
                s: controls.s
                anchors.centerIn: parent
                name: "power"
            }
        }
    }

    GlassMenu {
        id: sessionMenu
        s: controls.s
        opener: sessionButton
        anchors.top: row.bottom
        anchors.topMargin: 10 * controls.s
        anchors.right: row.right
        entries: controls.sessions.map((name, i) => ({ text: name, checked: i === controls.sessionIndex }))
        onChosen: (index) => { controls.sessionSelected(index); close() }
    }

    GlassMenu {
        id: powerMenu
        s: controls.s
        opener: powerButton
        anchors.top: row.bottom
        anchors.topMargin: 10 * controls.s
        anchors.right: row.right
        width: 210 * controls.s
        readonly property var actions: {
            var list = []
            if (controls.canSuspend) list.push({ text: "Suspender", icon: "moon", act: "suspend" })
            if (controls.canReboot) list.push({ text: "Reiniciar", icon: "restart", act: "reboot" })
            if (controls.canPowerOff) list.push({ text: "Desligar", icon: "power-soft", act: "poweroff" })
            return list
        }
        entries: actions
        onChosen: (index) => {
            var act = actions[index].act
            close()
            if (act === "suspend") controls.suspendRequested()
            else if (act === "reboot") controls.rebootRequested()
            else controls.powerOffRequested()
        }
    }
}
