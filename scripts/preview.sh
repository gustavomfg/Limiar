#!/usr/bin/env bash
# Preview do tema UMBRA sem deslogar.
#
#   scripts/preview.sh                  # sddm-greeter-qt6 --test-mode (se o sddm estiver instalado)
#   scripts/preview.sh --mock           # harness próprio (qml + API do SDDM simulada)
#   scripts/preview.sh --shots <pasta>  # harness + roteiro de screenshots
#   scripts/preview.sh --wallpaper <arquivo>
#
# Usa uma cópia do tema com theme.conf.user apontando para o wallpaper atual
# do Caelestia, igual ao que umbra-wallpaper-sync faz no sistema.
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
mode=greeter shots="" wall=""
while (($#)); do
    case $1 in
        --mock) mode=mock ;;
        --shots) mode=mock; shots=$(realpath -m "$2"); shift ;;
        --wallpaper) wall=$(realpath "$2"); shift ;;
        -h|--help) sed -n '2,10p' "$0"; exit 0 ;;
        *) echo "opção desconhecida: $1" >&2; exit 2 ;;
    esac
    shift
done

if [[ -z $wall ]]; then
    cur="${XDG_STATE_HOME:-$HOME/.local/state}/caelestia/wallpaper/current"
    [[ -r $cur ]] && wall=$(readlink -f "$cur")
fi

stage=$(mktemp -d "${TMPDIR:-/tmp}/umbra-preview.XXXXXX")
trap 'rm -rf "$stage"' EXIT
cp -r "$root/sddm/umbra/." "$stage/"
printf '[General]\nbackground=%s\n' "$wall" > "$stage/theme.conf.user"

greeter=$(command -v sddm-greeter-qt6 || true)
if [[ $mode == greeter && -n $greeter ]]; then
    "$greeter" --test-mode --theme "$stage"
    exit
fi
[[ $mode == greeter ]] && echo "sddm-greeter-qt6 não encontrado; usando o harness (--mock)." >&2

qml=$(command -v qml6 || echo /usr/lib/qt6/bin/qml)
args=(--theme "$stage" --wallpaper "$wall")
[[ -n $shots ]] && { mkdir -p "$shots"; args+=(--shots "$shots"); }
QT_FORCE_STDERR_LOGGING=1 "$qml" "$root/preview/Harness.qml" -- "${args[@]}"
