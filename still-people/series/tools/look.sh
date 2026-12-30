#!/bin/sh
# series/tools/look.sh <scene> <out dir> <43|916> <first> <last> <every>   a quick look at a long shot, four jobs at once
S=$1; O=$2; F=$3; A=$4; B=$5; E=$6; n=$(( (B-A)/E/4+1 )); i=0; mkdir -p "$O"
while [ $i -lt 4 ]; do a=$((A+i*n*E)); b=$((a+n*E-1)); [ $b -gt $B ] && b=$B; [ $a -le $B ] && "$(dirname "$0")/run.sh" 100 "$S" "$O" "$F" $a $b $E & i=$((i+1)); done; wait
