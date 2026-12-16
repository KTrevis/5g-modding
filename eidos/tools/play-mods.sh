#!/bin/sh
# Run from the monorepo root with a semicolon-separated list of mod paths.
set -eu
mods=$1
shift
game=${GAME:-"$PWD/eidos/build-play/run/host/eidos"}
if [ -z "${GAME:-}" ] && [ ! -x "$game" ]; then
    game="$PWD/eidos/build-npc/host/eidos"
fi
data=${DATA:-"$HOME/Library/Application Support/eidos/extract/data"}
[ -x "$game" ] || { echo "Compile Eidos dans ce worktree ou définis GAME." >&2; exit 1; }
if [ -n "${SAVE:-}" ]; then
    # An explicit demo save is always disposable.
    profile=$(mktemp -d "${TMPDIR:-/tmp}/eidos-mods.XXXXXX")
    trap 'rm -rf "$profile"' EXIT
    mkdir "$profile/saves"
    cp "$SAVE" "$profile/saves/pokeblack.sav"
    for frame in $(seq 40 35 530); do set -- "$@" --press "A@$frame:4"; done
else
    profile="$PWD/profiles/play"
    mkdir -p "$profile/saves"
fi
if [ ! -e "$profile/settings.ini" ]; then
    printf '[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n' > "$profile/settings.ini"
fi
"$game" --window --windowed --layout one --volume 0 --profile-dir "$profile" \
    --data-root "$data" --mod "$mods" "$@"
