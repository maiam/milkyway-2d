#!/usr/bin/env bash
# Records a few frames of the game to PNG files, for checking the art
# without a screen (uses Xvfb). Usage:
#   tools/preview.sh [frames] [MW_FOCUS=x,z] [MW_DISTANCE=12] [MW_SELECT_ALL=1]
# Frames land in build/preview/. See docs/OPERATIONS.md.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
FRAMES="${1:-20}"
shift || true
rm -rf build/preview && mkdir -p build/preview && touch build/.gdignore
env "$@" xvfb-run -a -s "-screen 0 1280x720x24" "$GODOT" --rendering-driver opengl3 \
  --resolution 1280x720 --write-movie build/preview/frame.png --fixed-fps 10 --quit-after "$FRAMES"
ls build/preview | tail -n 1
