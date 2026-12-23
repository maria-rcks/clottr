#!/bin/bash
# Links and signs clottr.app next to this script. A number as argument becomes the build number:
#   ./link.sh 2   makes an update, to see whether macOS keeps the permission
set -eu
cd "$(dirname "$0")"
app=clottr.app/Contents
rm -rf clottr.app; mkdir -p $app/MacOS $app/Resources
cp Info.plist $app/
plutil -replace CFBundleVersion -string "${1:-1}" $app/Info.plist
clang -O2 -mmacosx-version-min=15.0 -Wl,-dead_strip parts/*.o -lobjc \
  -framework AppKit -framework Carbon -framework CoreMedia -framework CoreVideo \
  -framework CoreGraphics -framework ImageIO -framework IOSurface -framework VideoToolbox -framework QuartzCore -framework ScreenCaptureKit -o $app/MacOS/clottr
strip -x $app/MacOS/clottr
# The requirement names the app instead of this one build, so that macOS can recognise the next build.
codesign --force --sign - --identifier dev.clottr.app -r='designated => identifier "dev.clottr.app"' clottr.app
codesign -d -r- clottr.app 2>&1 | tail -n 1
