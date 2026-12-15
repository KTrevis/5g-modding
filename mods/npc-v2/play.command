#!/bin/sh
set -eu
cd "$(dirname "$0")"
mod=$PWD
cd ../..
exec ./eidos/tools/play-mods.sh "$mod" "$@"
