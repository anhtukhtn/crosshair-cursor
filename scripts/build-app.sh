#!/bin/bash
# Builds "build/Crosshair Cursor.app" from the Swift package.
set -euo pipefail
cd "$(dirname "$0")/.."

app="build/Crosshair Cursor.app"

swift build -c release
rm -rf "$app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$(swift build -c release --show-bin-path)/CrosshairCursor" "$app/Contents/MacOS/"
cp Resources/Info.plist "$app/Contents/"
cp Resources/AppIcon.icns "$app/Contents/Resources/"
codesign --force --sign - "$app"

echo "Built: $app"
