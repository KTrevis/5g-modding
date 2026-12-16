#!/bin/sh
set -eu
cd "$(dirname "$0")"
mod=$PWD
cd ../..
main=$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")
export SAVE=${SAVE:-"$main/eidos/build-play/profile/saves/pokeblack.sav"}
exec ./eidos/tools/play-mods.sh "$mod" "$@"
