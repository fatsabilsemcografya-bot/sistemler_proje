#!/bin/sh
# Tarayıcı test sürümünü oluşturur: sh web/build.sh <çıktı klasörü>
# Godot 4.7.2 ve web dışa aktarma şablonları gerekir. Asıl proje dosyaları değişmez.
set -e
root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$1"; out=$(cd "$1" && pwd)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
(cd "$root" && git ls-files -co --exclude-standard | grep -v '^web/' | tar cf - -T -) | tar xf - -C "$tmp"
cp "$root/web/export_presets.cfg" "$root/web/bridge.gd" "$root/web/semboller.ttf" "$tmp/"
printf '\n[autoload]\nBridge="*res://bridge.gd"\n' >> "$tmp/project.godot"
godot --headless --path "$tmp" --import
godot --headless --path "$tmp" --export-release Web "$tmp/oyun.html"
cp "$tmp/oyun.js" "$tmp/oyun.pck" "$tmp"/oyun.audio*.js "$out/"
gzip -9 -c "$tmp/oyun.wasm" > "$out/oyun.wasm.gz"
cp "$root/web/index.html" "$out/index.html"
ls -la "$out"
