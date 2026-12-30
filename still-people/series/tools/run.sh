#!/bin/bash
# series/tools/run.sh <max seconds> <scene> [args]   stops itself at the first script error instead of waiting for the clock
cd "$(dirname "$0")/../.."; S=$1; SC=$2; shift 2; L=$(mktemp)
timeout $S xvfb-run -a -s "-screen 0 640x480x24" godot --path . --rendering-method gl_compatibility --audio-driver Dummy --disable-vsync --fixed-fps 60 --resolution 320x240 "$SC" -- "$@" >$L 2>&1 & P=$!
while kill -0 $P 2>/dev/null; do if grep -q "SCRIPT ERROR\|SHADER ERROR\|Parse Error" $L; then sleep 1; pkill -P $P; kill $P 2>/dev/null; break; fi; sleep .3; done
grep -v "^Godot\|^OpenGL\|^$\|WARNING\|sandbox\|V-Sync" $L | head -${LINES_MAX:-25}; rm -f $L
