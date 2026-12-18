#!/usr/bin/env bash
set -euo pipefail

project_root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
# Prefer Qt 6's runner: /usr/bin/qmltestrunner may be Qt 5's (qt5-declarative),
# which cannot load these tests and exits 1 without a word.
runner=""
if [[ -x /usr/lib/qt6/bin/qmltestrunner ]]; then
    runner=/usr/lib/qt6/bin/qmltestrunner
else
    runner="$(command -v qmltestrunner6 || command -v qmltestrunner || true)"
fi

if [[ -z "$runner" ]]; then
    printf 'Qt QML Test Runner (qmltestrunner) is required to run the state tests.\n' >&2
    exit 127
fi

cd "$project_root"
env -u GREETD_SOCK \
    QML_IMPORT_PATH="${QML_IMPORT_PATH:-/usr/lib/qt6/qml}" \
    QT_QPA_PLATFORM=offscreen \
    "$runner" -input tests -platform offscreen
