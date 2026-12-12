#!/bin/zsh
set -euo pipefail

DEST_APP="/Applications/CopyPath.app"
APPEX_PATH="$DEST_APP/Contents/PlugIns/CopyPathFinderSync.appex"
BUNDLE_ID="com.hhsm95.CopyPath.FinderSync"

echo "Desactivando y eliminando extensión..."
pluginkit -e ignore -i "$BUNDLE_ID" 2>/dev/null || true
pluginkit -r "$APPEX_PATH" 2>/dev/null || true
rm -rf "$DEST_APP"

echo "Desinstalado. Reinicia Finder si sigue visible: killall Finder"
