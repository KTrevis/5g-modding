#!/bin/sh
set -eu
cd "$(dirname "$0")"
mod=$PWD
cd ../..
exec ./tools/play-mods.sh "$mod" "$@"
