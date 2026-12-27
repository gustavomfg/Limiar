# Changelog

## Unreleased — package revision 1.0.0-3

- Everything now uses the Limiar name: the `limiar-greeter` package, installed
  paths, the `Limiar.Presentation` module, `LIMIAR_*` variables,
  `/var/lib/limiar` and `handoff/limiar-handoff*`.
- New "relógio janela" design: the wallpaper blurred under a violet veil, the
  clock digits as a window onto the sharp image, a glass login pill and
  layout/session/power controls in the top-right corner. On success the clock
  grows 2.4× and the veil dissolves; the launch gate now holds the sharp
  wallpaper (or a pastel gradient) instead of black. Bricolage Grotesque (OFL)
  is bundled. The orbital shader, its build step and `qt6-shadertools` are gone.
- Wallpaper from `LIMIAR_WALLPAPER` (allowlisted in the environment file) or
  `/var/lib/limiar/current`.
- `limiar-wallpaper`: the login follows the desktop's wallpaper and accent
  colour (Caelestia, Plasma, GNOME, swww/awww, hyprpaper, swaybg, or
  `limiar-wallpaper set IMAGE` from any hook). Opt in with
  `limiar-wallpaper enable`; it runs as the user, never as root.
- `LIMIAR_ACCENT` pins the accent colour.
- `handoff/`: optional Hyprland/Caelestia hook so the session's first frame is
  the same sharp wallpaper.
- The password field's cursor blinks with a fade and holds still while typing.
- Glass menus accept `Home`/`End` again.
- Removed leftovers of the previous design: the old icon set and
  mark, the network/audio/battery status models, the eye-peek and greeting
  strings, the committed `production-root/usr` staging output and the visual
  reports for 0.4 (motion, art direction, references) with their screenshots.
- New QML tests for the login pill, the corner menus, the copy and the scene
  fallback (41 tests in total with the launch gate).
- `test-greeter.sh` and `lint-qml.sh` prefer Qt 6's `qmltestrunner`/`qmllint`;
  with `qt5-declarative` installed, `/usr/bin` holds the Qt 5 tools, which
  exited 1 without running anything.
- Documentation: README in both languages, DESIGN.md and PRODUCT.md describe
  the new design; English screenshots in `docs/screenshots/en/`.

- Rebuild the presentation module automatically after Qt/Quickshell upgrades.
  The pacman hook now runs `limiar-greeter-update`, which compiles the module
  from `/usr/src/limiar-greeter` as an unprivileged user, verifies it with the
  preflight and only then swaps it in. A failed rebuild keeps the installed
  module and the agreety text login. `--force` rebuilds on demand.
- The package now depends on `gcc`, `pkgconf` and `wayland-protocols` and ships
  the module sources; `scripts/test-auto-rebuild.sh` covers the rebuild with a
  fake Qt.

## After 1.0.0 — package revision 1.0.0-2

- Remove the symbol and wordmark from the greeter header.
- Keep network and audio indicators visible beside Power when services are
  unavailable, with explicit tooltips and no simulated volume/mute state.
- Observe NetworkManager's system service before login. User-session PipeWire
  is not loaded by the production greeter; its audio indicator explains that
  pre-login audio is unavailable. Preview continues to show live session audio.
- Cover unavailable/connected/disconnected/volume/mute states in QML and check
  indicator visibility in the actual production/package launch fixture.


## 1.0.0 — 2026-10-29

Functional baseline closed for the owner's existing Arch Linux x86_64 / Wayland
workstation with one monitor. Authentication, sessions, power, keyboard menu
controls, Qt preflight, text login recovery, MIT licensing, package generation
and CI are complete within that scope. No interface changes are included.

- Other GPUs, physical multi-monitor/hotplug configurations and mixed-monitor
  scaling are excluded from release acceptance at the owner's request.
- The support record distinguishes tested evidence from out-of-scope hardware;
  excluded cases were not relabeled as passing tests.
- Qt mismatch and damaged-plugin tests plus the real VM text-login recovery
  cycle are accepted coverage. Future Qt/Quickshell package transactions are
  maintenance checks rather than remaining 1.0 tasks.
- The existing BR ABNT2 host configuration was confirmed through read-only
  inventory; this is configuration evidence, not an additional physical test.
- Package and checkout instructions now target `1.0.0-1` / `v1.0.0`.

The functional code is unchanged from 0.9.1. The automated release suite and
package checks are rerun for this snapshot. Detailed evidence and scope:
[COMPATIBILITY.md](docs/COMPATIBILITY.md). Future interface work builds on this
baseline as a separate change.

## 0.9.1 — 2026-10-29

Stabilization release for Arch Linux x86_64 and Wayland. Hardware coverage is
explicit in [the compatibility matrix](docs/COMPATIBILITY.md); this release
does not claim certification for every GPU, monitor or keyboard combination.

- Complete keyboard navigation in user, session and power menus, with visible
  focus, accessible actions, selection, dismissal and focus restoration.
- Preferred connector through `LIMIAR_OUTPUT`, deterministic fallback and
  output/scale diagnostics. Screen selection re-evaluates on output changes.
- Exact Qt build metadata and strict preflight using the actual Quickshell
  loader and exact presentation plugin directory.
- agreety text login if preflight fails; after PAM, a numbered selection from
  the root-owned Wayland session catalog. A separate TTY remains necessary
  for compositor/driver failures occurring after preflight.
- Headless Cage protocol and presentation fixtures, including an absent-module
  injection that cannot accidentally load a system-installed plugin.
- Private temporary test staging, disposable VM overlays and a corrected
  canary scanner with positive leak/error tests.
- MIT license, Arch CI, source snapshot/package generation, SHA-256 checksums,
  and runtime presentation tests against the extracted package.
- Shader compilation during package build, against the installed Qt tools.

Validation: 70 QML tests, 35 Python tests, 17 adapter checks, nine protocol
scenarios, presentation tests with/without the module, Qt mismatch and damaged
plugin fault tests, two virtual outputs, and model/menu tests at 150% scale.
Lint completed with advisory warnings. Auth captures at 1280×720 logical / 150%
and 3440×1440 / 100% were inspected.

The guarded QEMU/KVM guest passed package installation, real graphical
login/logout, forced Qt mismatch → agreety/PAM → selected Wayland session,
module restoration, reboot and another graphical login/logout. The release
package `0.9.1-1` also built locally from a clean committed snapshot and passed
content/license checks plus both packaged launch-gate scenarios.

The initial proposal for broader 1.0 acceptance included a hardware matrix
and a full Qt package transaction. The owner later excluded other GPUs and
multi-monitor testing; the 1.0 support scope and accepted recovery coverage
above supersede that proposed checklist. Recorded test results are unchanged.

Existing installations must merge any `greetd.toml.pacnew` to use
`/usr/lib/limiar-greeter/limiar-greeter-start`. See
[upgrade and recovery](docs/UPGRADE_RECOVERY.md).

## 0.9.0

Real greetd/PAM integration, users and installed Wayland sessions, remembered
selection, presentation-gated launch, power actions and Arch packaging.
Historical acceptance: [0.9 report](docs/INSTALL_0.9.md).
