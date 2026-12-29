#!/bin/bash
# tools/run_tests.sh <shots dir> <"test arg"> ...   runs the named tests side by side (3 at once) and prints failures only
D=$1; shift; mkdir -p "$D"; cd "$(dirname "$0")/.."
one(){ set -- $1 "$D"; n=${1}; a=""; [ $# -gt 2 ] && a="$2"; d="${!#}"; mkdir -p "$d/$n$a"; timeout 230 tools/gd.sh 225 res://tests/$n.tscn "$d/$n$a" $a > "$d/$n$a.txt" 2>&1; echo "== $n $a: $(grep DONE "$d/$n$a.txt" || echo 'DID NOT FINISH')"; grep -E "FAIL|SCRIPT ERROR" -A1 "$d/$n$a.txt" | head -12; }
bad=$(timeout 40 godot --headless --audio-driver Dummy --path . res://tests/compile.tscn 2>&1 | grep -E "ERROR failed|Parse Error"); [ -n "$bad" ] && { echo "$bad"; echo "Nothing was run: fix the scripts first."; exit 1; }
for t in "$@"; do n=${t%% *}; e=$(timeout 30 godot --headless --audio-driver Dummy --path . --check-only -s tests/$n.gd 2>&1 | grep -A1 'Parse Error' | grep -vE 'Lib|Game|Sfx|Cfg|--' | head -3); [ -n "$e" ] && echo "$n: $e"; done # a typo is reported here instead of hanging a run
export -f one; export D; printf '%s\n' "$@" | xargs -P 3 -d '\n' -I{} bash -c 'one "{}"'
