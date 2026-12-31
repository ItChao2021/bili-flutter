#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
app="build/macos/Build/Products/Release/bili_flutter.app"
output="build/macos/bili-flutter-macos.dmg"

if [[ ! -x "$app/Contents/MacOS/bili_flutter" ]]; then
  echo "Missing $app executable. Run flutter build macos --release first." >&2
  exit 1
fi

# Keep the existing app signature and framework symlinks intact.
stage=$(mktemp -d)
trap 'rm -r "$stage"' EXIT
mkdir "$stage/image"
ditto "$app" "$stage/image/bili_flutter.app"
ln -s /Applications "$stage/image/Applications"
codesign --verify --deep --strict --verbose=2 "$stage/image/bili_flutter.app"

hdiutil create -volname "Bili-Flutter" -srcfolder "$stage/image" \
  -fs HFS+ -format UDZO "$stage/package.dmg"
hdiutil verify "$stage/package.dmg"
mv "$stage/package.dmg" "$output"
echo "Created $output"
