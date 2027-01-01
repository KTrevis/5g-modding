#!/bin/sh
set -eu
cd "$(dirname "$0")/../.."
if [ -z "${KANTO_INPUTS:-}" ]; then
    ./scripts/assets/game-assets prepare
fi
data="$PWD/extract/black/raw"
python3 eidos/tools/build64.py --web --build-dir build-web --fetch \
    --aletheia-root "$PWD/aletheia" --data-root "$data"
opt=$(python3 eidos/tools/fetch_wasm.py --locate --stage web | sed -n 's/^WASM_OPT=//p')
"$opt" build-web/module/eidos_boot.wasm --enable-exception-handling \
    --fpcast-emu --pass-arg=max-func-params@20 -g -o build-web/game.tmp.wasm
mv build-web/game.tmp.wasm build-web/game.wasm
