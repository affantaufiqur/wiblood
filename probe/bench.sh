#!/bin/sh
# Measures the cost of Wiblood on six test windows: processor time per shortcut, memory and wake-ups.
# With "sample" it also shows where the time goes, in build/sample.txt.
set -u
cd "$(dirname "$0")/.."
log="$PWD/build/bench.log"
: > "$log"
rm -f "$HOME/Library/Application Support/Wiblood/layout-test.txt"
for n in 1 2 3 4 5 6; do build/test-window 34 >/dev/null & done
sleep 1.2
open -n --stdout "$log" --stderr "$log" build/Wiblood.app --args -testonly 1 -debug 1
sleep 2.3
p=$(pgrep -f 'MacOS/Wiblood -testonly')
spent() { ps -o time= -p "$p" | awk -F'[:.]' '{print ($1 * 60 + $2) * 1000 + $3 * 10}'; }
start=$(spent); echo "start: $start ms"
[ "${1:-}" = sample ] && { sample "$p" 12 1 -file build/sample.txt >/dev/null 2>&1 & }
for round in 1 2 3 4 5; do build/say 0 0.3 0 0.3 0 0.3 3 0.3 3 0.3 3 0.3; done
move=$(spent); echo "30 scrolls: $(((move - start) / 30)) ms each"
for round in 1 2 3 4 5; do build/say 17 0.2 15 0.2 10 0.3 33 0.3 33 0.3 11 0.3; done
all=$(spent); echo "30 other shortcuts: $(((all - move) / 30)) ms each"
sleep 1.5
rest=$(spent); top -l 2 -s 4 -pid "$p" -stats pid,cpu,idlew,csw,mem | tail -1
echo "idle: $(($(spent) - rest)) ms in about 5 s"
footprint "$p" | grep -m1 Footprint
pkill -TERM -f 'MacOS/Wiblood -testonly'; wait
grep 'moved in' "$log" | awk '{f+=$4; if ($8>w) w=$8; n++} END {print n, "movements, average frames", f/n, "longest wait", w, "us"}'
