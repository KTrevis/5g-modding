#!/bin/sh
set -eu
cd "$(dirname "$0")/../../kenon"
export PATH="$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
if [ ! -x node_modules/.bin/tauri ] || [ ! -d node_modules/three ]; then
    npm ci --allow-remote=root --no-audit --no-fund
fi
if [ "${1:-}" = "--dev" ]; then
    exec npm run tauri dev
fi
npm run tauri build -- --debug --no-bundle
exec ./target/debug/kenon
