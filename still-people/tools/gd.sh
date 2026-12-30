#!/bin/bash
# Run a Godot scene under a virtual display with a hard timeout.  tools/gd.sh <seconds> <scene> [user args...]
export XDG_DATA_HOME="$(mktemp -d)"; trap 'rm -rf "$XDG_DATA_HOME"' EXIT # own save folder, so runs side by side never touch each other or real saves
cd "$(dirname "$0")/.."; T=$1; SC=$2; shift 2
timeout -k 2 "$T" xvfb-run -a -s "-screen 0 1920x1080x24" godot --path . --audio-driver Dummy --disable-vsync --fixed-fps 60 --resolution ${RES:-1280x720} "$SC" -- "$@" 2>&1 | grep --line-buffered -vE "^$|Godot Engine|OpenGL API|V-Sync|set_use_vsync|ALSA"
