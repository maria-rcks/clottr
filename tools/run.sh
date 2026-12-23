#!/bin/bash
# Runs clottr.app the way Finder would, in the background, and prints what it says:
#   ./run.sh --test         everything with nothing shown but a menu bar icon, about 25 seconds
#   ./run.sh --show         the windows for about two seconds, photographed to /tmp/clottr-*.png
#   ./run.sh --permission   may it record the screen?
#   ./run.sh --ask          asks macOS for that, once
cd "$(dirname "$0")"
logs=$(mktemp -d); trap 'rm -rf "$logs"' EXIT
start() { open -g -n -W --stdout "$logs/$1" --stderr "$logs/$1" clottr.app --args "--$1"; }

# Waits for a line in a log that names a process, and prints its number.
process() { for _ in $(seq 1 300); do p=$(sed -n "s/.*$2 as process \([0-9]*\).*/\1/p" "$logs/$1" 2>/dev/null); [ -n "$p" ] && { echo "$p"; return; }; sleep 0.1; done; return 1; }

# A second clottr that only waits, measured from outside: 3 seconds to settle, then 10 that must cost nothing.
idle() {
  pid=$(process idle idle) || { echo "FAIL  the waiting clottr didn't start"; cat "$logs/idle"; return 1; }
  sleep 3
  a=$(ps -o time= -p "$pid" | tr -d ' '); sleep 10; b=$(ps -o time= -p "$pid" | tr -d ' ')
  if [ -n "$a" ] && [ "$a" = "$b" ]; then echo "ok    10 s of waiting cost no processor time ($a before and after)"
  else echo "FAIL  10 s of waiting cost processor time: $a, then $b"; bad=1; fi
  footprint -p "$pid" 2>/dev/null | grep -i "footprint:" | head -1 | sed 's/^/      /'
  return ${bad:-0}
}

if [ "${1:-}" = --test ]; then
  touch "$logs/test" "$logs/idle"
  rm -rf /tmp/clottr-check; mkdir /tmp/clottr-check
  start idle &
  idle > "$logs/idle-says" & measured=$!
  start test & tested=$!
  if pid=$(process test still); then
    footprint -p "$pid" > "$logs/kinds" 2>&1
    heap -s "$pid" 2>/dev/null | grep -A 30 "COUNT" | head -28 > "$logs/heap"
  fi
  wait $tested; wait $measured; idle_ok=$?
  cat "$logs/test"
  # The same pictures again, read with zlib as most other apps do.
  python3 check-png.py /tmp/clottr-check; zlib_ok=$?; rm -rf /tmp/clottr-check
  echo "What the memory left at the end is, by kind:"; head -40 "$logs/kinds" 2>/dev/null
  echo "The 25 largest kinds on the heap:"; cat "$logs/heap" 2>/dev/null
  echo "Waiting, seen from outside:"; cat "$logs/idle-says"
  wait
  [ $idle_ok = 0 ] && [ $zlib_ok = 0 ] && grep -q "^RESULT: all good" "$logs/test" && echo "ALL GOOD" || { echo "FAILED"; exit 1; }
else
  start "${1#--}"
  cat "$logs/${1#--}"
  grep -q "^RESULT: all good" "$logs/${1#--}"
fi
