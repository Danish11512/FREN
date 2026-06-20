#!/bin/bash
# Rebuild & relaunch FREN (fast path — no clean)
set -euo pipefail
cd "$(dirname "$0")"
PRODUCT="FREN"
DERIVED=".build"
DEVICE=$(xcrun simctl list devices available 2>/dev/null | grep -E 'iPhone 17 Pro ' | grep -oE '[A-F0-9-]{36}' | head -1)

echo "🔨 Building..." && \
xcrun xcodebuild -scheme "$PRODUCT" -destination "id=$DEVICE" -derivedDataPath "$DERIVED" build 2>&1 | tail -1 && \
BINARY="$DERIVED/Build/Products/Debug-iphonesimulator/$PRODUCT" && \
APP_BUNDLE="$DERIVED/Build/Products/Debug-iphonesimulator/${PRODUCT}.app" && \
mkdir -p "$APP_BUNDLE" && \
cp "$BINARY" "$APP_BUNDLE/$PRODUCT" && \
xcrun simctl install "$DEVICE" "$APP_BUNDLE" && \
PID=$(xcrun simctl launch "$DEVICE" "com.example.$PRODUCT" 2>&1 | grep -oE '[0-9]+$') && \
echo "✅ PID $PID"
