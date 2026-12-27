#!/bin/sh
# Tests what must not go wrong: a closed window, a crash, a restart, and a quit. Only test windows move.
set -u
cd "$(dirname "$0")/.."
log="$PWD/build/safety.log"
: > "$log"
saved="$HOME/Library/Application Support/Wiblood/layout-test.txt"
rm -f "$saved"
[ build/say -nt probe/say.swift ] || swiftc -O probe/say.swift -o build/say
one='Wiblood.app/Contents/MacOS/Wiblood .*-testonly'
build/test-window 45 & a=$!; sleep 0.3
build/test-window 45 & b=$!; sleep 0.3
build/test-window 45 & c=$!; sleep 0.3
build/test-window 45 & d=$!; sleep 1
echo "windows of $a $b $c $d"
open -n --stdout "$log" --stderr "$log" build/Wiblood.app --args -testonly 1 -debug 1 -guard 1
sleep 2.5
build/say 0 0.3 18 0.3 dump; echo "== one window sent to 2"; build/list
build/say 23 0.6 dump; echo "== empty workspace 5"
build/say front:$d 1.0 dump; echo "== app $d activated from outside"; build/list
build/say 15 0.5; kill "$b"; sleep 0.8; build/say dump; echo "== process $b ended"; build/list
echo "== idle, five seconds"
p=$(pgrep -f "$one"); ps -o time=,rss= -p "$p"; sleep 5; ps -o time=,rss= -p "$p"; footprint "$p" | grep -m1 -i footprint
echo "== killed"; build/list; cat "$saved"; kill -9 "$p"; sleep 4
pgrep -lf "$one"; build/list; cat "$saved"
echo "== quit"; pkill -TERM -f "$one"; sleep 1.5; pgrep -lf "$one"; pgrep -lf 'read x && exit'; build/list
wait 2>/dev/null
echo "== log"; cat "$log"
