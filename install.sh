#!/bin/zsh
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
SRC_APP="$ROOT_DIR/build/CopyPath.app"
DEST_APP="/Applications/CopyPath.app"
APPEX_PATH="$DEST_APP/Contents/PlugIns/CopyPathFinderSync.appex"
BUNDLE_ID="com.hhsm95.CopyPath.FinderSync"

if [[ ! -d "$SRC_APP" ]]; then
    "$ROOT_DIR/build.sh"
fi

echo "Instalando en $DEST_APP..."
rm -rf "$DEST_APP"
cp -R "$SRC_APP" "$DEST_APP"

echo "Registrando extensión en LaunchServices y PlugInKit..."
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$DEST_APP"
pluginkit -a "$APPEX_PATH"
pluginkit -e use -i "$BUNDLE_ID"

echo "Estado actual en PlugInKit:"
pluginkit -m -v -i "$BUNDLE_ID"

echo ""
echo "Listo. Si no aparece de inmediato en el clic derecho, reinicia Finder con: killall Finder"
