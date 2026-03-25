#!/bin/bash
# Build "Extract iPhone Audio.app" from source
# Requires: macOS with Xcode command line tools

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="Extract iPhone Audio"
BUILD_DIR="$SCRIPT_DIR/build"

echo "Building $APP_NAME..."

# Clean
rm -rf "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

# Compile Swift binary
echo "  Compiling Swift..."
swiftc -O \
    -o "$BUILD_DIR/extract_iphone_audio" \
    "$SCRIPT_DIR/extract_iphone_audio.swift" \
    -framework AVFoundation -framework CoreMedia

# Build AppleScript app
echo "  Building app bundle..."
osacompile -o "$BUILD_DIR/$APP_NAME.app" "$SCRIPT_DIR/app.applescript"

# Copy binary into app bundle
cp "$BUILD_DIR/extract_iphone_audio" "$BUILD_DIR/$APP_NAME.app/Contents/MacOS/"
chmod +x "$BUILD_DIR/$APP_NAME.app/Contents/MacOS/extract_iphone_audio"

echo "Done! App is at: $BUILD_DIR/$APP_NAME.app"
