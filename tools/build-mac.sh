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
f=$(sed -n 's/^cflags: //p' "$w/ir/MANIFEST.txt")
ls "$w"/ir/*.ll | xargs -P "$(nproc)" -I{} sh -c "clang -c $f \$1 -o $out/parts/\$(basename \$1 .ll).o" _ {}
cp tools/link.sh tools/run.sh tools/Info.plist "$out/"
cp "$w/ir/MANIFEST.txt" "$out/parts/"
du -sh "$out"
