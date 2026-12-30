#!/bin/bash
# tools/par.sh <shots dir> <max seconds> "test arg" ...   like run_tests.sh, but returns early once every run has finished and prints a short digest
D=$1; T=$2; shift 2; rm -rf "$D"; mkdir -p "$D"; setsid "$(dirname "$0")/run_tests.sh" "$D" "$@" > "$D/log.txt" 2>&1 & P=$!
for ((i=0;i<T;i++)); do kill -0 $P 2>/dev/null || break; sleep 1; done; kill -0 $P 2>/dev/null && echo "(still running)"
for f in "$D"/*/ ; do f=${f%/}.txt; [ -f "$f" ] || continue; echo "== $(basename "$f") $(grep DONE "$f")"; grep -vE "^PASS|^WARNING|leaked|cleanup|RID alloc|godot-cpu" "$f" | cut -c1-${W:-260} | awk '!s[$0]++' | head -${N:-24}; done; grep "nothing\|Parse Error" "$D/log.txt" | head -5
