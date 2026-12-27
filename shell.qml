pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import "components"
import "components/theme"

ShellRoot {
    // Entry point for the isolated in-session prototype.
    id: shell

    Component.onCompleted: {
        Theme.themeAccent = Quickshell.env("LIMIAR_ACCENT") || "";
        const chosen = Quickshell.env("LIMIAR_LANGUAGE") || "";
        Strings.language = chosen === "en" || chosen === "pt-BR" ? chosen : (Quickshell.env("LANG") || "").startsWith("pt") ? "pt-BR" : "en";
    }

    LiveSystemStatus {
        id: liveStatus
    }

    KeyboardStatus {
        id: keyboard
        active: preview.controller.authUiVisible
        layout: Quickshell.env("XKB_DEFAULT_LAYOUT") || ""
    }

    GreeterWindow {
        id: preview
        windowedPreview: Quickshell.env("LIMIAR_WINDOWED") === "1"
        requestedWidth: Number(Quickshell.env("LIMIAR_WIDTH")) || 1280
        requestedHeight: Number(Quickshell.env("LIMIAR_HEIGHT")) || 720
        captureDir: Quickshell.env("LIMIAR_CAPTURE_DIR") || ""
        debugMode: Quickshell.env("LIMIAR_DEBUG") === "1"
        username: Quickshell.env("LIMIAR_USER_NAME") || Quickshell.env("USER") || "user"
        promptText: boundary.promptText
        responseRequired: boundary.responseRequired
        echoResponse: boundary.echoResponse
        powerUnavailableText: Strings.pt ? "Indisponível no preview" : "Unavailable in preview"
        windowTitle: "Limiar · Preview"
        statusModel: liveStatus
        previewShortcutsEnabled: true
        capsLockOn: keyboard.capsLock || Quickshell.env("LIMIAR_PREVIEW_CAPSLOCK") === "1"
        keyboardLayout: keyboard.layout
        reducedMotion: Quickshell.env("LIMIAR_REDUCED_MOTION") === "1"
        // Preview: the wallpaper Caelestia shows right now.
        wallpaper: Quickshell.env("LIMIAR_WALLPAPER")
                   || (Quickshell.env("XDG_STATE_HOME") || Quickshell.env("HOME") + "/.local/state") + "/caelestia/wallpaper/current"
        // Sample catalog so the menus have something to show.
        sessionOptions: [
            { id: "hyprland", name: "Hyprland" },
            { id: "hyprland-uwsm", name: "Hyprland (uwsm)" },
            { id: "plasma", name: "Plasma (Wayland)" }
        ]
        selectedSessionIndex: previewSession
        onSessionChosen: index => previewSession = index
        property int previewSession: 0
    }

    PreviewAuthenticator {
        id: previewBackend
        controller: preview.controller
        // Emulate pam_faildelay in captures (default 360 ms).
        responseDelay: Number(Quickshell.env("LIMIAR_PREVIEW_DELAY")) || 360
    }

    AuthenticatorBridge {
        id: boundary
        controller: preview.controller
        backend: previewBackend
        selectedUser: preview.loginUser
        selectedSession: "preview-session"
    }

    Loader {
        active: preview.captureDir.length > 0
        sourceComponent: PreviewCapture {
            targetItem: preview.captureTarget
            controller: preview.controller
            authPanel: preview.authPanel
            chrome: preview.chrome
            greeterWindow: preview
            outputDirectory: preview.captureDir
            selectedState: Quickshell.env("LIMIAR_CAPTURE_STATE") || "idle"
            offset: Number(Quickshell.env("LIMIAR_CAPTURE_OFFSET")) || 0
        }
    }
}
