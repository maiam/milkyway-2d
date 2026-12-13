#!/usr/bin/env bash
# Exports the Web build to build/web/ and runs the smoke test first.
# Usage: tools/build_web.sh   (GODOT=/path/to/godot to pick the binary)
# Needs Godot 4.8 and its export templates. See docs/OPERATIONS.md.
set -euo pipefail
cd "$(dirname "$0")/.."
GODOT="${GODOT:-godot}"
"$GODOT" --headless --import
"$GODOT" --headless --script res://tests/smoke_test.gd
mkdir -p build/web
touch build/.gdignore # keeps Godot from importing the exported files
"$GODOT" --headless --export-release "Web" build/web/index.html
echo "Build pronto em build/web/. Para testar: python3 -m http.server 8000 --directory build/web"
