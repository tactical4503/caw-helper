#!/bin/bash
# Compile every script inside the running project (autoloads included) and print the first errors.
cd "$(dirname "$0")/.."; timeout 60 godot --headless --audio-driver Dummy res://tests/compile.tscn 2>&1 | grep -E "Parse Error|Compile Error|SHADER|^ +at: GDScript::reload|ERROR|OK" | head -${1:-24}
