#!/bin/bash
# GUT test runner wrapper — runs all GUT tests headlessly
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
GAME_DIR="$(cd "$SCRIPT_DIR/../game" && pwd)"
GODOT="$SCRIPT_DIR/godot.sh"

echo "=== GUT Test Runner ==="

cd "$GAME_DIR"

# Run GUT in headless mode via CLI
# GUT's CLI script handles test discovery from .gutconfig.json
"$GODOT" --headless -s addons/gut/gut_cmdln.gd "$@"

echo "=== Tests complete ==="
