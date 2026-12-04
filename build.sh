#!/usr/bin/env bash
# Writes the printable STLs and checks parts for overlaps. Needs openscad (nix shell nixpkgs#openscad).
# Usage: ./build.sh [monitor|case]   (default: both)
set -eu
cd "$(dirname "$0")"
build() {
  local f=$1; shift
  for p in "$@"; do openscad -q -o "stl/$f-$p.stl" -D "part=\"$p\"" "$f.scad"; done
  for c in $(grep -oE 'part=="clash_[a-z_]+' "$f.scad" | cut -d'"' -f2); do
    t=$(mktemp --suffix=.stl)
    openscad -o "$t" -D "part=\"$c\"" "$f.scad" >"$t.log" 2>&1 || true
    if grep -q "is empty" "$t.log"; then echo "ok     $f $c"
    elif [ -s "$t" ]; then echo "CLASH  $f $c"; grep -E 'vertex' "$t" | sort -u | head -4
    else echo "ERROR  $f $c"; cat "$t.log"; fi
    rm -f "$t" "$t.log"
  done
}
case ${1:-both} in monitor|both) build monitor knobs badge bezel centered_bezel centered_frame shell stand keyboard_stand small_keyboard_stand;; esac
case ${1:-both} in case|both) build case tray base;; esac
