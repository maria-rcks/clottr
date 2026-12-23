#!/bin/bash
# Runs clottr.app the way Finder would, in the background, and prints what it says:
#   ./run.sh --test         everything with nothing shown, no focus, a clipboard of its own, about 15 seconds
#   ./run.sh --show         the windows for about two seconds, photographed to /tmp/clottr-*.png
#   ./run.sh --permission   may it record the screen?
#   ./run.sh --ask          asks macOS for that, once
cd "$(dirname "$0")"
log=$(mktemp); trap 'rm -f "$log"' EXIT
open -g -n -W --stdout "$log" --stderr "$log" clottr.app --args "$@"
cat "$log"
grep -q "^RESULT: all good" "$log"
