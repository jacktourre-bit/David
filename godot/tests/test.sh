#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
mkdir -p .local
export XDG_DATA_HOME="$(mktemp -d "$PWD/.local/test-XXXXXXXX")"
export XDG_CACHE_HOME="$PWD/.local/cache" XDG_CONFIG_HOME="$PWD/.local/config"
export HOME="$XDG_DATA_HOME"
godot --headless --path . --import > "$XDG_DATA_HOME/import.log" 2>&1
godot --headless --path . res://tests/parcours.tscn --quit-after 120 > "$XDG_DATA_HOME/sortie.txt" 2>&1 || {
    cat "$XDG_DATA_HOME/sortie.txt"
    exit 1
}
cat "$XDG_DATA_HOME/sortie.txt"
grep -q 'erreurs = 0' "$XDG_DATA_HOME/sortie.txt"
if grep -q 'ERROR:' "$XDG_DATA_HOME/sortie.txt"; then exit 1; fi
