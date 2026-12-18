import QtQuick
import Quickshell

// Preview status: the desktop session the preview runs inside.
QtObject {
    readonly property string desktopSession: String(Quickshell.env("XDG_CURRENT_DESKTOP") || Quickshell.env("DESKTOP_SESSION") || "Local session").split(":")[0]
}
