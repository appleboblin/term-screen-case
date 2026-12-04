#!/usr/bin/env bash
# Renders the README's pictures (../images) from dongle-housing.html. Needs chromium, nix and internet.
set -eu
cd "$(dirname "$0")"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
cap() { # name width height script
  { echo '<!doctype html><meta charset=utf-8><style>body{margin:0}</style>'; cat dongle-housing.html
    echo "<style>:root{padding:0!important}main{max-width:none;padding:0!important;display:block}main>*:not(#view){display:none!important}#view{height:100vh!important;min-height:0;border-radius:0}html,body,#view{overflow:hidden;background:transparent!important}</style><script>shot.value='0';$4;colour()</script>"; } > "$t/p.html"
  timeout 90 chromium --headless=new --default-background-color=00000000 --force-device-scale-factor=2 \
    --use-gl=angle --use-angle=swiftshader --enable-unsafe-swiftshader --window-size="$2,$3" \
    --virtual-time-budget=2500 --user-data-dir="$t/chrome" --screenshot="$t/$1.png" "file://$t/p.html" 2>/dev/null
}
cap monitor 900 640 "C.fov=26;az=-1.05;el=.4"
cap parts 900 640 "C.fov=27;ex.value=20;az=-.85;el=.3"
cap back 900 640 "C.fov=26;az=1.95;el=.35;xiao.material.color.set('#8d929b')"
for c in blend nes modelm bbc; do cap "c-$c" 440 420 "C.fov=24;pb.value='$c';az=-1.2;el=.4"; done
for k in plain small large; do cap "s-$k" 440 420 "C.fov=25;kb.value='$k';az=-1.1;el=.42"; done
export t
nix shell nixpkgs#imagemagick -c bash -euc '
  o="-define png:color-type=6"
  magick $t/monitor.png -resize 1400x $o ../images/monitor.png
  for p in parts back; do magick $t/$p.png -resize 1100x $o ../images/$p.png; done
  magick $t/c-{blend,nes,modelm,bbc}.png -background none -resize 480x +append $o ../images/colours.png
  magick $t/s-{plain,small,large}.png -background none -resize 560x +append $o ../images/stands.png'
