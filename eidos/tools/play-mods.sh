#!/bin/sh
# Run from the monorepo root with a semicolon-separated list of mod paths.
set -eu
mods=$1
shift
# Scripted captures still need the renderer. Keep interactive launches visible.
# T3 Code also sets its thread ID in the user's shared terminal.
if [ "${EIDOS_WINDOW_VISIBLE:-}" != 1 ] && {
    [ -n "${EIDOS_UI_SCRIPT:-}${CODEX_THREAD_ID:-}${CLAUDECODE:-}" ] ||
    { [ -n "${T3CODE_THREAD_ID:-}" ] && [ "${TERM_PROGRAM:-}" != t3code ]; }
}; then
    export EIDOS_WINDOW_HIDDEN=1
fi
# SDL can activate the macOS application even when its window is hidden.
if [ "${EIDOS_WINDOW_HIDDEN+x}" = x ]; then
    export SDL_MAC_BACKGROUND_APP=1
fi
game=${GAME:-}
if [ -z "$game" ]; then
    game=$(python3 ./eidos/tools/play_build.py)
fi
data=${DATA:-"$HOME/Library/Application Support/eidos/extract/data"}
[ -x "$game" ] || { echo "Eidos binary missing or not executable: $game" >&2; exit 1; }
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
    printf '[layout]\nui_theme = kosmos\n[controls]\nrun_mode = toggle\n[extras]\nbattle_models = 2\n' > "$profile/settings.ini"
fi
"$game" --window --windowed --layout one --volume 0 --profile-dir "$profile" \
    --data-root "$data" --mod "$mods" "$@"
