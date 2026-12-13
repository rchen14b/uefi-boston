#!/bin/sh
# Build Mu-boston.img in Docker (linux/arm64; native on Apple Silicon).
#   scripts/build.sh UNIXNU_CORE_DIR [MU_SILICIUM_DIR] [DEBUG|RELEASE]
# UNIXNU_CORE_DIR is a UniXNU checkout with drivers/DarwinBoot initialised and patches/UniXNU applied.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
core=$(cd "${1:?usage: build.sh UNIXNU_CORE_DIR [MU_SILICIUM_DIR] [DEBUG|RELEASE]}" && pwd)
tree=$(cd "${2:-$here/../Mu-Silicium}" && pwd)
target=${3:-DEBUG}
docker image inspect uefi-boston-build:arm64 >/dev/null 2>&1 ||
  docker build --platform linux/arm64 -t uefi-boston-build:arm64 -f "$here/docker/Dockerfile" "$here/docker"
docker run --rm --platform linux/arm64 -v "$tree":/work -v "$core":/unixnu -w /work uefi-boston-build:arm64 bash -euc "
  git config --global --add safe.directory '*'
  python3 -m venv /tmp/venv && /tmp/venv/bin/pip install --quiet --no-input -r pip-requirements.txt
  export UNIXNU_PACKAGE_PATHS=/unixnu/package:/unixnu/drivers/DarwinBoot
  /tmp/venv/bin/python build_uefi.py -d boston -r $target"
ls -la "$tree/Mu-boston.img"
