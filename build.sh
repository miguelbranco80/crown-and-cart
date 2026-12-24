#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
engine=${GODOT:-godot}
mkdir -p build/{linux,windows,web}
touch build/.gdignore
"$engine" --headless --import
if [[ $# == 0 ]]; then
    set -- Linux Windows macOS Web
fi
for target in "$@"; do
    "$engine" --headless --export-release "$target"
    if [[ $target == macOS ]] && command -v python3 >/dev/null; then
        python3 tests/mac_bundle.py
    fi
done
