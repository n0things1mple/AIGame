#!/bin/bash
# Build/export wrapper — exports the game for a target platform
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
GAME_DIR="$(cd "$SCRIPT_DIR/../game" && pwd)"
GODOT="$SCRIPT_DIR/godot.sh"

TARGET="${1:-}"

usage() {
  echo "Usage: $0 <platform>"
  echo ""
  echo "Platforms:"
  echo "  windows   — Export Windows Desktop (.exe)"
  echo "  web       — Export Web/HTML5"
  echo ""
  echo "Examples:"
  echo "  $0 windows"
  echo "  $0 web"
  exit 1
}

case "$TARGET" in
  windows)
    PRESET="Windows"
    OUTPUT_DIR="$GAME_DIR/build/windows"
    OUTPUT_FILE="AIGame.exe"
    ;;
  web)
    PRESET="Web"
    OUTPUT_DIR="$GAME_DIR/build/web"
    OUTPUT_FILE="index.html"
    ;;
  *)
    usage
    ;;
esac

echo "=== Export Build: $PRESET ==="
mkdir -p "$OUTPUT_DIR"

cd "$GAME_DIR"
"$GODOT" --headless --export-release "$PRESET" "$OUTPUT_DIR/$OUTPUT_FILE"

echo ""
echo "=== Build complete ==="
echo "Output: $OUTPUT_DIR/$OUTPUT_FILE"
ls -lh "$OUTPUT_DIR/$OUTPUT_FILE"
