import QtQuick
import QtQuick.Window

// Harness de preview sem SDDM: imita sddm, userModel, sessionModel, keyboard
// e config e carrega o Main.qml do tema. Os ids abaixo ficam visíveis para o
// tema porque o Loader cria o Main.qml dentro deste contexto.
//
//   qml preview/Harness.qml -- --theme sddm/umbra [--wallpaper arq] [--shots pasta]
//
// Senha correta no mock: "umbra". Qualquer outra falha (depois de 600 ms).
Window {
    id: win
    width: 1920
    height: 1080
    visible: true
    visibility: shotsDir.length > 0 ? Window.FullScreen : Window.Windowed
    color: "black"
    title: "UMBRA preview"

    function arg(name, fallback) {
        var a = Qt.application.arguments
        var i = a.indexOf(name)
        return i >= 0 && i + 1 < a.length ? a[i + 1] : fallback
    }
    readonly property string themeDir: arg("--theme", "../sddm/umbra")
    readonly property string shotsDir: arg("--shots", "")

    // ---------- mocks da API do SDDM ----------
    QtObject {
        id: sddm
        property string hostName: "umbra"
        property bool canPowerOff: true
        property bool canReboot: true
        property bool canSuspend: true
        signal loginFailed()
        signal loginSucceeded()
        function login(user, password, session) {
            console.log("sddm.login(" + user + ", <" + password.length + " chars>, " + session + ")")
            authTimer.ok = password === "umbra"
            authTimer.start()
        }
        function powerOff() { console.log("sddm.powerOff()") }
        function reboot() { console.log("sddm.reboot()") }
        function suspend() { console.log("sddm.suspend()") }
    }
    Timer {
        id: authTimer
        property bool ok: false
        interval: 600
        onTriggered: ok ? sddm.loginSucceeded() : sddm.loginFailed()
    }

    ListModel {
        id: userModel
        property int lastIndex: 0
        property string lastUser: "ana"
        ListElement { name: "ana"; realName: "Ana Lima"; icon: "/usr/share/sddm/faces/.face.icon" }
        ListElement { name: "visita"; realName: "Visita"; icon: "" }
    }
    ListModel {
        id: sessionModel
        property int lastIndex: 0
        ListElement { name: "Hyprland" }
        ListElement { name: "Hyprland (uwsm)" }
        ListElement { name: "Plasma (Wayland)" }
    }
    QtObject {
        id: keyboard
        property int currentLayout: 0
        property bool capsLock: false
        property bool numLock: true
        property var layouts: [
            { shortName: "us", longName: "English (US)" },
            { shortName: "br", longName: "Portuguese (Brazil)" }
        ]
    }
    QtObject {
        id: config
        property string background: win.arg("--wallpaper", "")
    }

    Loader {
        id: loader
        anchors.fill: parent
        focus: true
        source: Qt.resolvedUrl(win.themeDir + "/Main.qml")
    }

    // ---------- roteiro de screenshots ----------
    property int step: 0
    readonly property var script: [
        { wait: 1800, run: function(m) {}, shot: "01-normal" },
        { wait: 200, run: function(m) { m.pill.password = "maracuja" }, shot: "" },
        { wait: 300, run: function(m) {}, shot: "02-digitando" },
        { wait: 50,  run: function(m) { m.pill.submitted() }, shot: "" },
        // transição (1.65 s) + mock (0.6 s) + volta (0.5 s) + tremida no meio
        { wait: 2950, run: function(m) {}, shot: "03-erro" },
        { wait: 50,  run: function(m) { m.controls.sessionButton.forceActiveFocus() }, shot: "" },
        { wait: 300, run: function(m) {}, shot: "04-foco-teclado" },
        { wait: 50,  run: function(m) { m.controls.sessionButton.activated() }, shot: "" },
        { wait: 400, run: function(m) {}, shot: "05-menu-sessao" },
        { wait: 50,  run: function(m) { m.controls.sessionMenu.close() }, shot: "" },
        { wait: 300, run: function(m) { m.controls.powerButton.activated() }, shot: "" },
        { wait: 400, run: function(m) {}, shot: "06-menu-energia" },
        { wait: 50,  run: function(m) { m.controls.powerMenu.close(); m.pill.password = "umbra" }, shot: "" },
        { wait: 400, run: function(m) { m.pill.submitted() }, shot: "" },
        { wait: 650, run: function(m) {}, shot: "07-transicao-meio" },
        { wait: 1400, run: function(m) {}, shot: "08-transicao-fim" },
        { wait: 300, run: function(m) { Qt.quit() }, shot: "" }
    ]
    Timer {
        id: director
        running: win.shotsDir.length > 0 && loader.status === Loader.Ready
        interval: win.script[0].wait
        onTriggered: {
            var st = win.script[win.step]
            var m = loader.item
            if (st.shot.length > 0) {
                var name = st.shot
                loader.grabToImage(function(r) {
                    r.saveToFile(win.shotsDir + "/" + name + ".png")
                    console.log("shot", name)
                })
            }
            st.run(m)
            win.step++
            if (win.step < win.script.length) {
                interval = win.script[win.step].wait
                start()
            }
        }
    }
}
