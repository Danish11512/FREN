#!/bin/bash
# Build & run FREN on an iOS simulator
set -euo pipefail

cd "$(dirname "$0")"

PRODUCT="FREN"
DERIVED=".build"

# Pick iPhone simulator device
DEVICE=$(xcrun simctl list devices available 2>/dev/null | grep -v 'unavailable' | grep -E 'iPhone 17 Pro ' | head -1 | grep -oE '[A-F0-9-]{36}' | head -1)
if [ -z "$DEVICE" ]; then
  DEVICE=$(xcrun simctl list devices available 2>/dev/null | grep -E '^    iPhone' | head -1 | grep -oE '[A-F0-9-]{36}' | head -1)
fi
echo "📱 Device: $DEVICE"

# Boot simulator if needed
STATE=$(xcrun simctl list devices 2>/dev/null | grep "$DEVICE" | grep -o 'Booted\|Shutdown')
if [ "$STATE" != "Booted" ]; then
  echo "🔌 Booting..."
  xcrun simctl boot "$DEVICE"
fi

# Build (produces FREN binary in Debug-iphonesimulator)
echo "🔨 Building..."
xcrun xcodebuild -scheme "$PRODUCT" -destination "id=$DEVICE" -derivedDataPath "$DERIVED" clean build 2>&1 | tail -2

# Create .app bundle from the raw binary
BINARY="$DERIVED/Build/Products/Debug-iphonesimulator/$PRODUCT"
APP_BUNDLE="$DERIVED/Build/Products/Debug-iphonesimulator/${PRODUCT}.app"
mkdir -p "$APP_BUNDLE"
cp "$BINARY" "$APP_BUNDLE/$PRODUCT"

# Minimal Info.plist for the .app bundle
cat > "$APP_BUNDLE/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN"
  "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$PRODUCT</string>
    <key>CFBundleIdentifier</key>
    <string>com.example.$PRODUCT</string>
    <key>CFBundleName</key>
    <string>$PRODUCT</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSRequiresIPhoneOS</key>
    <true/>
    <key>UILaunchStoryboardName</key>
    <string>LaunchScreen</string>
</dict>
</plist>
PLIST

# Install & launch
echo "🚀 Launching..."
xcrun simctl install "$DEVICE" "$APP_BUNDLE"
xcrun simctl launch "$DEVICE" "com.example.$PRODUCT"

# Open Simulator so user can see it
open -a Simulator 2>/dev/null || true

echo "✅ Done — $PRODUCT running on simulator"
