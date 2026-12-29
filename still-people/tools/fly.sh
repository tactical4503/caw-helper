#!/bin/bash
# tools/fly.sh <outdir> <time> group...   contact sheets of the level
O=$1; T=$2; shift 2; cd "$(dirname "$0")/.."; for g in "$@"; do (tools/gd.sh 58 res://tests/fly.tscn "$O" "$g" "$T" | head -12; montage "$O/${g}"_[0-8].png -tile 3x3 -geometry 640x360+2+2 "$O/$g.png") & done; wait
