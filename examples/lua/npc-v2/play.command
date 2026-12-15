#!/bin/sh
# Lance uniquement cette démo sur une copie de la sauvegarde locale.
set -eu
cd "$(dirname "$0")"
mod=$PWD
cd ../../..
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
game=${GAME:-"$PWD/build-npc/host/eidos"}
save=${SAVE:-"$main/build-play/profile/saves/pokeblack.sav"}
data=${DATA:-"$HOME/Library/Application Support/eidos/extract/data"}
profile=$(mktemp -d "${TMPDIR:-/tmp}/eidos-npc.XXXXXX")
trap 'rm -rf "$profile"' EXIT
mkdir "$profile/saves"
cp "$save" "$profile/saves/pokeblack.sav"
printf '[layout]\nui_theme = kosmos\n[extras]\nbattle_models = 2\n' > "$profile/settings.ini"
for frame in $(seq 40 35 530); do set -- "$@" --press "A@$frame:4"; done
"$game" --window --windowed --layout one --volume 0 --profile-dir "$profile" \
    --data-root "$data" --mod "$mod" "$@"
