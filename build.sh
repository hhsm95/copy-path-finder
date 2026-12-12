#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
BUILD_DIR="$ROOT_DIR/build"
APP_BUNDLE="$BUILD_DIR/CopyPath.app"
APPEX_BUNDLE="$APP_BUNDLE/Contents/PlugIns/CopyPathFinderSync.appex"
SDK_PATH="$(xcrun --show-sdk-path --sdk macosx)"
ARCH="$(uname -m)"
TARGET="${ARCH}-apple-macosx13.0"
SIGN_IDENTITY="${SIGN_IDENTITY:--}"

rm -rf "$BUILD_DIR"
mkdir -p "$APP_BUNDLE/Contents/MacOS"
mkdir -p "$APPEX_BUNDLE/Contents/MacOS"
MODULE_CACHE="$BUILD_DIR/ModuleCache"
mkdir -p "$MODULE_CACHE"

echo "Compilando app anfitriona (CopyPath)..."
swiftc \
    -O \
    -parse-as-library \
    -module-name CopyPath \
    -module-cache-path "$MODULE_CACHE" \
    -target "$TARGET" \
    -sdk "$SDK_PATH" \
    -framework Cocoa \
    -framework FinderSync \
    "$ROOT_DIR/Sources/HostApp/AppDelegate.swift" \
    -o "$APP_BUNDLE/Contents/MacOS/CopyPath"

cp "$ROOT_DIR/Resources/HostApp-Info.plist" "$APP_BUNDLE/Contents/Info.plist"

echo "Compilando extensión de Finder (CopyPathFinderSync)..."
swiftc \
    -O \
    -parse-as-library \
    -module-name CopyPathFinderSync \
    -module-cache-path "$MODULE_CACHE" \
    -target "$TARGET" \
    -sdk "$SDK_PATH" \
    -application-extension \
    -framework Cocoa \
    -framework FinderSync \
    -Xlinker -e -Xlinker _NSExtensionMain \
    "$ROOT_DIR/Sources/FinderSync/FinderSync.swift" \
    -o "$APPEX_BUNDLE/Contents/MacOS/CopyPathFinderSync"

rm -rf "$MODULE_CACHE"

cp "$ROOT_DIR/Resources/FinderSync-Info.plist" "$APPEX_BUNDLE/Contents/Info.plist"

echo "Firmando extensión y app (identidad: $SIGN_IDENTITY)..."
codesign --force --options runtime --sign "$SIGN_IDENTITY" \
    --entitlements "$ROOT_DIR/Resources/Sandbox.entitlements" \
    "$APPEX_BUNDLE"

codesign --force --options runtime --sign "$SIGN_IDENTITY" \
    --entitlements "$ROOT_DIR/Resources/Sandbox.entitlements" \
    "$APP_BUNDLE"

codesign --verify --deep --strict "$APP_BUNDLE"

echo "Listo: $APP_BUNDLE"
