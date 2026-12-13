# uefi-boston

UEFI firmware for the **Moto G Stylus 5G (2024)** (`boston`, Snapdragon 7s Gen 2 / SM7435), the boot stage of the
[UniXNU-boston](https://github.com/rchen14b/UniXNU-boston) iOS / XNU port. It is a
[Mu-Silicium](https://github.com/Project-Silicium/Mu-Silicium) platform package, `bostonPkg`, derived from the dizi
port's `diziPkg` (Xiaomi Redmi Pad Pro, same SoC). It embeds UniXNU's boot menu and DarwinBoot.

This repository only holds the boston overlay. `scripts/setup-tree.sh` fetches Mu-Silicium at the pinned commit and
installs the overlay into it.

## Status (2026-12-12)

| Step | Result on boston |
| --- | --- |
| `fastboot boot` of `Mu-boston.img` (RAM only, nothing flashed) | Motorola ABL accepts it; UEFI starts on the bootloader's splash framebuffer |
| UniXNU menu finds a payload behind Motorola's vendor ramdisk | Works, with the RAM-disk patch below |
| DarwinBoot hand-off → XNU entry, MMU on, `arm_init`, VM, IOKit, AMFI | Works with dizi's 2026-11-14 payload: stops at `Failed to mount root device @IOKitBSDInit.cpp:984` (no root filesystem in that payload, same as on dizi) |

## Layout

| Path | What |
| --- | --- |
| `bostonPkg/` | The platform package (goes to `Platforms/Motorola/bostonPkg`). The DSC sets a 1080×2400 framebuffer and Motorola SMBIOS strings, and uses the shared `UniXNULib` |
| `bostonPkg/Library/MemoryMapLib` | dizi's map, with the kernel range split around Motorola's `mmi_annotate` (0xADFFF000) and `ramoops` (0xAE000000) carve-outs, and HYP Reserved ending at the 0x83FC00000 bank end |
| `Resources/Configs/boston.toml` | Boot image recipe: header v4, gzip kernel, appended DTB (the same format as boston's stock boot.img) |
| `Resources/DTBs/boston.dtb` | boston's device tree, dumped from a running phone. Per-unit `/chosen` data (serial number, chip ID, battery ID, bootconfig, storage IDs) is removed; the bootloader rewrites `/chosen` at boot |
| `patches/UniXNU/` | `UniXNURamDiskDxe`: skip the LZ4 vendor ramdisk that the bootloader places in front of the payload. One version for current UniXNU core, one for core `1a71ace` |
| `docker/`, `scripts/` | Build environment and helper scripts |

The Qualcomm binary drivers come from Mu-Silicium's `Binaries/dizi` set, which is SM7435 firmware. Moving to drivers
taken from boston's own `uefi_a` partition is future work. Those drivers can't be redistributed, so contributors will
have to extract them from their own phone.

## Build and boot

```sh
# 1. Mu-Silicium with the overlay (~3 GB with submodules)
scripts/setup-tree.sh                     # -> ../Mu-Silicium

# 2. A UniXNU core checkout, with DarwinBoot and the RAM-disk patch
git clone https://github.com/UniXNU/UniXNU ../UniXNU
git -C ../UniXNU submodule update --init drivers/DarwinBoot
git -C ../UniXNU apply "$PWD/patches/UniXNU/0001-UniXNURamDiskDxe-skip-LZ4-vendor-ramdisk.patch"

# 3. Build (Docker, linux/arm64)
scripts/build.sh ../UniXNU                # -> ../Mu-Silicium/Mu-boston.img (UEFI only)

# 4. Add a UniXNU payload and boot it from RAM
scripts/pack-image.sh payload.img boston-unixnu-boot.img
fastboot boot boston-unixnu-boot.img
```

**Match the UniXNU core to the payload.** DarwinBoot's hand-off format changes between UniXNU versions. If the
UEFI's DarwinBoot is newer than the payload, the menu fails with *Not Found* and the firmware falls back to "failed to
find operating system". dizi's 2026-11-14 payload needs core `1a71ace` (DarwinBoot `5243c68`) together with the
`-core-1a71ace` patch. Payloads you build yourself should use the same core checkout as the UEFI.

## Safety

`fastboot boot` writes nothing; holding Power reboots to the bootloader or Android. Do not flash this image to
`boot_a` until it is known to work on your unit. Keep the stock `boot.img` for your firmware build.

## License

BSD-2-Clause-Patent, as Mu-Silicium and UniXNU (see `LICENSE`). Based on Mu-Silicium and the dizi port by vildangil
and contributors.
