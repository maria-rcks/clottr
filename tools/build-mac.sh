#!/bin/bash
# clottr for a Mac with Apple silicon, in two halves.
#   on Linux:   tools/build-mac.sh DIR     compiles it and leaves DIR ready to copy
#   on the Mac: DIR/link.sh                links DIR/clottr.app and the test program, and signs them
# The Mac needs Apple's command line tools. Nothing is installed.
set -eu
out=$(realpath -m "$1")
cd "$(dirname "$0")/.."
w=$(mktemp -d); trap 'rm -rf "$w"' EXIT
rm -rf "$out"; mkdir -p "$out"

# compile ENTRY NAME: leaves NAME's objects in DIR/NAME and links them once to check them.
compile() {
  blood build "$1" --target macos-arm64 --emit ir -o "$w/$2-ir" >/dev/null
  mkdir -p "$out/$2"
  # Left alone, clang merges the slots that hold selectors into one block. Apple's linker sorts them, and
  # messages then go out under the wrong name. Blood sets this only when it links by itself (#1460).
  f="$(sed -n 's/^cflags: //p' "$w/$2-ir/MANIFEST.txt") -mno-global-merge"
  # A Blood program that breaks a rule ends with `_exit(101)`. That call goes to app/rescue.blood first, which
  # writes an unsaved picture to disk.
  grep -lF '@_exit(i32 101)' "$w/$2-ir"/*.ll > "$w/$2-ends" || { echo "FAIL  no end found that could save a picture"; exit 1; }
  while read -r l; do
    sed -i 's/@_exit(i32 101)/@clottr_end(i32 101)/' "$l"
    grep -qE '^(define|declare).*@clottr_end\(' "$l" || echo 'declare void @clottr_end(i32)' >> "$l"
  done < "$w/$2-ends"
  # Unwind tables that hold at every call, as Apple's compiler makes them, instead of at every single
  # instruction. Exceptions start at calls. That saves 50 KB.
  sed -i -E '/^attributes #/ s/ uwtable / uwtable(sync) /' "$w/$2-ir"/*.ll
  # Blood spells one of LLVM's own functions as LLVM 19 does. An older clang doesn't know it and leaves a call.
  if [ "$(clang -dumpversion | cut -d. -f1)" -lt 19 ]; then sed -i 's/@llvm\.eh\.typeid\.for\.p0(/@llvm.eh.typeid.for(/g' "$w/$2-ir"/*.ll; fi
  # Files with code that runs for every pixel are made fast, all others small.
  small=$(printf %s "$f" | sed 's/-O3/-Oz/')
  hot='^define .*blood\$core_core\.(pack|filter_line|draw|painted_into|blur|framed_into|lines_into)[$_]'
  for l in "$w/$2-ir"/*.ll; do
    if grep -qE "$hot" "$l"; then echo "$f -c $l"; else echo "$small -c $l"; fi
  done | xargs -P "$(nproc)" -L 1 sh -c 'for l; do :; done; clang "$@" -o "$0/$(basename "$l" .ll).o"' "$out/$2"
  # A trial link, to check everything that is asked of macOS.
  ld64.lld -arch arm64 -platform_version macos 15.0 15.0 -dead_strip -x -undefined dynamic_lookup "$out/$2"/*.o -o "$w/$2"
  python3 tools/messages.py app/sys.blood "$w/$2.txt" "$out/$2"/*.o -- "$w/$2" | sed "s/^/$2: /"
}

# C functions against the headers, here those that every Unix has. link.sh does it with Apple's.
python3 tools/functions.py own app
python3 tools/functions.py list app/sys.blood > "$out/functions.txt"
python3 tools/functions.py check "$out/functions.txt" unix

# The test program is the same package with another entry, built from a copy.
cp -r . "$w/copy"; sed -i 's/entry: "clottr.main"/entry: "clottr.trial.main"/' "$w/copy/app/package.blood"
compile clottr.main clottr & app=$!
(cd "$w/copy" && compile clottr.trial.main clottr-test) & trial=$!
wait $app; wait $trial
cp logo/clottr.icns "$out/"
cp "$w/clottr.txt" "$out/messages.txt"
size=$(($(stat -c %s "$w/clottr") + $(stat -c %s "$out/clottr.icns")))
echo "about $size bytes in the app, at most 600000"
[ "$size" -le 600000 ] || { echo "FAIL  too large"; exit 1; }
cp tools/link.sh tools/run.sh tools/messages.m tools/check-png.py tools/heap-diff.py tools/functions.py tools/Info.plist "$out/"
du -sh "$out"
