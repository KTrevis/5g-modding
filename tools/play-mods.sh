#!/bin/sh
# Run from the Eidos root with a semicolon-separated list of mod paths.
set -eu
mods=$1
shift
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
game=${GAME:-"$PWD/build-npc/host/eidos"}
save=${SAVE:-"$main/build-play/profile/saves/pokeblack.sav"}
data=${DATA:-"$HOME/Library/Application Support/eidos/extract/data"}
profile=$(mktemp -d "${TMPDIR:-/tmp}/eidos-mods.XXXXXX")
trap 'rm -rf "$profile"' EXIT
mkdir "$profile/saves"
cp "$save" "$profile/saves/pokeblack.sav"
printf '[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n' > "$profile/settings.ini"
for frame in $(seq 40 35 530); do set -- "$@" --press "A@$frame:4"; done
"$game" --window --windowed --layout one --volume 0 --profile-dir "$profile" \
    --data-root "$data" --mod "$mods" "$@"
