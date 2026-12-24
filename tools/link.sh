#!/bin/bash
# Links and signs clottr.app and clottr-test.app next to this script. A number as argument becomes the
# build number:
#   ./link.sh 2   makes an update, to see whether macOS keeps the permission
set -eu
cd "$(dirname "$0")"
frameworks="$(printf -- '-framework %s ' AppKit Carbon CoreGraphics CoreMedia CoreText CoreVideo ImageIO IOSurface QuartzCore ScreenCaptureKit ServiceManagement VideoToolbox)"
# clottr loads Vision only when it reads text, so it isn't among the frameworks above.
clang -mmacosx-version-min=15.0 messages.m $frameworks -framework Foundation -framework Vision -framework CoreImage -o messages
./messages messages.txt

# The requirement names the app instead of this one build, so that macOS can recognise the next build.
# The test program goes by the same name, so that both share one permission.
make() {
  app=$1.app/Contents
  rm -rf "$1.app"; mkdir -p $app/MacOS $app/Resources
  cp Info.plist $app/; cp clottr.icns $app/Resources/
  plutil -replace CFBundleVersion -string "$2" $app/Info.plist
  plutil -replace CFBundleExecutable -string "$1" $app/Info.plist
  # Only clottr itself offers to open pictures.
  [ "$1" = clottr ] || plutil -remove CFBundleDocumentTypes $app/Info.plist
  clang -O2 -mmacosx-version-min=15.0 -Wl,-dead_strip "$1"/*.o -lobjc $frameworks -o $app/MacOS/$1
  strip -x $app/MacOS/$1
  codesign --force --sign - --identifier dev.clottr.app -r='designated => identifier "dev.clottr.app"' "$1.app"
}
make clottr "${1:-1}"
make clottr-test "${1:-1}"
size=$(find clottr.app -type f -exec stat -f %z {} + | awk '{s += $1} END {print s}')
echo "clottr.app: $size bytes, at most 640000, $(du -sk clottr.app | cut -f1) KB as du counts"
[ "$size" -le 640000 ] || { echo "FAIL  clottr.app is too large"; exit 1; }
codesign -d -r- clottr.app 2>&1 | tail -n 1
# Last, so that both programs are there even if a header has changed.
python3 functions.py check functions.txt
