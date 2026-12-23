#!/bin/bash
# Runs clottr.app the way Finder would, in the background, and prints what it says:
#   ./run.sh --test         shortcut, hidden overlay and capture: no window, no focus, a few seconds
#   ./run.sh --show         the frozen screen for one second, photographed to /tmp/clottr-frozen.png
#   ./run.sh --permission   may it record the screen?
#   ./run.sh --ask          asks macOS for that, once
cd "$(dirname "$0")"
log=$(mktemp); trap 'rm -f "$log"' EXIT
open -g -n -W --stdout "$log" --stderr "$log" clottr.app --args "$@"
cat "$log"
grep -q "^RESULT: all good" "$log"
