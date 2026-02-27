#!/bin/bash
# GDScript format wrapper — runs gdformat on all .gd files in the game project
set -euo pipefail

GAME_DIR="$(cd "$(dirname "$0")/../game" && pwd)"
CHECK_ONLY=false

if [ "${1:-}" = "--check" ]; then
  CHECK_ONLY=true
fi

echo "=== GDScript Format ==="
echo "Scanning: $GAME_DIR"

# Collect files (exclude addons and .godot)
files=()
while IFS= read -r -d '' f; do
  files+=("$f")
done < <(find "$GAME_DIR" -name "*.gd" \
  -not -path "*/.godot/*" \
  -not -path "*/addons/*" \
  -print0 | sort -z)

if [ ${#files[@]} -eq 0 ]; then
  echo "No .gd files found."
  exit 0
fi

if [ "$CHECK_ONLY" = true ]; then
  echo "Mode: check (no changes)"
  gdformat --check "${files[@]}"
else
  echo "Mode: format (in-place)"
  gdformat "${files[@]}"
fi

echo ""
echo "=== Format done ==="
