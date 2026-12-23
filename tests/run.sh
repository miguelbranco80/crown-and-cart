#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
engine=${GODOT:-godot}
mkdir -p build
touch build/.gdignore
if [[ ! -d .godot/imported ]]; then
    "$engine" --headless --import
fi
for test in tests/*.gd; do
    echo "Running $test"
    # A failed GDScript assert can leave the engine waiting in the debugger.
    if command -v timeout >/dev/null; then
        limit=(timeout 60)
    else
        limit=()
    fi
    log=build/$(basename "$test" .gd).log
    "${limit[@]}" "$engine" --headless --script "$test" 2>&1 | tee "$log"
    if grep -Eq 'SCRIPT ERROR|^ERROR:|^WARNING:' "$log"; then
        exit 1
    fi
done
