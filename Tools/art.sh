#!/bin/bash
set -eu
cd "$(dirname "$0")/.."
mkdir -p .work
xcrun --sdk macosx clang++ -std=c++17 -O3 Tools/Art.cpp -framework CoreFoundation -framework CoreGraphics -framework ImageIO -o .work/art
.work/art
for name in Muse Warm Flirt Play Calm Star; do
  d="App/Assets.xcassets/$name.imageset"
  mkdir -p "$d"
  cp .work/$name.png "$d"
  echo "{\"images\":[{\"filename\":\"$name.png\",\"idiom\":\"universal\",\"scale\":\"1x\"}],\"info\":{\"version\":1,\"author\":\"xcode\"}}" > "$d/Contents.json"
done
cp .work/Icon.png App/Assets.xcassets/AppIcon.appiconset
