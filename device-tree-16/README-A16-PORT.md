# cepheus — OrangeFox fox_16.0 (Android 16) port

Device tree ported from `JoK3rLeE/twrp_cepheus` branch `ofox_12.1-legacy`
(74 files, 19.3 MB) to the OrangeFox `fox_16.0` manifest
(AOSP `android-16.0.0_r1` + OrangeFox forks).

Baseline that this port must preserve: release `ofox-12.1-6`
(`OrangeFox-R12.0_2_Legacy-Unofficial-cepheus.zip`, 49193106 B;
`recovery-cepheus.img`, 67108864 B).

## What changed and why

### 1. `BOARD_BOOTIMG_HEADER_VERSION` -> `BOARD_BOOT_HEADER_VERSION`

Android 16 renamed the variable. `build/make/core/Makefile` in
`android-16.0.0_r1` contains **no** reference to `BOARD_BOOTIMG_HEADER_VERSION`
(grep returns 0 hits), and OrangeFox `fox_16.0/orangefox.mk` reads
`BOARD_BOOT_HEADER_VERSION` and warns *"'BOARD_BOOT_HEADER_VERSION' is not set.
Defaulting to v1"* when it is empty.

The old name still expanded inside our own `BOARD_MKBOOTIMG_ARGS`, so the image
would have been built with `--header_version 1` anyway — but the compiled-in
`BOARD_BOOT_HEADER_VERSION` macro in `bootable/recovery` would have been `1`
by default rather than via our declaration, and any future device-tree reader
looking for the A16 name would see nothing. Now declared once under the A16
name.

Header v1 is intentional and unchanged: cepheus is a 2019 non-A/B device with a
legacy boot header. Do **not** raise this to v3/v4 — a v4 header requires a
`vendor_boot` partition, which cepheus does not have.

### 2. `patch_cust` fixed in the tree (no runtime `sed`)

The 12.1 workflow patched `BOARD_SUPER_PARTITION_BLOCK_DEVICES` with `sed`
whenever `inputs.patch_cust == 1`. That is now hard-coded here:

    BOARD_SUPER_PARTITION_BLOCK_DEVICES := system vendor cust
    BOARD_SUPER_PARTITION_SYSTEM_DEVICE_SIZE := 3758096384
    BOARD_SUPER_PARTITION_VENDOR_DEVICE_SIZE := 1610612736
    BOARD_SUPER_PARTITION_CUST_DEVICE_SIZE   := 1073741824
    BOARD_SUPER_PARTITION_SIZE               := 6442450944

`3758096384 + 1610612736 + 1073741824 = 6442450944` exactly, which is what
AOSP `tools/releasetools/check_partition_sizes.py` (`_CheckSuperPartitionSize`,
`CheckEq`) enforces. The workflow still re-asserts the sum before building, so a
future edit that breaks the arithmetic fails fast instead of producing an
unflashable super image.

The `patch_cust` workflow input is therefore not used by the 16.0 workflow.

### 3. `OF_*` variable namespace

`fox_16.0/orangefox.mk` has 9 hard `$(error "X" is obsolete ...)` guards. The
12.1 tree used several of the now-obsolete names; all were migrated:

| 12.1 name | 16.0 name |
|---|---|
| `OF_TARGET_DEVICES` | `FOX_TARGET_DEVICES` |
| `OF_VANILLA_BUILD` | `FOX_VANILLA_BUILD` |
| `OF_AB_DEVICE` / `OF_VIRTUAL_AB_DEVICE` | not set (cepheus is non-A/B) |
| `OF_PATCH_VBMETA_FLAG` | not set |
| `OF_VENDOR_BOOT_RECOVERY` | not set (no vendor_boot partition) |
| `FOX_USE_LZ4_COMPRESSION` / `FOX_USE_LZMA_COMPRESSION` | not set (see §4) |
| `FOX_ADVANCED_SECURITY` | not set |
| `OF_VANILLA_BUILD` | `FOX_VANILLA_BUILD` |

`FOX_USE_BASH_SHELL` is **no longer referenced** in `fox_16.0/orangefox.mk`
(0 hits) — bash is built unconditionally from `external/bash`, so every
`FOX_USE_*_BINARY` / `FOX_ASH_IS_BASH` export inherited from 12.1 is dead and
was dropped from `vendorsetup.sh`. Likewise `FOX_USE_DATE/TAR/ZIP/SED/XZ_UTILS`
and `FOX_USE_BUSYBOX_BINARY` have 0 references in 16.0.

`FOX_ENABLE_KERNELSU_NEXT_SUPPORT` is dropped entirely from `vendorsetup.sh`
(not commented out, not patched by the workflow). cepheus is non-VAB with a
4.14 kernel, and `orangefox.mk:840` hard-errors on that combination. SukiSU is
flashed externally on this device, so the in-recovery payload is not wanted.

### 4. Ramdisk compression stays gzip

`LineageOS/android_kernel_xiaomi_sm8150` (`lineage-22.2`) has
`CONFIG_RD_XZ`, `CONFIG_RD_LZO` and `CONFIG_RD_LZ4` all unset — only gzip is
available. Android 16 `build/make` only supports `BOARD_RAMDISK_USE_LZ4`
(there is no LZMA path at all in 16.0), and LZ4 would be unbootable on this
kernel. So no compression trick can be used to fit the 64 MiB budget; size has
to come from dropping features.

### 5. 64 MiB budget accounting

| item | bytes |
|---|---|
| `BOARD_RECOVERYIMAGE_PARTITION_SIZE` | 67108864 |
| `prebuilt/Image.gz-dtb` | 17671124 |
| `prebuilt/dtbo.img` | 233680 |
| `recovery/root` payload | ~1960000 |
| **left for recovery ramdisk** | **~46900000** |

A 12.1-built recovery ramdisk fit in this. The 16.0 recovery ramdisk is larger
(AOSP 16 base + bash + nano + vim + htop built from source), so the following
were dropped from the 12.1 configuration and stay off until a build proves the
number:

- `TW_INCLUDE_NTFS_3G` (~2.2 MB)
- `TW_INCLUDE_PYTHON` (~5-7 MB)
- `TW_INCLUDE_REPACKTOOLS` (re-enable only if the first build leaves headroom)

If the first build overshoots, the options in order of least harm are:
drop `TW_EXCLUDE_APEX` (it shrinks the ramdisk), then `OF_ENABLE_LPTOOLS`,
then `vim`/`htop` from `vendor/twrp/config/packages.mk`.

### 6. Kernel/DTBO are prebuilts

    TARGET_PREBUILT_KERNEL := device/xiaomi/cepheus/prebuilt/Image.gz-dtb
    BOARD_PREBUILT_DTBOIMAGE := device/xiaomi/cepheus/prebuilt/dtbo.img

`vendor/twrp/build/tasks/kernel.mk` builds from source only when
`TARGET_KERNEL_SOURCE` is set; with `TARGET_PREBUILT_KERNEL` and no
`TARGET_KERNEL_SOURCE` it takes the prebuilt path. Nothing in the A16 tree
needs a kernel source checkout, so the CI job never builds a kernel.

`BOARD_INCLUDE_RECOVERY_DTBO := true` stays: with header v1 `mkbootimg` hashes
`recovery_dtbo` into the image id and `core/Makefile:2742-2748` passes
`--recovery_dtbo $(BOARD_PREBUILT_DTBOIMAGE)`. Dropping it would change the
image id and, on this bootloader, the dtb selection.

### 7. Dropped device-tree paths and variables

- `DEVICE_PATH` is not defined in A16's build system for this tree; every use
  was replaced with the literal `device/xiaomi/cepheus`.
- `PLATFORM_SECURITY_PATCH` must not be set by a device tree in A16
  (`build/make/core/version_util.mk`), so the whole block is gone. Relatedly
  `BOARD_AVB_ROLLBACK_INDEX` was removed: it was derived from the security
  patch timestamp, and with that gone it would have silently changed value.
- `TARGET_RECOVERY_ROOT_OUT_PROP` is obsolete in A16.
- `BOARD_AVB_ROLLBACK_INDEX` and the `OF_USE_MAGISKBOOT` duplicate were removed
  (`OF_USE_MAGISKBOOT` is hard-coded to 1 inside 16.0).
- `PRODUCT_USE_DYNAMIC_PARTITION_SIZE` is derived automatically from
  `PRODUCT_USE_DYNAMIC_PARTITIONS` (`core/product_config.mk:504`), so it is not
  set here.

## Verified against the fox_16.0 sources (not assumed)

Checked by reading the actual branch contents, not documentation:

- `Manifest/default.xml` includes `twrp-default.xml`; `external/bash`,
  `external/nano`, `external/libncurses`, `external/ntfs-3g` come from
  `twrp-default.xml`; `external/libvterm`, `external/zip` from
  `fox.xml`. `external/avb`, `bootable/recovery`, `external/e2fsprogs`,
  `external/f2fs-tools`, `system/tools/mkbootimg`, `prebuilts/misc` are all
  present and **none** of them appear in the 600 `remove-project` entries of
  `remove-minimal.xml`.
- `vendor/twrp/config/common.mk` in `fox_16.0` really is the TWRP common
  product file (`PRODUCT_BRAND ?= twrp`), `vendor/twrp/config/packages.mk`
  carries `bash nano vim htop ...`, and `vendor/twrp/build/envsetup.sh` exists.
- `build/release/release_configs/bp2a.textproto` exists in
  `android-16.0.0_r1`, so the lunch target is `twrp_cepheus-bp2a-eng`
  (the 12.1 target was `twrp_cepheus-eng`).
- A16 `mkbootimg.py` accepts `--header_version`, `--ramdisk_offset`,
  `--tags_offset`, `--pagesize`, `--os_version`, `--os_patch_level`, so
  `BOARD_MKBOOTIMG_ARGS` as written is valid for 16.0.
- `BOARD_SEPOLICY_DIRS` is still consumed in A16 (via
  `core/soong_config.mk`, `BoardVendorSepolicyDirs`), so
  `sepolicy/recovery-sepolicy.mk` needs no change.

## Not verified — must be proven by the first `validate` run

These are the things a `validate` run is meant to answer. None has been
confirmed yet, and none should be asserted as working:

1. `lunch twrp_cepheus-bp2a-eng` resolves and `TARGET_DEVICE=cepheus`.
2. `get_build_var BOARD_RECOVERYIMAGE_PARTITION_SIZE` returns 67108864.
3. `vendorsetup.sh` is still sourced by 16.0 `envsetup.sh` within
   `maxdepth 4` of `device/` (it is at `device/xiaomi/cepheus`, depth 3) and
   `FOX_VARIANT` gets set.
4. Kati accepts the whole variable set — A16 validates board variables
   strictly (`_board_true_false_vars`, `_board_strip_list`).
5. `external/bash` / `nano` actually build on this tree (they are pulled from
   `twrp-default.xml`, but building from source in an A16 Soong tree is new).

## The 350-minute practical limit

The 16.0 manifest syncs 446 projects / ~82 GB; the nabu reference run spent
17m06s in `repo sync` alone and its build step was killed after 47 minutes.
The 12.1 build here took 48m12s (55m25s total). A 16.0 build is not going to
fit in the same envelope. `timeout-minutes` is set to 350, but the real
constraint is the sync: it must complete, and then the build must finish with
what is left. Treat the first `build` run as a measurement exercise, expect it
to be cut off, and read where it stopped rather than assuming failure means a
broken tree.
