#!/usr/bin/env bash
# Inspect the actual package, then exercise its QML/plugin with a fixture.
set -euo pipefail
project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
package="${1:?Usage: check-package.sh PACKAGE.pkg.tar.zst}"
work="$(mktemp -d)"
trap 'rm -r -- "$work"' EXIT
bsdtar -xf "$package" -C "$work"
share="$work/usr/share/limiar-greeter"
module="$work/usr/lib/qt6/qml/Limiar/Presentation"
for file in shell.qml components/GreetdAuthenticator.qml components/GreeterSystemStatus.qml components/SessionLaunchGate.qml components/ClockWindowScene.qml assets/fonts/BricolageGrotesque-ExtraBold.ttf; do
    test -s "$share/$file"
done
for helper in limiar-greeter-start limiar-greeter-check limiar-greeter-update limiar-recovery-session limiar-greeter-sessions; do
    test -x "$work/usr/lib/limiar-greeter/$helper"
done
test -x "$work/usr/bin/limiar-wallpaper"
for unit in service path timer; do
    test -s "$work/usr/lib/systemd/user/limiar-wallpaper.$unit"
done
test -s "$module/qt-version"
test -x "$work/usr/src/limiar-greeter/scripts/build-presentation-probe.sh"
for source in plugin.cpp presentationprobe.cpp presentationprobe.h qmldir; do
    test -s "$work/usr/src/limiar-greeter/presentation/$source"
done
grep -q 'limiar-greeter-update --hook' "$work/usr/share/libalpm/hooks/limiar-greeter-check.hook"
cmp "$project_root/LICENSE" "$work/usr/share/licenses/limiar-greeter/LICENSE"
if find "$share" -type f | grep -Eq 'Preview|Mock|Harness|E2EDriver'; then
    echo 'FAIL: a development adapter was packaged' >&2; exit 1
fi
grep -q 'previewShortcutsEnabled: false' "$share/shell.qml"
grep -q 'limiar-greeter-start' "$work/etc/limiar-greeter/greetd.toml"
grep -q 'plymouth quit --retain-splash' "$work/usr/lib/systemd/system/plymouth-quit.service.d/limiar-greeter.conf"
"$project_root/system/limiar-greeter-check" --module-dir "$module"
LIMIAR_TEST_INSTALL_ROOT="$work" "$project_root/scripts/test-launch-gate-e2e.sh"
LIMIAR_TEST_INSTALL_ROOT="$work" "$project_root/scripts/test-launch-gate-e2e.sh" --no-probe
printf 'PASS: package contents, MIT license, recovery helpers and packaged presentation gate.\n'
