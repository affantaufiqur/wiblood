#!/bin/sh
# Tests the size shortcuts on three test windows.
set -u
cd "$(dirname "$0")/.."
log="$PWD/build/sizes.log"
: > "$log"
rm -f "$HOME/Library/Application Support/Wiblood/layout-test.txt"
for n in 1 2 3; do build/test-window 19 >/dev/null & done
sleep 1.2
open -n --stdout "$log" --stderr "$log" build/Wiblood.app --args -testonly 1 -debug 1
sleep 2.2
show() { echo "== $1"; shift; build/say "$@" 0.7; build/list; }
show "full width" 33
show "full width off" 33
show "next to a 1/3 column: fill" 11 0.3 0 0.3 34
show "alone in its column: shorter twice" 35 0.1 35
show "all of the height again" 37
show "merge, then taller twice" 1 0.4 36 0.1 36
show "level" 37
show "balance" 38
pkill -TERM -f 'MacOS/Wiblood -testonly'; wait
grep -E 'trap|taken' "$log"
