#!/bin/bash
# Godot Engine wrapper script
# Usage: ./tools/godot.sh [args]
# Examples:
#   ./tools/godot.sh --version
#   ./tools/godot.sh --headless --script res://test.gd
#   ./tools/godot.sh --headless --export-release "Windows" game.exe

GODOT_EXE="/c/Users/m1ery/AppData/Local/Microsoft/WinGet/Packages/GodotEngine.GodotEngine_Microsoft.Winget.Source_8wekyb3d8bbwe/Godot_v4.6.1-stable_win64_console.exe"

"$GODOT_EXE" "$@"
