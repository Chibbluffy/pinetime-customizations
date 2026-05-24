#!/usr/bin/env bash
# Builds InfiniTime firmware using Docker.
# Output: infinitime/upstream/build/src/pinetime-app-*.zip (OTA package)
set -euo pipefail

REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
INFINITIME_DIR="$REPO_ROOT/infinitime/upstream"

if [ ! -d "$INFINITIME_DIR" ]; then
    echo "InfiniTime not cloned yet — run scripts/setup.sh first"
    exit 1
fi

echo "=== Building InfiniTime firmware (Docker) ==="
docker run --rm \
    -v "$INFINITIME_DIR:/workdir" \
    -w /workdir \
    infinitime/infinitime-build \
    bash -c "
        mkdir -p build && cd build
        cmake -G Ninja \
            -DARM_NONE_EABI_TOOLCHAIN_PATH=/opt/arm-none-eabi \
            -DNRF5_SDK_PATH=/opt/nRF5_SDK \
            -DUSE_OPENOCD=1 \
            ..
        ninja pinetime-app pinetime-mcuboot-app
    "

echo ""
echo "=== Build complete ==="
echo "OTA package: $INFINITIME_DIR/build/src/pinetime-app-*.zip"
