#!/bin/bash
# Unified dev tool entry point for AIGame
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
GAME_DIR="$(cd "$SCRIPT_DIR/../game" && pwd)"
GODOT="$SCRIPT_DIR/godot.sh"

CMD="${1:-}"
shift 2>/dev/null || true

usage() {
  echo "AIGame Dev Tools"
  echo ""
  echo "Usage: $0 <command> [args...]"
  echo ""
  echo "Commands:"
  echo "  test        Run all GUT tests (headless)"
  echo "  lint        Lint all GDScript files"
  echo "  format      Format all GDScript files (--check for dry run)"
  echo "  build <p>   Export build (windows | web)"
  echo "  validate    Validate all scene files"
  echo "  run         Launch the game (GUI)"
  echo "  new <t> <n> Scaffold new scene+script+test"
  echo ""
  echo "Examples:"
  echo "  $0 test"
  echo "  $0 lint"
  echo "  $0 format --check"
  echo "  $0 build windows"
  echo "  $0 validate"
  echo "  $0 run"
  echo "  $0 new characterbody2d enemy"
  exit 1
}

case "$CMD" in
  test)
    bash "$SCRIPT_DIR/test.sh" "$@"
    ;;
  lint)
    bash "$SCRIPT_DIR/lint.sh" "$@"
    ;;
  format)
    bash "$SCRIPT_DIR/format.sh" "$@"
    ;;
  build)
    bash "$SCRIPT_DIR/build.sh" "$@"
    ;;
  validate)
    echo "=== Scene Validator ==="
    cd "$GAME_DIR"
    "$GODOT" --headless -s res://tools/validate.gd
    ;;
  run)
    echo "=== Launching AIGame ==="
    cd "$GAME_DIR"
    "$GODOT" --path . "$@"
    ;;
  new)
    echo "=== Scaffold ==="
    cd "$GAME_DIR"
    "$GODOT" --headless -s res://tools/scaffold.gd -- "$@"
    ;;
  *)
    usage
    ;;
esac
