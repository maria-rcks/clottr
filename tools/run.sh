#!/bin/bash
# Runs clottr's test program the way Finder would, in the background, and prints what it says:
#   ./run.sh --test         everything with nothing shown but a menu bar icon, about 40 seconds
#   ./run.sh --show         the windows for about three seconds, photographed to /tmp/clottr-*.png
#   ./run.sh --permission   may it record the screen?
#   ./run.sh --ask          asks macOS for that, once
cd "$(dirname "$0")"
logs=$(mktemp -d); own=
trap '[ -z "$own" ] || kill "$own" 2>/dev/null; rm -rf "$logs"' EXIT
start() { open -g -n -W --stdout "$logs/$1" --stderr "$logs/$1" clottr-test.app --args "--$1"; }

# Waits for the line "NAME as process N" of the test, and prints N.
process() { for _ in $(seq 1 600); do p=$(sed -n "s/.*$1 as process \([0-9]*\).*/\1/p" "$logs/test" 2>/dev/null); [ -n "$p" ] && { echo "$p"; return; }; grep -q "^RESULT" "$logs/test" && return 1; sleep 0.1; done; return 1; }

# The real clottr, which only waits, measured from outside: 3 seconds to settle, then 10 that must cost nothing.
idle() {
  pid=$1; sleep 3
  a=$(ps -o time= -p "$pid" | tr -d ' '); sleep 10; b=$(ps -o time= -p "$pid" | tr -d ' ')
  # Once is no rule: other programs can wake it, too.
  if [ "$a" != "$b" ]; then again=" On second try, after $a and $b:"; a=$b; sleep 10; b=$(ps -o time= -p "$pid" | tr -d ' '); fi
  [ -z "${again:-}" ] || echo "     $again"
  if [ -n "$a" ] && [ "$a" = "$b" ]; then echo "ok    10 s of waiting cost no processor time ($a before and after)"
  else echo "FAIL  10 s of waiting cost processor time: $a, then $b"; bad=1; fi
  footprint -p "$pid" 2>/dev/null | grep -i "footprint:" | head -1 | sed 's/^/      /'
  return ${bad:-0}
}

# The reading process by itself, started from here: what it says, how it ends, and where it is if it hangs.
reading() {
  start text; wait
  me=clottr-test.app/Contents/MacOS/clottr-test
  "$me" --read /tmp/clottr-text.png 1 say > "$logs/read-out" 2> "$logs/read-says" & r=$!
  for _ in $(seq 1 100); do kill -0 $r 2>/dev/null || break; sleep 0.1; done
  if kill -0 $r 2>/dev/null; then
    echo "      after 10 s it still runs. Where it is:"
    sample $r 1 2>/dev/null | sed -n '/Call graph/,/Total number/p' | head -60
    kill $r 2>/dev/null; wait $r 2>/dev/null
  else wait $r; echo "      it ended with status $?"; fi
  echo "      on stderr:"; sed 's/^/        /' "$logs/read-says"
  echo "      on stdout:"; sed 's/^/        /' "$logs/read-out"; echo
  rm -f /tmp/clottr-text.png
}

if [ "${1:-}" = --test ]; then
  touch "$logs/test"
  rm -rf /tmp/clottr-check; mkdir /tmp/clottr-check
  # A clottr that already runs is left alone.
  before=" $(pgrep -x clottr | tr '\n' ' ') "
  open -g -n clottr.app --args --wait
  for _ in $(seq 1 50); do for p in $(pgrep -x clottr); do case "$before" in *" $p "*) ;; *) own=$p;; esac; done; [ -n "$own" ] && break; sleep 0.1; done
  [ -n "$own" ] || { echo "FAIL  clottr didn't start"; exit 1; }
  idle "$own" > "$logs/idle-says" & measured=$!
  (reading) > "$logs/reading" 2>&1 & readings=$!
  start test & tested=$!
  if pid=$(process "before the settings"); then heap -s "$pid" > "$logs/heap-before" 2>/dev/null; fi
  if pid=$(process "after the settings"); then heap -s "$pid" > "$logs/heap-after" 2>/dev/null; footprint -p "$pid" > "$logs/kinds" 2>&1; fi
  wait $tested; wait $measured; idle_ok=$?
  wait $readings
  cat "$logs/test"
  echo "The reading process, started by hand:"; cat "$logs/reading"
  # The same pictures again, read with zlib as most other apps do.
  python3 check-png.py /tmp/clottr-check; zlib_ok=$?; rm -rf /tmp/clottr-check
  echo "What opening the settings once leaves behind:"; python3 heap-diff.py "$logs/heap-before" "$logs/heap-after"
  echo "All memory after that, by kind:"; head -40 "$logs/kinds" 2>/dev/null
  echo "Waiting, seen from outside:"; cat "$logs/idle-says"
  [ $idle_ok = 0 ] && [ $zlib_ok = 0 ] && grep -q "^RESULT: all good" "$logs/test" && echo "ALL GOOD" || { echo "FAILED"; exit 1; }
else
  start "${1#--}"
  cat "$logs/${1#--}"
  grep -q "^RESULT: all good" "$logs/${1#--}"
fi
