#!/bin/sh
# series/tools/render.sh <scene> <out dir> <43|916> [jobs] [seconds]   Renders the missing frames in parallel. Run it again to resume.
S=$1; O=$2; F=$3; J=${4:-2}; T=${5:-110}; N=${N:-360}; i=0; mkdir -p "$O"
while [ $i -lt $J ]; do "$(dirname "$0")/run.sh" "$T" "$S" "$O" "$F" $((N*i/J)) $((N*(i+1)/J-1)) & i=$((i+1)); done; wait
echo "$(ls "$O" | grep -c png)/$N $F"
