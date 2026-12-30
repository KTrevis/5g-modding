#!/bin/zsh
set -e
cd "${0:A:h}/../../pokemaps"
if [[ ! -f atlas/catalog.js || ! -f atlas/interiors.js ]]; then
  uv run import_maps.py
fi
open index.html
