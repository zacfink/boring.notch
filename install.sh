#!/bin/bash
# Build this fork, sign it ad hoc (no hardened runtime, so the bundled frameworks load), install over /Applications.
set -euo pipefail
cd "$(dirname "$0")"
xcodebuild -project boringNotch.xcodeproj -scheme boringNotch -configuration Release -derivedDataPath build \
  CODE_SIGN_IDENTITY="-" DEVELOPMENT_TEAM="" ENABLE_HARDENED_RUNTIME=NO build | grep -E "error:|BUILD (SUCCEEDED|FAILED)"
NEW="build/Build/Products/Release/Boring Notch.app" A=/Applications/boringNotch.app
ENT=$(mktemp)
STAGE=$(mktemp -d)
trap 'rm -rf "$ENT" "$STAGE"' EXIT
STAGED="$STAGE/boringNotch.app"
ditto "$NEW" "$STAGED"
codesign -d --entitlements :- "$NEW" > "$ENT" 2>/dev/null
find "$STAGED/Contents/Frameworks" -maxdepth 1 -name "*.framework" -exec codesign --force --deep -s - {} \;
codesign --force -s - "$STAGED/Contents/XPCServices/"*.xpc
codesign --force -s - --entitlements "$ENT" "$STAGED"
pkill -9 -f "$A/Contents/MacOS" || true
rm -rf "$A" && ditto "$STAGED" "$A"
open "$A"
