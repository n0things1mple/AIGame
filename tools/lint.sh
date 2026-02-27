#!/bin/bash
# GDScript lint wrapper — runs gdlint on all .gd files in the game project
set -euo pipefail

GAME_DIR="$(cd "$(dirname "$0")/../game" && pwd)"

echo "=== GDScript Lint ==="
echo "Scanning: $GAME_DIR"

# Run from game dir so gdlint finds .gdlintrc
cd "$GAME_DIR"

# Collect files into an array (exclude addons and .godot)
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

for f in "${files[@]}"; do
  echo "  $(basename "$f")"
done

echo ""
gdlint "${files[@]}"
echo ""
echo "=== Lint passed ==="
