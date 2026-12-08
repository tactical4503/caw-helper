#!/usr/bin/env bash
# Parses every GDScript file and prints errors with locations.
# Usage: GODOT=/path/to/godot tools/check.sh
cd "$(dirname "$0")/.."
"${GODOT:-godot}" --headless --path . --import >/dev/null 2>&1
status=0
for f in $(find scripts tests -name '*.gd' | sort); do
  out=$("${GODOT:-godot}" --headless --path . --check-only -s "$f" 2>&1 | grep -E "SCRIPT ERROR|ERROR|at: " | grep -v "^$")
  if [ -n "$out" ]; then echo "== $f"; echo "$out"; status=1; fi
done
exit $status
