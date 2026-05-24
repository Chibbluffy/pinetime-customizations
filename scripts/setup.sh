#!/usr/bin/env bash
# Sets up the development environment by cloning upstream repos and
# checking for required tools.
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

check_tool() {
    if ! command -v "$1" &>/dev/null; then
        echo "MISSING: $1 — $2"
        MISSING=1
    else
        echo "OK:      $1"
    fi
}

echo "=== Checking required tools ==="
MISSING=0
check_tool docker      "Install Docker Desktop: https://www.docker.com/products/docker-desktop/"
check_tool git         "Install via Xcode CLT: xcode-select --install"
check_tool cmake       "brew install cmake"
check_tool ninja       "brew install ninja"
check_tool sdl2-config "brew install sdl2  (needed for the InfiniTime simulator)"

# InfiniTime resource scripts use match statements (Python 3.10+ syntax).
# Xcode ships Python 3.9 which predates match — check for a newer version.
PYTHON_OK=0
for candidate in python3.13 python3.12 python3.11 python3.10; do
    if command -v "$candidate" &>/dev/null; then
        PYTHON_OK=1
        break
    fi
done
if [ "$PYTHON_OK" -eq 0 ]; then
    echo "MISSING: python 3.10+  —  brew install python@3.12"
    MISSING=1
else
    echo "OK:      python 3.10+  ($candidate)"
fi

if [ "$MISSING" -eq 1 ]; then
    echo ""
    echo "Install missing tools, then re-run this script."
    exit 1
fi

echo ""
echo "=== Cloning InfiniTime ==="
if [ ! -d "$REPO_ROOT/infinitime/upstream/.git" ]; then
    git clone --depth=1 https://github.com/InfiniTimeOrg/InfiniTime \
        "$REPO_ROOT/infinitime/upstream"
    echo "Cloned to infinitime/upstream"
else
    echo "Already cloned — skipping"
fi

echo ""
echo "=== Cloning InfiniSim (desktop simulator) ==="
if [ ! -d "$REPO_ROOT/infinitime/sim/.git" ]; then
    git clone https://github.com/InfiniTimeOrg/InfiniSim \
        "$REPO_ROOT/infinitime/sim"
    # InfiniSim expects InfiniTime as a submodule at a specific commit —
    # point it at our upstream clone instead via symlink to avoid a second clone.
    cd "$REPO_ROOT/infinitime/sim"
    git submodule update --init --recursive
    echo "Cloned to infinitime/sim"
else
    echo "Already cloned — skipping"
fi

echo ""
echo "=== Cloning Gadgetbridge ==="
if [ ! -d "$REPO_ROOT/gadgetbridge/upstream/.git" ]; then
    git clone --depth=1 https://codeberg.org/Freeyourgadget/Gadgetbridge \
        "$REPO_ROOT/gadgetbridge/upstream"
    echo "Cloned to gadgetbridge/upstream"
else
    echo "Already cloned — skipping"
fi

echo ""
echo "=== Pulling InfiniTime Docker build image ==="
docker pull infinitime/infinitime-build 2>/dev/null || \
    echo "NOTE: Official Docker image not found — will build from InfiniTime Dockerfile on first build."

echo ""
echo "=== Setup complete ==="
echo ""
echo "Next steps:"
echo "  Firmware:  cd infinitime/upstream && see docs/buildAndProgram.md"
echo "  Simulator: scripts/sim.sh"
echo "  Android:   Open gadgetbridge/upstream in Android Studio"
