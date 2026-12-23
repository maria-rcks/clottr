#!/bin/bash
# Links and signs clottr.app next to this script. A number as argument becomes the build number:
#   ./link.sh 2   makes an update, to see whether macOS keeps the permission
set -eu
cd "$(dirname "$0")"
app=clottr.app/Contents
rm -rf clottr.app; mkdir -p $app/MacOS $app/Resources
cp Info.plist $app/
cp clottr.icns $app/Resources/
plutil -replace CFBundleVersion -string "${1:-1}" $app/Info.plist
frameworks="$(printf -- '-framework %s ' AppKit Carbon CoreGraphics CoreMedia CoreVideo ImageIO IOSurface QuartzCore ScreenCaptureKit ServiceManagement VideoToolbox)"
clang -fobjc-arc -mmacosx-version-min=15.0 messages.m $frameworks -framework Foundation -o messages
./messages messages.txt
clang -O2 -mmacosx-version-min=15.0 -Wl,-dead_strip parts/*.o -lobjc $frameworks -o $app/MacOS/clottr
strip -x $app/MacOS/clottr
# The requirement names the app instead of this one build, so that macOS can recognise the next build.
codesign --force --sign - --identifier dev.clottr.app -r='designated => identifier "dev.clottr.app"' clottr.app
size=$(find clottr.app -type f -exec stat -f %z {} + | awk '{s += $1} END {print s}')
echo "clottr.app: $size bytes, at most 600000"
[ "$size" -le 600000 ] || { echo "FAIL  clottr.app is too large"; exit 1; }
codesign -d -r- clottr.app 2>&1 | tail -n 1
