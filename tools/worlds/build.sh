#!/bin/sh
# Builds the things of one planet: build.sh <world> check | sheet <out.png> [names...] | emit
#   its ground: build.sh <world> ground | groundsheet <out.png>
BLENDER="${BLENDER:-/c/Program Files/Blender Foundation/Blender 5.3/blender.exe}"
HERE="$(cd "$(dirname "$0")" && (pwd -W 2>/dev/null || pwd))"
timeout 170 "$BLENDER" -b --factory-startup -t 3 --python-exit-code 1 --python "$HERE/build.py" -- "$@" 2>&1 \
	| grep -v '^Blender \|^$\|^Fra:\|^Saved\|^ Time\|quit\|^Time'
