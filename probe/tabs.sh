#!/bin/sh
# Tests windows that open one by one, tabs, and an app that comes to the front by itself.
set -u
cd "$(dirname "$0")/.."
log="$PWD/build/tabs.log"
: > "$log"
rm -f "$HOME/Library/Application Support/Wiblood/layout-test.txt"
for f in window:test-window say:say list:list; do
    [ "build/${f#*:}" -nt "probe/${f%:*}.swift" ] || swiftc -O "probe/${f%:*}.swift" -o "build/${f#*:}"
done
show() { echo "== $1"; shift; build/say "$@"; build/list; }
open -n --stdout "$log" --stderr "$log" build/Wiblood.app --args -testonly 1 -debug 1
sleep 1.5
build/test-window 22 & a=$!; sleep 0.5
build/test-window 22 & b=$!; sleep 0.5
build/test-window 22 tabs & c=$!; sleep 2
show "three opened, focus $a" front:$a 0.8 front:$c 0.8
sleep 2
show "second tab" 0.1
sleep 2.5
show "first tab again" 0.1
sleep 3
show "second tab closed" 0.1
show "to workspace 3, and show it" front:$b 0.6 20 0.4 19 0.6
show "app $a comes to the front by itself: back to 1" front:$a 0.8 dump
pkill -TERM -f 'MacOS/Wiblood -testonly'; wait 2>/dev/null
echo "== log"; cat "$log"
