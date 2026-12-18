pragma Singleton
import QtQuick

// Interface copy in English and Brazilian Portuguese. The shell sets
// `language` from NOCTURNE_LANGUAGE (or LANG); PAM messages and user or
// session names are shown as received.
QtObject {
    property string language: "en"
    readonly property bool pt: language === "pt-BR"

    // Placeholder of the login pill: the usual PAM password prompts become
    // "Senha"/"Password"; anything else (OTP, tokens) is shown verbatim.
    function fieldPlaceholder(text) {
        const t = (text || "").trim();
        if (t.length === 0 || t === "Enter your password" || /^(password|senha)\s*:?$/i.test(t))
            return pt ? "Senha" : "Password";
        return t.replace(/:\s*$/, "");
    }
    function date(value) {
        if (!pt)
            return Qt.formatDateTime(value, "dddd, d MMMM");
        const text = Qt.locale("pt_BR").toString(value, "dddd, d 'de' MMMM");
        return text.charAt(0).toUpperCase() + text.slice(1);
    }

    readonly property string capsLockOn: pt ? "Caps Lock ativado" : "Caps Lock is on"
    readonly property string wrongPassword: pt ? "Senha incorreta. Confira o Caps Lock e tente de novo." : "Wrong password. Check Caps Lock and try again."
    readonly property string keyboardLayout: pt ? "Layout do teclado" : "Keyboard layout"
    readonly property string signIn: pt ? "Entrar" : "Sign in"
    readonly property string power: pt ? "Energia" : "Power"
    readonly property string sleep: pt ? "Suspender" : "Sleep"
    readonly property string restart: pt ? "Reiniciar" : "Restart"
    readonly property string shutDown: pt ? "Desligar" : "Shut down"
    readonly property string unavailable: pt ? "Indisponível" : "Unavailable"
    readonly property string session: pt ? "Sessão" : "Session"
    readonly property string noUsers: pt ? "Nenhum usuário de login encontrado." : "No login users were found."
    readonly property string noSessions: pt ? "Nenhuma sessão disponível. Um administrador precisa executar nocturne-greeter-sessions." : "No sessions are available. An administrator must run nocturne-greeter-sessions."
    readonly property string presentationMissing: pt ? "Login indisponível: o módulo de apresentação não carregou. Recompile o nocturne-greeter." : "Sign-in is unavailable: the presentation module did not load. Rebuild nocturne-greeter."
}
