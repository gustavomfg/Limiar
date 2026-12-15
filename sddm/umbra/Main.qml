import QtQuick
import QtQuick.Effects
import QtQml
import "."
import "components"

// UMBRA — "relógio janela".
// A tela inteira é o wallpaper desfocado e escurecido; só os números do
// relógio deixam ver o wallpaper nítido. Não há cartão.
Item {
    id: root
    width: 1920
    height: 1080

    readonly property real s: Math.max(0.5, height / 1080)

    // ---------- estado ----------
    property int userIndex: 0
    property int sessionIndex: 0
    property bool busy: false
    property string pendingPassword: ""

    // ---------- valores animados pela transição (DesktopBar) ----------
    property real uiOpacity: 1
    property real uiShift: 0
    property real clockScale: 1
    property real veilAmount: 1

    property alias pill: pill
    property alias controls: controls
    property alias transition: desktopBar

    // ---------- wallpaper ----------
    readonly property string wallpaperUrl: {
        var b = (typeof config !== "undefined" && config.background) ? String(config.background).trim() : ""
        if (b.length === 0) return ""
        if (b.indexOf("://") > 0) return b
        if (b.charAt(0) === "/") return "file://" + b
        return Qt.resolvedUrl(b)
    }
    readonly property bool hasWallpaper: sharp.status === Image.Ready

    // ---------- modelos do SDDM ----------
    Instantiator {
        id: users
        model: userModel
        delegate: QtObject {
            property string name: model.name
            property string realName: model.realName || ""
            property string icon: model.icon || ""
        }
    }
    Instantiator {
        id: sessions
        model: sessionModel
        delegate: QtObject { property string name: model.name }
    }
    readonly property var currentUser: users.count > 0 ? users.objectAt(Math.min(userIndex, users.count - 1)) : null
    readonly property var sessionNames: {
        var list = []
        for (var i = 0; i < sessions.count; i++) {
            var o = sessions.objectAt(i)
            list.push(o ? o.name : "")
        }
        return list
    }
    readonly property string layoutName: {
        if (typeof keyboard === "undefined" || !keyboard.layouts || keyboard.layouts.length === 0) return "us"
        var l = keyboard.layouts[keyboard.currentLayout]
        return l ? l.shortName : "us"
    }

    Component.onCompleted: {
        if (userModel.lastIndex >= 0) userIndex = userModel.lastIndex
        if (sessionModel.lastIndex >= 0) sessionIndex = sessionModel.lastIndex
        pill.focusField()
    }

    function cycleUser() {
        if (users.count > 1) userIndex = (userIndex + 1) % users.count
        pill.clear()
        pill.clearError()
    }
    function cycleLayout() {
        if (typeof keyboard === "undefined" || !keyboard.layouts || keyboard.layouts.length < 2) return
        keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
    }
    function submit() {
        if (busy || !currentUser || pill.password.length === 0) return
        busy = true
        pill.clearError()
        controls.closeMenus()
        pendingPassword = pill.password
        desktopBar.play()
    }

    // ---------- camada 0: fallback pastel ----------
    Rectangle {
        anchors.fill: parent
        visible: !root.hasWallpaper
        gradient: Gradient {
            orientation: Gradient.Horizontal
            GradientStop { position: 0.0; color: Theme.pastelA }
            GradientStop { position: 0.55; color: Theme.pastelB }
            GradientStop { position: 1.0; color: Theme.pastelC }
        }
    }

    // ---------- camada 1: wallpaper nítido ----------
    Image {
        id: sharp
        anchors.fill: parent
        source: root.wallpaperUrl
        fillMode: Image.PreserveAspectCrop
        sourceSize.width: root.width
        smooth: true
        cache: false
    }

    // ---------- camada 2: wallpaper borrado + véu (renderizado uma vez) ----------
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
            source: root.wallpaperUrl
            fillMode: Image.PreserveAspectCrop
            sourceSize.width: Theme.blurSourceWidth
            smooth: true
        }
        // Sem wallpaper, borra o gradiente pastel.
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
            source: root.hasWallpaper ? blurSource : blurFallback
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
        // Grão leve: quebra as faixas do degradê em superfícies de 16 bits
        // (o EGL do Wayland costuma entregar RGB565 ao greeter).
        Image {
            anchors.fill: parent
            source: "icons/grain.png"
            fillMode: Image.Tile
            opacity: Theme.grainOpacity
            smooth: false
        }
    }

    // A máscara: o relógio, invisível, renderizado em layer.
    Item {
        id: clockMask
        anchors.fill: parent
        visible: false
        layer.enabled: true

        Clock {
            id: clock
            anchors.fill: parent
            s: root.s
            zoom: root.clockScale
        }
    }

    // Véu mascarado pelo relógio invertido: onde há número, aparece o nítido.
    MultiEffect {
        anchors.fill: parent
        source: veilLayer
        maskEnabled: true
        maskInverted: true
        maskSource: clockMask
        maskThresholdMin: 0.5
        maskSpreadAtMin: 0.6
        opacity: root.veilAmount
        visible: opacity > 0
    }

    // ---------- interface ----------
    Item {
        id: ui
        anchors.fill: parent
        opacity: root.uiOpacity
        visible: opacity > 0
        transform: Translate { y: root.uiShift * root.s }

        Text {
            id: dateLabel
            x: Theme.marginLeft * root.s
            y: clock.baselineY + Theme.dateGap * root.s
            text: {
                var t = Qt.locale("pt_BR").toString(clock.now, "dddd, d 'de' MMMM")
                return t.charAt(0).toUpperCase() + t.slice(1)
            }
            color: Theme.textSoft
            font.family: Theme.textFamily
            font.weight: Theme.textWeight
            font.pixelSize: Theme.dateSize * root.s
        }

        LoginPill {
            id: pill
            x: Theme.marginLeft * root.s
            y: dateLabel.y + dateLabel.height + Theme.pillGap * root.s
            s: root.s
            locked: root.busy
            displayName: root.currentUser ? (root.currentUser.realName || root.currentUser.name) : ""
            avatar: root.currentUser ? root.currentUser.icon : ""
            canCycleUser: users.count > 1
            onSubmitted: root.submit()
            onUserCycleRequested: root.cycleUser()
        }

        TopControls {
            id: controls
            anchors.top: parent.top
            anchors.topMargin: Theme.controlsTop * root.s
            anchors.right: parent.right
            anchors.rightMargin: Theme.controlsRight * root.s
            s: root.s
            enabled: !root.busy
            layoutName: root.layoutName
            sessions: root.sessionNames
            sessionIndex: root.sessionIndex
            canSuspend: sddm.canSuspend
            canReboot: sddm.canReboot
            canPowerOff: sddm.canPowerOff
            onLayoutCycleRequested: root.cycleLayout()
            onSessionSelected: (index) => root.sessionIndex = index
            onSuspendRequested: sddm.suspend()
            onRebootRequested: sddm.reboot()
            onPowerOffRequested: sddm.powerOff()
        }
    }

    // ---------- transição ----------
    DesktopBar {
        id: desktopBar
        target: root
        // A tela já é o wallpaper nítido; agora sim o SDDM pode encerrar.
        onArrived: sddm.login(root.currentUser.name, root.pendingPassword, root.sessionIndex)
        onReturned: {
            root.busy = false
            pill.showError()
            pill.focusField()
        }
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            root.pendingPassword = ""
            pill.clear()
            desktopBar.revert()
        }
        function onLoginSucceeded() {
            root.pendingPassword = ""
        }
    }
}
