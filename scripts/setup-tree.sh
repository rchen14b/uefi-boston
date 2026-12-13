#!/bin/sh
# Fetch Mu-Silicium at the pinned commit and install the boston overlay into it.
#   scripts/setup-tree.sh [MU_SILICIUM_DIR]      (default: ../Mu-Silicium next to this repository)
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
tree=${1:-$here/../Mu-Silicium}
MU_URL=https://github.com/vildangil/Mu-Silicium.git
MU_BRANCH=dizi-bringup
MU_COMMIT=0a844bcbe6f3942e26a3be125522d1a554ab3412   # dizi's UniXNU integration; bostonPkg is derived from its diziPkg

if [ ! -d "$tree/.git" ]; then
  git clone --branch "$MU_BRANCH" --depth 1 --recurse-submodules --shallow-submodules "$MU_URL" "$tree"
fi
if [ "$(git -C "$tree" rev-parse HEAD)" != "$MU_COMMIT" ]; then
  git -C "$tree" fetch --depth 1 origin "$MU_COMMIT"
  git -C "$tree" checkout -q FETCH_HEAD
  git -C "$tree" submodule update --init --recursive --depth 1
fi
mkdir -p "$tree/Platforms/Motorola"
rm -rf "$tree/Platforms/Motorola/bostonPkg"
cp -R "$here/bostonPkg" "$tree/Platforms/Motorola/bostonPkg"
cp "$here/Resources/Configs/boston.toml" "$tree/Resources/Configs/boston.toml"
cp "$here/Resources/DTBs/boston.dtb" "$tree/Resources/DTBs/boston.dtb"
echo "boston overlay installed in $tree"
