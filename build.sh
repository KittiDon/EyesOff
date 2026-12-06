#!/bin/bash
# Builds EyesOff.app into ~/Applications.
set -euo pipefail

SRC_DIR="$(cd "$(dirname "$0")" && pwd)"
APP="$HOME/Applications/EyesOff.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$SRC_DIR/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>            <string>EyesOff</string>
    <key>CFBundleDisplayName</key>     <string>EyesOff</string>
    <key>CFBundleExecutable</key>      <string>EyesOff</string>
    <key>CFBundleIdentifier</key>      <string>com.kirtan.eyesoff</string>
    <key>CFBundlePackageType</key>     <string>APPL</string>
    <key>CFBundleIconFile</key>        <string>AppIcon</string>
    <key>CFBundleShortVersionString</key> <string>1.0</string>
    <key>CFBundleVersion</key>         <string>1</string>
    <key>LSMinimumSystemVersion</key>  <string>13.0</string>
    <key>LSUIElement</key>             <true/>
    <key>NSHighResolutionCapable</key> <true/>
</dict>
</plist>
PLIST

# Universal binary: runs natively on both Apple Silicon and Intel.
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
for arch in arm64 x86_64; do
    swiftc -O \
        -target "$arch-apple-macosx13.0" \
        -framework Cocoa -framework ServiceManagement \
        -o "$TMP/EyesOff-$arch" \
        "$SRC_DIR/Sources/main.swift"
done
lipo -create "$TMP/EyesOff-arm64" "$TMP/EyesOff-x86_64" \
    -output "$APP/Contents/MacOS/EyesOff"

codesign --force --deep --sign - "$APP"

echo "Built: $APP"
