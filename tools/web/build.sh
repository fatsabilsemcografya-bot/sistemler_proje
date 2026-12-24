#!/bin/sh
# Kullanım: GODOT=/yol/godot tools/web/build.sh hedef_klasör   (web dışa aktarma şablonları kurulu olmalı)
set -e
out=$(mkdir -p "$1" && cd "$1" && pwd)
cd "$(dirname "$0")/../.."
"${GODOT:-godot}" --headless --export-release Web "$out/index.html"
split -b 20000000 -d "$out/index.wasm" "$out/engine-"
rm "$out/index.wasm"
list=""
for f in "$out"/engine-??; do mv "$f" "$f.bin"; list="$list'$(basename "$f").bin',"; done
sed -i "s|/\*PARTS\*/\[\]|[$list]|" "$out/index.html"
