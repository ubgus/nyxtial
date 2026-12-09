#!/usr/bin/env bash
# Regenerates assets/nixos-spin.gif, the default session GIF: the NixOS snowflake
# (CC-BY 4.0, NixOS Foundation, from nixpkgs#nixos-icons) turning around its
# vertical axis like a coin. Width follows |cos(angle)|; past 90 degrees the back
# shows, mirrored. One full turn loops seamlessly.
# Usage: nix shell nixpkgs#imagemagick nixpkgs#librsvg -c scripts/make-nixos-spin.sh
set -euo pipefail

frames=36 # 4 cs each: 1.44 s per turn at sessionGifSpeed 1
size=256
svg="$(nix build --no-link --print-out-paths nixpkgs#nixos-icons)/share/icons/hicolor/scalable/apps/nix-snowflake.svg"
out="$(dirname "$0")/../assets/nixos-spin.gif"
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT

rsvg-convert -w "$size" -h "$size" "$svg" -o "$tmp/logo.png"
for i in $(seq 0 $((frames - 1))); do
    read -r w flip < <(awk "BEGIN{c=cos(2*3.14159265*$i/$frames); w=int($size*(c<0?-c:c)+0.5); print (w<2?2:w), (c<0)}")
    mirror=()
    [ "$flip" = 1 ] && mirror=(-flop)
    magick "$tmp/logo.png" "${mirror[@]}" -resize "${w}x${size}!" -background none \
        -gravity center -extent "${size}x${size}" "$tmp/f$(printf %02d "$i").png"
done
magick -dispose background -delay 4 -loop 0 "$tmp"/f*.png -layers optimize "$out"
echo "$out"
