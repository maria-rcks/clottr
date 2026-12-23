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
# Blood spells one of LLVM's own functions as LLVM 19 does. An older clang doesn't know it and leaves a call.
if [ "$(clang -dumpversion | cut -d. -f1)" -lt 19 ]; then sed -i 's/@llvm\.eh\.typeid\.for\.p0(/@llvm.eh.typeid.for(/g' "$w"/ir/*.ll; fi
# Files with code that runs for every pixel are made fast, all others small.
small=$(printf %s "$f" | sed 's/-O3/-Oz/')
hot='^define .*blood\$core_core\.(pack|filter_line|draw|painted|blur|framed)[$_]'
for l in "$w"/ir/*.ll; do
  if grep -qE "$hot" "$l"; then echo "$f -c $l"; else echo "$small -c $l"; fi
done | xargs -P "$(nproc)" -L 1 sh -c 'for l; do :; done; clang "$@" -o "$0/$(basename "$l" .ll).o"' "$out/parts"
cp logo/clottr.icns "$out/"
# A trial link, to see the size and check everything that is asked of macOS.
{
  ld64.lld -arch arm64 -platform_version macos 15.0 15.0 -dead_strip -x -undefined dynamic_lookup "$out"/parts/*.o -o "$w/clottr"
  python3 tools/messages.py app/sys.blood "$out/messages.txt" "$out"/parts/*.o -- "$w/clottr"
  size=$(($(stat -c %s "$w/clottr") + $(stat -c %s "$out/clottr.icns")))
  echo "about $size bytes in the app, at most 600000"
  [ "$size" -le 600000 ] || { echo "FAIL  too large"; exit 1; }
}
cp tools/link.sh tools/run.sh tools/messages.m tools/check-png.py tools/Info.plist "$out/"
cp "$w/ir/MANIFEST.txt" "$out/parts/"
du -sh "$out"
