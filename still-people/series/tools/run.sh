#!/bin/bash
# series/tools/run.sh <max seconds> <scene> [args]   refuses to start if any series script fails to compile
cd "$(dirname "$0")/../.."; E=$(timeout 40 godot --headless --path . --import 2>&1 | grep -A1 "SCRIPT ERROR\|SHADER ERROR"); [ -n "$E" ] && { echo "$E" | head -20; exit 1; }
S=$1; shift; SC=$1; shift; timeout $S xvfb-run -a -s "-screen 0 640x480x24" godot --path . --rendering-method gl_compatibility --audio-driver Dummy --fixed-fps 24 --resolution 320x240 "$SC" -- "$@" 2>&1 | grep -v "^Godot\|^OpenGL\|^$\|WARNING\|at: "
