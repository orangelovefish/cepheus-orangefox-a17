# device-tree-12.1 — cepheus overlay for PixelOS 17 (fox_12.1)

This directory is **not** a standalone device tree. `ofox-cepheus.yml` clones
`JoK3rLeE/twrp_cepheus` (branch `ofox_12.1-legacy`) into `device/xiaomi/cepheus`
and then copies every file below on top of it ("Apply cepheus A17 overlay" step).
Everything not listed here stays upstream.

## Why an overlay instead of editing the upstream repo

The upstream tree is still built for an Android 9/10-era ROM. The device now runs
PixelOS 17 with a retrofit super partition and EROFS logical partitions, so six
things had to change. Keeping them here makes every deviation auditable in one
`git log` and leaves the upstream clone untouched.

## What changed, and the evidence behind each change

All values were read off the device on 2026-12-13 unless stated otherwise.

### 1. `BoardConfig.mk` — cmdline

```
BOARD_KERNEL_CMDLINE += androidboot.super_partition=system androidboot.dynamic_partitions=true
```

The ROM boots with `androidboot.super_partition=system` (verified in `/proc/cmdline`).
Without it `fs_mgr` looks for `/dev/block/by-name/super`, which does not exist on
cepheus (the super set is `system`=`/dev/block/sde54` + `vendor`=`sde53` + `cust`=`sda30`),
so no logical partition can be mapped.

`skip_initramfs` is deliberately **not** set: the recovery ramdisk has to stay in the
boot chain. The workflow asserts its absence.

### 2. `BoardConfig.mk` — header v2 + real DT

```
BOARD_BOOTIMG_HEADER_VERSION := 2
BOARD_MKBOOTIMG_ARGS += --dtb $(DEVICE_PATH)/prebuilt/dtb
```

Stock `boot.img` **and** stock `recovery.img` both report:

| field | value |
|---|---|
| `header_version` | 2 |
| `dtb_size` | `0x001b41c0` = 1786304 B |
| `dtb_addr` | `0x01f00000` |
| `recovery_dtbo_size` | `0x003a1000` = 3805184 B (page-aligned from `total_size` 3802431) |

The upstream tree used header v1, which carries neither a `dtb` nor a
`recovery_dtbo` section — on SM8150 that is precisely the black-screen /
dead-touch symptom, because the ABL has no DT to hand to the kernel.

`prebuilt/dtb` is the `dtb` section extracted verbatim from the live `boot.img`
(4 concatenated FDTs, `d00dfeed`, 1786304 B — matching `dtb_size` exactly).
`prebuilt/dtbo.img` is the `recovery_dtbo` section extracted from the live
`recovery` partition, truncated to its container `total_size` (3802431 B).

The kernel is **not** `Image.gz-dtb`: stock uses a plain `Image.gz` plus a separate
dtb section, so the overlay does the same and CI downloads the kernel at build time.

### 3. `recovery.fstab` — EROFS fallbacks

PixelOS 17 ships `system`, `system_ext`, `product`, `vendor`, `odm` (`dm-0`..`dm-4`)
as EROFS. Only `vendor`/`odm` had an `erofs` row; `system`/`system_ext`/`product`
could only be probed as ext4 and failed to mount. One `erofs ro` row was added per
partition, after the existing ext4 row so probing order is unchanged.

### 4. `twrp.flags` — `/recovery` and `/cust`

Without a `/recovery` row, Install → Image cannot see the recovery partition at
all, so `recovery.img` could be neither flashed nor backed up from inside TWRP:

```
/recovery  emmc  /dev/block/bootdevice/by-name/recovery  flags=backup=1;flashimg=1;display="Recovery"
/cust      ext4  /dev/block/bootdevice/by-name/cust      flags=display="Cust"
```

The bogus `/system_root ext4 /dev/block/bootdevice/by-name/system` row was removed:
`by-name/system` is the super metadata block device, not a mountable filesystem.

### 5. `fox_cepheus.mk` — decryption switches

```
OF_FIX_DECRYPTION_ON_DATA_MEDIA := 1
OF_DONT_PATCH_ENCRYPTED_DEVICE  := 1
```

`OF_FIX_DECRYPTION_ON_DATA_MEDIA` is the one that matters: on fscrypt v2 +
wrapped keys, re-mounting `/data` after the DE key is installed drops the key and
the data comes back as ciphertext. `OF_UNBIND_SDCARD_F2FS` and
`OF_WIPE_METADATA_AFTER_DATAFORMAT` were already present upstream.

`OF_USE_LZMA_COMPRESSION` is **not** enabled: the r25 kernel does report
`CONFIG_RD_LZMA=y`, but the image fits in the 64 MiB partition with gzip and the
extra compression step is one more thing that can fail. Revisit only if size ever
becomes a problem.

### 6. TEE blobs replaced with the ones currently on `/vendor`

| file | overlay (from `/vendor`) | previous tree |
|---|---|---|
| `system/bin/qseecomd` | 16496 B | 16504 B |
| `vendor/lib64/libQSEEComAPI.so` | 40816 B | 40824 B |
| `vendor/lib64/hw/android.hardware.gatekeeper@1.0-impl-qti.so` | 37864 B | 37856 B |
| `vendor/lib64/libqtikeymaster4.so` | 151072 B | 151072 B (identical hash) |

The old blobs were one build behind the ROM's QSEECom. `libqtikeymaster4.so`
matching byte-for-byte is the good news: the TEE keymaster protocol is unchanged,
so the Keymaster 4.0/4.1 + Gatekeeper 1.0 path still applies. `libqcbor.so`,
`libdrmfs.so`, `libkeymasterdeviceutils.so`, `libkeymasterutils.so` and
`android.hardware.gatekeeper@1.0.so` are included at the versions the ROM ships so
the three replaced binaries link against the same code they were built with.

`readelf -d` on all three shows only standard platform libraries
(`libc/libm/libdl/liblog/libutils/libcutils/libc++`) plus vendor libraries that
are already present in the tree — no new-API dependency was introduced.

## Build inputs pinned by CI

`ofox-cepheus.yml` downloads the kernel and verifies it before use:

```
URL    https://github.com/orangelovefish/cepheus-bakasu-kernel/releases/download/a17-bakasu-r25/Image.gz
size   20574893
sha256 3b05707129d9596fb57dd9c69bf36684ca57fadc0be6e98cf4a0d4b8f7a47697
```

That asset is byte-identical to the gzip stream inside the device's live `boot.img`
(same sha256, same raw Image of 52814336 B, banner
`#1 SMP PREEMPT Sat Dec 12 12:04:54 UTC 2026`), so the recovery runs exactly the
kernel the ROM runs — same EROFS, dm-default-key and FTS touch drivers.

## Post-build assertions

`Assert artifacts` refuses to publish unless all four pass:

1. `recovery.img` ≤ 67108864 B (the real partition size, read with `blockdev`);
2. header v2 with non-empty `dtb` and `recovery_dtbo`, cmdline contains
   `androidboot.super_partition=system` and `androidboot.dynamic_partitions=true`,
   no `skip_initramfs`, and the computed payload end fits the partition;
3. the packed ramdisk really contains `/recovery ... flashimg=1`, three `erofs`
   rows, an executable `system/bin/qseecomd` and `vendor/lib64/libQSEEComAPI.so`;
4. the packed kernel banner is `Linux version 4.14.357-openela`.

## Not yet proven

The image has **not** been booted on hardware. Decryption of the current
`/data` is very likely but unverified: the device is 6-digit PIN
(`credentialType=3`, `pinLength=6`), spblob is v3, the protector handle matches the
`sp-handle` in `locksettings.db`, and there is no `.weaver` file, so OrangeFox's
vold should take the gatekeeper password-handle path. The first real test is
`fastboot boot` (not `fastboot flash`).
