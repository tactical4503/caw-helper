#!/bin/bash
# after a script is edited: catch the else-binds-to-the-wrong-if trap at once
f=$(python3 -c 'import json,sys; print(json.load(sys.stdin).get("tool_input",{}).get("file_path",""))'); [[ $f == *.gd ]] || exit 0
o=$(python3 "$CLAUDE_PROJECT_DIR/tools/lint_else.py" "$f" 2>/dev/null); [ -z "$o" ] || { echo "$o" >&2; exit 2; }
