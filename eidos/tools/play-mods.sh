#!/bin/sh
# Run from the monorepo root with a semicolon-separated list of mod paths.
set -eu
echo "Resolving mod dependencies…" >&2
mods=$(python3 "$(dirname "$0")/resolve_mods.py" "$1")
shift
# Only the repository's Kanto campaign uses the generated HeartGold inputs.
case ";$mods;" in
    *";$PWD/mods/kanto;"*|*";mods/kanto;"*|*";./mods/kanto;"*) ./scripts/assets/game-assets prepare ;;
esac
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
echo "Preparing game profile…" >&2
if [ -n "${SAVE:-}" ]; then
    # An explicit demo save is always disposable.
    profile=$(mktemp -d "${TMPDIR:-/tmp}/eidos-mods.XXXXXX")
    trap 'rm -rf "$profile"' EXIT
    mkdir "$profile/saves"
    cp "$SAVE" "$profile/saves/pokeblack.sav"
    # Opt in to restoring sidecars for a restart test, always on a private copy.
    if [ -n "${EIDOS_TEST_MOD_SAVES:-}" ]; then
        cp -R "$EIDOS_TEST_MOD_SAVES" "$profile/saves/mods"
    fi
    if [ -z "${EIDOS_UI_SCRIPT:-}" ]; then
        export EIDOS_UI_SCRIPT="$profile/boot.txt"
        printf 'mash field A 35\nplay\n' > "$EIDOS_UI_SCRIPT"
    fi
else
    profile="$PWD/profiles/play"
    mkdir -p "$profile/saves"
fi
# Only unattended, disposable sessions need to bypass first-run prompts.
# Eidos applies the active mods' defaults after resolving their load order.
if [ -n "${SAVE:-}" ] && [ "${EIDOS_WINDOW_HIDDEN:-}" = 1 ]; then
    printf '[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n' > "$profile/settings.ini"
    # Display-rate benchmarks can query the refresh rate before the first
    # scripted input. Set the swap policy before the window is created.
    if [ "${EIDOS_TEST_NO_VSYNC:-}" = 1 ]; then
        printf '[display]\nvsync = off\n' >> "$profile/settings.ini"
    fi
fi
echo "Launching Eidos…" >&2
"$game" --window --windowed --layout one --volume 0 --profile-dir "$profile" \
    --data-root "$data" --mod "$mods" "$@"
