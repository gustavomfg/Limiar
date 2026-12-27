# Product

<!-- impeccable:product-schema 1 -->

## Platform
Native Linux (Wayland), rendered with Qt Quick/QML and GLSL in Quickshell.

## Purpose and users
Limiar is a greeter for Arch Linux x86_64 workstations using greetd
and the distribution's PAM configuration. It shows the user's own wallpaper
behind frosted glass, with the clock as a window onto the sharp image, and
hands off to the installed Wayland session on that same sharp frame. Preview and isolated
fixtures remain available for development without authenticating real users.

## Confirmed constraints
Preserve the visual state controller, typed PAM challenges, cancellation,
root-owned session catalog, presentation-gated launch and a static idle scene.
The greeter user reads no home directory: the wallpaper comes from
LIMIAR_WALLPAPER or /var/lib/limiar/current, with a pastel fallback.
Keep preview authentication and shortcuts outside the production entrypoint.
Do not change the workstation's display manager, PAM, boot, login services or
execute power actions during development. System integration and destructive
fault tests belong in an explicitly guarded disposable VM. Never log passwords
or authentication responses. Keep independent TTY recovery documented.

## Brand commitments
"Relógio janela": the wallpaper blurred under a dark violet veil, giant
Bricolage Grotesque clock digits that reveal it sharp, a glass login pill and
corner controls, one accent (peach, or the desktop theme colour). Visible keyboard focus and mouse
affordances. Normal UI hides developer shortcuts. See DESIGN.md.

## Scope
Version 1.0.0 includes real greetd/PAM authentication, local users and Wayland
sessions, persistent selection, power actions, complete menu keyboard controls,
explicit output selection and text login recovery when Qt preflight fails.
The Arch package, tests, CI and snapshot release tooling are part of the product.
The interface is in English or Brazilian Portuguese (LIMIAR_LANGUAGE or LANG).
The optional handoff/ files extend the final frame into Hyprland's first frame. X11 and other distributions are outside
the release target. The supported deployment is the owner's existing
workstation with one monitor. Additional GPUs, physical multi-monitor/hotplug
and mixed-monitor scaling are outside the 1.0 scope, not release blockers.
Virtual-output tests remain regression fixtures. Maintenance of Qt integration
and future interface improvements are separate from this functional baseline.
Acceptance evidence and its limits are recorded in docs/COMPATIBILITY.md.

## License
MIT for this repository's original code and assets. The bundled Bricolage
Grotesque typeface is under the SIL Open Font License. Dependencies and system
fonts retain their own licenses and are not bundled in the source archive.
