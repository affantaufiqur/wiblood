#!/bin/sh
# Drives a real Wiblood that arranges only test windows. No other window moves. OmniWM must be closed.
# The numbers are places in `bindings()`: 0 focus left, 3 focus right, 4 window right, 7 up, 9 down...
set -u
cd "$(dirname "$0")/.."
log="$PWD/build/live.log"
: > "$log"
for f in window:test-window say:say list:list; do
    [ "build/${f#*:}" -nt "probe/${f%:*}.swift" ] || swiftc -O "probe/${f%:*}.swift" -o "build/${f#*:}"
done
rm -f "$HOME/Library/Application Support/Wiblood/layout-test.txt"
show() { echo "== $1"; shift; build/say "$@" 0.6; build/list; }
life=32
build/test-window $life & build/test-window $life & build/test-window $life & build/test-window $life min &
build/test-window $life fixed &
sleep 1.5
open -n --stdout "$log" --stderr "$log" build/Wiblood.app --args -testonly 1 -debug 1
sleep 2.5
show "start"
show "focus left x5" 0 0.1 0 0.1 0 0.1 0 0.1 0
show "focus right" 3
show "window right: merge" 4
show "focus down, full" 8 0.4 14
show "full off, next preset" 14 0.4 10
show "widen x2" 13 0.1 13
show "workspace 3" 19
show "back to 1" 15
show "send to 2" 18
show "workspace 2" 17
build/say dump 0.3
pkill -TERM -f 'Wiblood.app/Contents/MacOS/Wiblood -testonly'
sleep 1.5
echo "== after quit"; build/list
wait
echo "== log"; cat "$log"
