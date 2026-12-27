# Limiar — 1.0.0

[Português (Brasil)](README.md) · English

A greeter for Wayland sessions, built with **Quickshell and QML** and integrated with **greetd + PAM**. The design is the **"window clock"** (*relógio janela*): the whole screen shows the wallpaper blurred and darkened, and only the giant clock digits are a window onto the sharp wallpaper. The date, the login pill and the controls float on the glass, with no card.

**Version `1.0.0-2` — functional baseline complete for the owner's Arch Linux x86_64 / Wayland workstation with one monitor.** Real login, menu keyboard navigation, Qt compatibility preflight, text login recovery and packaging have been validated. Other GPUs and physical multi-monitor setups are outside this release's scope. See the [support scope and validation record](docs/COMPATIBILITY.md).

![Limiar sign-in screen](docs/screenshots/en/1920x1080-auth.png)

| Idle | Wrong password | Session menu |
|---|---|---|
| ![](docs/screenshots/en/1920x1080-idle.png) | ![](docs/screenshots/en/1920x1080-failure.png) | ![](docs/screenshots/en/1920x1080-session.png) |

| Transition | End (the session's first frame) |
|---|---|
| ![](docs/screenshots/final/1920x1080-collapse.png) | ![](docs/screenshots/final/1920x1080-black.png) |

*Captured at 1920×1080 in preview mode (`scripts/capture-preview.sh`) with a demonstration identity.*

Once greetd accepts the password, the pill, the date and the controls fade away, the clock grows 2.4× and the veil dissolves. The screen ends on the sharp wallpaper, and that opaque frame (no longer black) is what the launch gate holds until the compositor presents it, before asking greetd for the session.

### Wallpaper

The greeter runs as the `greeter` user and reads nobody's home. It uses `LIMIAR_WALLPAPER` (from the environment file below) or `/var/lib/limiar/current`. Without a readable file it shows a pastel gradient. In preview mode, Caelestia's current wallpaper is used.

To make the login follow your desktop's wallpaper and colours, run this once, as your user and without `sudo`:

```sh
limiar-wallpaper enable
```

It hands `/var/lib/limiar` to your user (asking for your `sudo` password only for that) and enables two systemd user units. From then on each change is published within seconds and shows on the next login screen. Nothing runs as root, and the greeter only accepts regular files up to 64 MB.

| Program | Wallpaper | Accent |
|---|---|---|
| Caelestia | immediately | main colour of the theme |
| KDE Plasma, GNOME | immediately | taken from the image |
| swww/awww, hyprpaper, swaybg | within 5 minutes | taken from the image |
| Others | with the command below | `--accent RRGGBB` or taken from the image |

To publish right away, or from another program, call this in its script or hook:

```sh
limiar-wallpaper set /path/to/image.jpg
```

`limiar-wallpaper status` shows what was detected and `limiar-wallpaper disable` turns it off. Images that are not JPEG or PNG, or larger than 3840 px, are converted; videos use their first frame (needs `ffmpeg`). With several monitors or users there is a single wallpaper: the first one detected for the user who ran `enable`.

### Handoff to Hyprland

`handoff/` makes Hyprland's first frame the same sharp wallpaper the greeter ended on: `misc:background_color` set to the average colour (`/var/lib/limiar/wallpaper.color`), no logo or splash, and a short-lived Quickshell (`painter.qml`) that paints the wallpaper on the background layer until Caelestia opens its own, then exits by itself after 10 s. To enable it, at the end of `~/.config/caelestia/hypr-user.lua`:

```lua
pcall(dofile, "/path/to/clone/handoff/limiar-handoff.lua")
```

Without the file, `pcall` swallows the error and Hyprland carries on as usual. Without `/var/lib/limiar/current`, the painter uses Caelestia's wallpaper.

## Features

- Real authentication through greetd and the distribution's PAM configuration, with error and account lockout messages.
- Local user selection (click the name in the pill) and installed Wayland session selection, remembering the last choice.
- A session catalog generated from `/usr/share/wayland-sessions`, including Hyprland, Hyprland via uwsm and Plasma Wayland when installed.
- Suspend, restart and shut down from the login screen.
- A transition into the session (the clock grows, the veil dissolves), released only after the compositor presents the final frame with the sharp wallpaper.
- Layout proportional to the screen height, and keyboard navigation.
- Top-right corner with the keyboard layout (read-only), the session and power.
- An Arch Linux package with the presentation module, greetd configuration and pacman hooks.
- An in-session preview and an isolated Wayland harness for development.
- Menus with arrows, Home/End, visible focus and focus restoration on close.
- Text login recovery when a Qt update requires rebuilding the presentation module.
- English or Brazilian Portuguese (pt-BR) interface; the date follows the language.
- Caps Lock notice below the login pill and a field cursor that blinks with a fade.
- Wrong password: the pill shakes, gains an error outline and shows the message, which clears as you type; while PAM works, the button's arrow breathes.
- Restart and shut down fade the interface before the action.
- A static scene while idle (nothing is redrawn) and a reduced-motion option.
- Cursor, keyboard layout and language configurable to match the session.

## Installation on Arch Linux

Clone the repository and build the local package:

```sh
git clone --branch main https://github.com/gustavomfg/Limiar.git
cd Limiar/packaging/arch
makepkg -sif
```

`makepkg` installs the dependencies declared in the [PKGBUILD](packaging/arch/PKGBUILD), including greetd, Cage, Quickshell, Qt 6 and fonts. Building requires the `base-devel` group. The `Limiar.Presentation` module is compiled against the installed Qt version.

The package installs the interface in `/usr/share/limiar-greeter` and configures the greetd service to use `/etc/limiar-greeter/greetd.toml`. **Installation does not automatically enable or start greetd.**

Before switching login managers, save your work and open a TTY with `Ctrl+Alt+F3`. The [installation, activation and recovery runbook](docs/INSTALL_0.9.md#item-5-runbook--install-on-this-workstation) explains how to test the greeter and make it the default login screen. Its example uses `plasmalogin`; replace that with your current login manager's service when necessary.

If upgrading from 0.9.0, merge any `greetd.toml.pacnew` so the configured command uses `limiar-greeter-start`. See [upgrade and recovery](docs/UPGRADE_RECOVERY.md).

### Greeter configuration

`/etc/limiar-greeter/environment` matches the greeter to your session. Only these keys are read, with plain unquoted values:

```sh
XCURSOR_THEME=Bibata-Modern-Ice   # cursor theme, installed under /usr/share/icons
XCURSOR_SIZE=24
XKB_DEFAULT_LAYOUT=br             # layout used to type the password
XKB_DEFAULT_VARIANT=abnt2
LIMIAR_LANGUAGE=pt-BR           # en or pt-BR; otherwise follows LANG
LIMIAR_REDUCED_MOTION=1         # no clock zoom on the way in
LIMIAR_WALLPAPER=/usr/share/backgrounds/login.jpg   # pins the background (absolute path)
LIMIAR_ACCENT=ffc9b5            # pins the accent
```

Changes apply the next time the greeter starts.

### Maintenance and diagnostics

After Qt or Quickshell updates, the package hook checks the exact Qt build version and, if the presentation module no longer loads, rebuilds it automatically from `/usr/src/limiar-greeter` (it needs `gcc`, `pkgconf` and `wayland-protocols`). The rebuilt module is verified before it replaces the old one, and it applies from the next login screen. If the automatic rebuild fails, a failed startup preflight offers text login through agreety. Rebuild by hand to restore the graphical login:

```sh
sudo /usr/lib/limiar-greeter/limiar-greeter-update   # rebuild only the module
```

or reinstall the whole package:

```sh
cd packaging/arch   # from the repository root
makepkg -sif
```

To check the installation and view logs:

```sh
/usr/lib/limiar-greeter/limiar-greeter-check
journalctl -b -u greetd
journalctl -b -t limiar-greeter
journalctl -b -t limiar-session
```

A pacman hook updates the session catalog. To regenerate it manually after editing a session file:

```sh
sudo /usr/lib/limiar-greeter/limiar-greeter-sessions
```

## Usage

- Click the background or press a key to open the sign-in screen. `Space` only wakes the interface; other printable keys also start typing.
- With more than one user, click the name inside the pill (while idle) to switch. The session is in the top-right menu.
- Type your password and press `Enter` or click the arrow to sign in.
- `Esc` closes an open menu or returns to idle and clears the password.
- Caps Lock shows below the pill. A wrong password shakes the pill and shows the error message.
- The power menu offers suspend, restart and shut down.
- Use `Tab` to reach a menu button, `Enter` or `Space` to open it, arrows or `Home`/`End` to navigate, and `Enter`/`Space` to select. `Escape` closes the menu and restores focus; `Tab` closes it and moves to the next control.

The interface is in English or Brazilian Portuguese, from `LIMIAR_LANGUAGE` or `LANG`; the date follows the language. The typeface is **Bricolage Grotesque** (ExtraBold for the clock, Medium elsewhere), bundled under the OFL; debug text uses **Adwaita Mono**.

## Preview

To explore the interface without leaving your current session, run from the repository root:

```sh
./scripts/run-preview.sh
```

The preview opens fullscreen on the selected output (the origin output or a deterministic fallback by default). `Ctrl+Q` or `Alt+F4` exits. To open it in a window:

```sh
LIMIAR_WINDOWED=1 LIMIAR_WIDTH=1280 LIMIAR_HEIGHT=720 ./scripts/run-preview.sh
```

In preview mode, `Enter` simulates a failure and `Ctrl+Enter` simulates the success animation. Power controls are disabled and the session menu uses a sample catalog. The background is Caelestia's current wallpaper (or `LIMIAR_WALLPAPER`). Use test text in the password field: this mode does not authenticate or launch sessions.

`LIMIAR_DEBUG=1` reveals development controls; `LIMIAR_USER_NAME` changes the displayed name; `LIMIAR_LANGUAGE` and `LIMIAR_REDUCED_MOTION` work as in the installed greeter. Tiling compositors may override the requested window size.

## Development and verification

Run these commands from the repository root:

```sh
./scripts/build-presentation-probe.sh
./scripts/test-greeter.sh
./scripts/lint-qml.sh
./scripts/test-greetd-adapter.sh
./scripts/test-greetd-protocol.sh
./scripts/test-launch-gate-e2e.sh
./scripts/test-launch-gate-e2e.sh --no-probe
./scripts/test-real-login-vm-guard.sh
python3 -I -m unittest discover -s tests -p 'test_*.py'
./scripts/test-upgrade-recovery.sh
```

Tests cover interface states, the login pill, the corner menus (mouse, arrows, `Home`/`End`, `Esc`, `Tab`), English/pt-BR copy, user and session catalogs, greetd protocol integration and blocking session launch when the presentation module is unavailable. Protocol and launch tests use headless Cage and a socket fixture, without authenticating real users; without `cage` installed they stop with "Required program is missing".

### Isolated harness

```sh
./scripts/run-isolated-greeter.sh
./scripts/run-isolated-greeter.sh --mock-success
./scripts/run-isolated-greeter.sh --no-session-bus --duration 10
```

The harness opens a nested KWin Wayland instance with its own runtime, socket and D-Bus, using a mock backend. `Ctrl+C` in the terminal exits; logs are saved in `logs/isolated-greeter/`.

### Screenshots

```sh
./scripts/capture-preview.sh
```

Generates interface state images in `docs/screenshots/final/` at 1280×720, 1920×1080, 2560×1440 and 3440×1440. Each state uses a separate preview process. Images are rendered on Qt canvases; this does not change the monitor resolution or replace testing on four physical monitors.

Captures default to pt-BR; `LIMIAR_LANGUAGE=en ./scripts/capture-preview.sh docs/screenshots/en` produces the English set used in this README.

For motion sequences, `LIMIAR_CAPTURE_STATE=wait-at`, `failure-at` or `power-at` with `LIMIAR_CAPTURE_OFFSET` (ms) capture the PAM wait, the failure and the power fade at chosen instants; `LIMIAR_PREVIEW_DELAY` emulates the PAM delay.

## Architecture

| Path | Role |
| --- | --- |
| `greeter/shell.qml` | Production entry point for greetd |
| `shell.qml` | In-session preview entry point |
| `components/GreeterWindow.qml` | Composition, focus, exit and power transitions |
| `components/ClockWindowScene.qml` | Sharp wallpaper, blurred veil and the clock mask |
| `components/LoginPill.qml`, `TopControls.qml` | Login pill and corner controls |
| `components/GlassButton.qml`, `GlassMenu.qml`, `UiIcon.qml`, `UiText.qml` | Glass buttons, menus, icons and text |
| `components/GreeterSystemStatus.qml`, `LiveSystemStatus.qml` | Session name for the corner (production and preview) |
| `components/theme/` | Colour and type tokens (`Theme`) and English/pt-BR copy (`Strings`) |
| `components/KeyboardStatus.qml` | Caps Lock from `/sys/class/leds` and the keyboard layout |
| `components/GreeterController.qml` | Idle, authentication, success and failure states |
| `components/GreetdAuthenticator.qml`, `AuthenticatorBridge.qml` | Authentication, PAM prompts and cancellation |
| `components/GreeterCatalog.qml`, `greeter-model.js` | Users, sessions and last selection |
| `components/SessionLaunchPolicy.qml`, `SessionLaunchGate.qml` | Administrative policy and session launch gating |
| `presentation/` | C++ module that confirms final-frame presentation through `wp_presentation` |
| `handoff/` | Hyprland's first frame with the same sharp wallpaper |
| `assets/` | Bricolage Grotesque typeface (OFL), icons and grain texture |
| `system/`, `packaging/arch/` | Session catalog, configuration, hooks and package |
| `harness/`, `tests/`, `vm/` | Mocks, tests and disposable VM tools |

The greeter reads a root-written catalog at `/var/lib/limiar-greeter/sessions.json`; session commands do not come from the authentication field. Launch happens exactly once, after presentation of the final frame (the sharp wallpaper, or the pastel gradient without one) is confirmed. If the presentation module is missing or confirmation fails, launch remains blocked.

## Compatibility and documentation

The 1.0 target is the **owner's existing Arch Linux x86_64 / Wayland workstation with one monitor**. Other GPUs, physical multi-monitor/hotplug setups, mixed-monitor scaling and other distributions are outside this release's support scope. These are not outstanding release tasks. X11 sessions from `/usr/share/xsessions` are not offered.

- [Installation, maintenance and version 0.9 results](docs/INSTALL_0.9.md)
- [Real login and boot validation in a VM — 0.8](docs/REAL_LOGIN_VM_0.8.md)
- [greetd protocol integration — 0.7](docs/GREETD_PROTOCOL_0.7.md)
- [Isolated Wayland harness — 0.6](docs/ISOLATED_GREETER_HARNESS_0.6.md)
- [Authentication and session launch architecture — 0.5](docs/REAL_LOGIN_ARCHITECTURE_0.5.md)
- ["Window clock" visual system](DESIGN.md) (in Portuguese)

Numbered reports preserve the context of each development stage and describe the visuals of their time (the orbital planet shader, since replaced by the window clock); the authentication and launch architecture they document still applies. To recover previous versions, use Git history; local snapshots in `backups/` are not distributed.

## Release checks and artifacts

```sh
./scripts/check-release.sh
./scripts/build-release.sh
```

Run as a regular user with the dependencies declared in the PKGBUILD, plus
`base-devel`, `git`, `ripgrep` and `dbus` for the checks. Interactive nested
previews additionally need KWin.
The release builder requires a clean Git checkout. It archives the exact
commit, builds the Arch package from that snapshot, checks its contents and
executes the packaged presentation gate against an IPC fixture. `dist/`
contains the source archive, package and SHA-256 checksums. Source archives are
deterministic per commit; binary builds record the rolling Arch toolchain in
`.BUILDINFO`. No package is installed by these commands.

GitHub Actions runs these checks on main, pull requests and version tags,
retaining the artifacts. Interactive nested harness runs additionally need
KWin; automated protocol tests use Cage headless and do not need a desktop.
AUR packaging and other distributions are outside this release workflow.

- [Release notes](CHANGELOG.md)
- [Compatibility matrix and output/keyboard configuration](docs/COMPATIBILITY.md)
- [Qt upgrades, text fallback and recovery](docs/UPGRADE_RECOVERY.md)

## License

Original code and assets are available under the [MIT license](LICENSE).
The bundled Bricolage Grotesque typeface is under the SIL Open Font License
(`assets/fonts/OFL.txt`). System dependencies and fonts retain their respective licenses.
