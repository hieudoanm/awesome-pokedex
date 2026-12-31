#!/bin/sh
set -eu

SOURCE=${1:?"usage: make-icon.sh <source.svg> <output.icns>"}
OUTPUT=${2:?"usage: make-icon.sh <source.svg> <output.icns>"}
TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

ICONSET="$TEMP_DIR/AppIcon.iconset"
MASTER="$TEMP_DIR/master.png"
mkdir -p "$ICONSET"

rsvg-convert -w 1024 -h 1024 -o "$MASTER" "$SOURCE"

for entry in \
  icon_16x16.png:16 \
  icon_16x16@2x.png:32 \
  icon_32x32.png:32 \
  icon_32x32@2x.png:64 \
  icon_128x128.png:128 \
  icon_128x128@2x.png:256 \
  icon_256x256.png:256 \
  icon_256x256@2x.png:512 \
  icon_512x512.png:512 \
  icon_512x512@2x.png:1024
do
  file=${entry%%:*}
  size=${entry##*:}
  sips -z "$size" "$size" "$MASTER" --out "$ICONSET/$file" >/dev/null
done

mkdir -p "$(dirname "$OUTPUT")"
iconutil --convert icns "$ICONSET" --output "$OUTPUT"
