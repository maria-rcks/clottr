#!/bin/bash
# clottr for a Mac with Apple silicon, in two halves.
#   on Linux:   tools/build-mac.sh DIR     compiles it and leaves DIR ready to copy
#   on the Mac: DIR/link.sh                links DIR/clottr.app and signs it
# The Mac needs Apple's command line tools. Nothing is installed.
set -eu
out=$(realpath -m "$1")
cd "$(dirname "$0")/.."
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
rm -rf "$out"; mkdir -p "$out/parts"
blood build clottr.main --target macos-arm64 --emit ir -o "$w/ir" >/dev/null
# Blood 0.0.19 lets clang merge the slots that hold selectors into one block. Apple's linker sorts them, and
# messages then go out under the wrong name. Fixed in Blood after 0.0.19 (#1460).
f="$(sed -n 's/^cflags: //p' "$w/ir/MANIFEST.txt") -mno-global-merge"
ls "$w"/ir/*.ll | xargs -P "$(nproc)" -I{} sh -c "clang -c $f \$1 -o $out/parts/\$(basename \$1 .ll).o" _ {}
python3 tools/icon.py logo/clottr.svg "$out/clottr.icns"
# A trial link, only to see the size and find symbols of our own that are missing or there twice.
if command -v ld64.lld >/dev/null; then
  ld64.lld -arch arm64 -platform_version macos 15.0 15.0 -dead_strip -x -undefined dynamic_lookup "$out"/parts/*.o -o "$w/clottr"
  python3 tools/messages.py app/sys.blood "$out/messages.txt" "$out"/parts/*.o -- "$w/clottr"
  if llvm-nm -u "$w/clottr" 2>/dev/null | grep -E "clottr_|blood\\$"; then echo "FAIL  symbols of our own are missing"; exit 1; fi
  size=$(($(stat -c %s "$w/clottr") + $(stat -c %s "$out/clottr.icns")))
  echo "about $size bytes in the app, at most 600000"
  [ "$size" -le 600000 ] || { echo "FAIL  too large"; exit 1; }
fi
cp tools/link.sh tools/run.sh tools/messages.m tools/Info.plist "$out/"
cp "$w/ir/MANIFEST.txt" "$out/parts/"
du -sh "$out"
