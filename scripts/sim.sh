#!/usr/bin/env bash
# Builds and launches the InfiniSim desktop simulator.
# InfiniSim is a separate project that wraps InfiniTime with SDL2 — the main
# InfiniTime CMakeLists.txt always requires the ARM toolchain and cannot build
# a simulator directly.
#
# Requires: cmake, ninja, sdl2  (brew install cmake ninja sdl2)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SIM_DIR="$REPO_ROOT/infinitime/sim"
SIM_BUILD="$SIM_DIR/build"

if [ ! -d "$SIM_DIR/.git" ]; then
    echo "InfiniSim not cloned yet — run scripts/setup.sh first"
    exit 1
fi

echo "=== Building InfiniSim ==="

# InfiniTime resource scripts require Python 3.10+ (match statement syntax).
# Xcode ships 3.9, so we find a Homebrew-installed newer version explicitly.
BASE_PYTHON=""
for candidate in python3.13 python3.12 python3.11 python3.10; do
    if command -v "$candidate" &>/dev/null; then
        BASE_PYTHON="$(command -v "$candidate")"
        break
    fi
done
if [ -z "$BASE_PYTHON" ]; then
    echo "ERROR: Python 3.10+ not found. Run: brew install python@3.12"
    exit 1
fi

# Use a venv so pip installs (Pillow etc.) don't touch the system Python.
VENV_DIR="$REPO_ROOT/.venv"
if [ ! -d "$VENV_DIR" ]; then
    echo "Creating Python venv at .venv..."
    "$BASE_PYTHON" -m venv "$VENV_DIR"
fi
PYTHON3="$VENV_DIR/bin/python3"

# Install required build-time Python packages if not already present.
"$VENV_DIR/bin/pip" install --quiet Pillow

echo "Using Python: $PYTHON3 ($("$PYTHON3" --version))"

# Clear stale CMake cache if it recorded a different Python than the one we want.
CACHED_PYTHON=""
if [ -f "$SIM_BUILD/CMakeCache.txt" ]; then
    CACHED_PYTHON=$(grep "^Python3_EXECUTABLE" "$SIM_BUILD/CMakeCache.txt" | cut -d= -f2 || true)
fi
if [ -n "$CACHED_PYTHON" ] && [ "$CACHED_PYTHON" != "$PYTHON3" ]; then
    echo "Python changed ($CACHED_PYTHON → $PYTHON3), clearing CMake cache..."
    rm -rf "$SIM_BUILD"
fi

mkdir -p "$SIM_BUILD"
cmake -G Ninja \
    -S "$SIM_DIR" \
    -B "$SIM_BUILD" \
    -DPython3_EXECUTABLE="$PYTHON3"

ninja -C "$SIM_BUILD"

echo ""
echo "=== Launching simulator ==="
"$SIM_BUILD/infinisim"
