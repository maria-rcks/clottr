#!/bin/bash
# Runs clottr's test program the way Finder would, in the background, and prints what it says:
#   ./run.sh --test         everything with nothing shown but a menu bar icon, about 75 seconds
#   ./run.sh --show         the windows for about three seconds, photographed to /tmp/clottr-*.png
#   ./run.sh --permission   may it record the screen?
#   ./run.sh --ask          asks macOS for that, once
cd "$(dirname "$0")"
logs=$(mktemp -d); own=
trap '[ -z "$own" ] || kill "$own" 2>/dev/null; rm -rf "$logs"' EXIT
start() { open -g -n -W --stdout "$logs/$1" --stderr "$logs/$1" clottr-test.app --args "--$1"; }

# Waits for the line "NAME as process N" of the test, and prints N.
process() { for _ in $(seq 1 600); do p=$(sed -n "s/.*$1 as process \([0-9]*\).*/\1/p" "$logs/test" 2>/dev/null); [ -n "$p" ] && { echo "$p"; return; }; grep -q "^RESULT" "$logs/test" && return 1; kill -0 "$tested" 2>/dev/null || return 1; sleep 0.1; done; return 1; }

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

if [ "${1:-}" = --test ]; then
  touch "$logs/test"
  rm -rf /tmp/clottr-check; mkdir /tmp/clottr-check
  # A clottr that already runs is left alone.
  before=" $(pgrep -x clottr | tr '\n' ' ') "
  open -g -n clottr.app --args --wait
  for _ in $(seq 1 50); do for p in $(pgrep -x clottr); do case "$before" in *" $p "*) ;; *) own=$p;; esac; done; [ -n "$own" ] && break; sleep 0.1; done
  [ -n "$own" ] || { echo "FAIL  clottr didn't start"; exit 1; }
  idle "$own" > "$logs/idle-says" & measured=$!
  start test & tested=$!
  # What macOS counts, by kind, at each point where the test stands still.
  for at in "before the crashes" "after the crashes" "before printing" "after printing" "before the settings" "after the settings"; do
    if pid=$(process "$at"); then footprint -p "$pid" > "$logs/kinds $at" 2>&1; case "$at" in *settings|*printing) heap -s "$pid" > "$logs/heap $at" 2>/dev/null;; esac; fi
  done
  wait $tested; wait $measured; idle_ok=$?
  cat "$logs/test"
  # A crash leaves no result. The last step that began is the one it ended in.
  grep -q "^RESULT" "$logs/test" || echo "FAIL  the test ended early, in step $(grep -E '^[0-9]+\. ' "$logs/test" | tail -n 1)"
  # The same pictures again, read with zlib as most other apps do.
  python3 check-png.py /tmp/clottr-check; zlib_ok=$?; rm -rf /tmp/clottr-check
  for what in "the crashes" printing "the settings"; do
    echo "What $what cost, by kind of memory:"; python3 heap-diff.py --kinds "$logs/kinds before $what" "$logs/kinds after $what"
    [ -s "$logs/heap after $what" ] && python3 heap-diff.py "$logs/heap before $what" "$logs/heap after $what"
  done
  echo "All memory at the end, by kind:"; head -40 "$logs/kinds after the settings" 2>/dev/null
  echo "Waiting, seen from outside:"; cat "$logs/idle-says"
  [ $idle_ok = 0 ] && [ $zlib_ok = 0 ] && grep -q "^RESULT: all good" "$logs/test" && echo "ALL GOOD" || { echo "FAILED"; exit 1; }
else
  start "${1#--}"
  cat "$logs/${1#--}"
  grep -q "^RESULT: all good" "$logs/${1#--}"
fi
