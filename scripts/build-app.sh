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

# macOS ties the Accessibility permission to the signature.
# - Apple Development certificate: the permission survives a rebuild.
# - No certificate: the ad hoc signature changes, so each rebuild needs the permission again.
identity="$(security find-identity -v -p codesigning | awk '/Apple Development/ { print $2; exit }')"
codesign --force --sign "${identity:--}" "$app"

echo "Built: $app"
