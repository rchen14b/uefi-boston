#!/bin/sh
# Combine the built UEFI (with boston's DTB appended) and a UniXNU payload into one boot image for `fastboot boot`.
#   scripts/pack-image.sh PAYLOAD.img [OUTPUT.img] [MU_SILICIUM_DIR]
# The bootloader puts the vendor_boot ramdisk in front of this image's ramdisk; the patched UniXNURamDiskDxe skips it.
set -eu
here=$(cd "$(dirname "$0")/.." && pwd)
payload=${1:?usage: pack-image.sh PAYLOAD.img [OUTPUT.img] [MU_SILICIUM_DIR]}
out=${2:-boston-unixnu-boot.img}
tree=${3:-$here/../Mu-Silicium}
python3 "$tree/Resources/Scripts/mkbootimg.py" --header_version 4 \
  --kernel "$tree/Build/bostonPkg/boston-kernel" --ramdisk "$payload" -o "$out"
ls -la "$out"
