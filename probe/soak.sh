#!/bin/sh
# Many fast shortcuts, with one slow app among the windows. Shows memory, processor time and frames.
set -u
cd "$(dirname "$0")/.."
log="$PWD/build/soak.log"
: > "$log"
rm -f "$HOME/Library/Application Support/Wiblood/layout-test.txt"
for o in "" "" "" slow min; do build/test-window 42 $o >/dev/null & done
sleep 1.5
open -n --stdout "$log" --stderr "$log" build/Wiblood.app --args -testonly 1 -debug 1
sleep 2.5
p=$(pgrep -f 'MacOS/Wiblood -testonly')
use() { ps -o time= -p "$p"; footprint "$p" | grep -m1 Footprint; }
use
for round in 1 2 3 4 5 6; do
    # Focus, merge, widths, workspaces: 40 shortcuts, 0.05 s apart, and a longer rest at times.
    build/say 3 0.05 3 0.05 4 0.05 0 0.05 1 0.05 10 0.05 10 0.05 11 0.05 12 0.05 13 0.05 0.3 0 0.05 0 0.05 0 0.05 0 0.05 9 0.05 14 0.05 14 0.05 5 0.05 2 0.05 0.3 \
        17 0.05 15 0.05 18 0.05 17 0.05 16 0.05 15 0.05 3 0.05 3 0.05 0.4
done
use
sleep 1.5; build/say dump; build/list
pkill -TERM -f 'MacOS/Wiblood -testonly'; sleep 2
echo "== after quit"; build/list
grep -c ' act ' "$log"
echo "movements: frames and longest wait"; grep 'moved in' "$log" | awk '{f+=$4; if ($8>w) w=$8; if ($8>34000) late++; n++} END {print n, "average frames", f/n, "longest", w, "us, waits over two frames:", late+0}'
grep -E 'late focus|back |trap|limit' "$log" | sort -k2 | uniq -c -f1 | head -20
grep -A30 'phase' "$log"
