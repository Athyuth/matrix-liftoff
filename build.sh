#!/bin/bash
set -euo pipefail
if [[ $# != 1 || ! -f "$1" ]]; then
  echo 'Usage: ./build.sh /path/to/loop.mp4' >&2
  exit 2
fi
movie="$(cd "$(dirname "$1")" && pwd)/$(basename "$1")"
cd "$(dirname "$0")"
stage=$(mktemp -d /private/tmp/MatrixLiftoff.XXXXXX)
trap 'rm -rf "$stage"' EXIT
app="$stage/MatrixLiftoff.app"
mkdir -p "$app/Contents/"{MacOS,Resources} build
cp -X Info.plist "$app/Contents/"
cp -X "$movie" "$app/Contents/Resources/Flight.mp4"
xcrun clang -Wall -O2 -fobjc-arc -mmacosx-version-min=13 \
  -framework Cocoa -framework AVFoundation -framework QuartzCore \
  -framework CoreMedia -framework IOKit Sources/Flight.m -o "$app/Contents/MacOS/Flight"
codesign --force --sign - "$app"
codesign --verify --strict --deep "$app"
dest=build/MatrixLiftoff.app
if [[ -e "$dest" ]]; then
  echo "Move the previous $dest before rebuilding." >&2
  exit 1
fi
cp -RX "$app" "$dest"
codesign --verify --deep "$dest"
echo "Built $dest"
