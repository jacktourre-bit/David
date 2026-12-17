#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p .local
export XDG_DATA_HOME="$(mktemp -d "$PWD/.local/test-XXXXXXXX")"
export XDG_CACHE_HOME="$PWD/.local/cache" XDG_CONFIG_HOME="$PWD/.local/config"
export HOME="$XDG_DATA_HOME"
godot --path . --rendering-driver opengl3 --audio-driver Dummy --fixed-fps 30 res://tests/vues.tscn
