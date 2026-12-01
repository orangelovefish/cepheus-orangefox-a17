#
# Copyright 2022 The Android Open Source Project
#
#  Copyright (C) 2021-2026 The OrangeFox Recovery Project
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#      http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.
#
# cepheus device tree for fox_16.0 (Android 16 / OrangeFox R12.1)
# Ported from ofox_12.1-legacy. See README-A16-PORT.md for the change list.
#

# For building with minimal manifest
ALLOW_MISSING_DEPENDENCIES := true

# Architecture
TARGET_ARCH := arm64
TARGET_ARCH_VARIANT := armv8-2a
TARGET_CPU_ABI := arm64-v8a
TARGET_CPU_ABI2 :=
TARGET_CPU_VARIANT := generic
TARGET_CPU_VARIANT_RUNTIME := cortex-a76

TARGET_2ND_ARCH := arm
TARGET_2ND_ARCH_VARIANT := armv8-2a
TARGET_2ND_CPU_ABI := armeabi-v7a
TARGET_2ND_CPU_ABI2 := armeabi
TARGET_2ND_CPU_VARIANT := generic
TARGET_2ND_CPU_VARIANT_RUNTIME := cortex-a76

ENABLE_CPUSETS := true
ENABLE_SCHEDBOOST := true
TARGET_SUPPORTS_64_BIT_APPS := true
TARGET_IS_64_BIT := true
BOARD_VENDOR := xiaomi

# Assert
TARGET_OTA_ASSERT_DEVICE := cepheus

# Bootloader
PRODUCT_PLATFORM := msmnile
TARGET_BOOTLOADER_BOARD_NAME := msmnile
TARGET_NO_BOOTLOADER := true
TARGET_USES_UEFI := true

# Platform
TARGET_BOARD_PLATFORM := msmnile
TARGET_BOARD_PLATFORM_GPU := qcom-adreno640
QCOM_BOARD_PLATFORMS += msmnile

# Kernel
BOARD_KERNEL_CMDLINE := androidboot.hardware=qcom androidboot.console=ttyMSM0 androidboot.memcg=1 lpm_levels.sleep_disabled=1 msm_rtb.filter=0x237 service_locator.enable=1 swiotlb=2048 loop.max_part=7 androidboot.usbcontroller=a600000.dwc3
BOARD_KERNEL_CMDLINE += androidboot.fstab_suffix=qcom
BOARD_KERNEL_CMDLINE += androidboot.init_fatal_reboot_target=recovery
BOARD_KERNEL_CMDLINE += androidboot.boot_devices=soc/1d84000.ufshc

BOARD_KERNEL_BASE := 0x00000000
BOARD_KERNEL_PAGESIZE := 4096
BOARD_KERNEL_TAGS_OFFSET := 0x00000100
BOARD_RAMDISK_OFFSET     := 0x01000000
TARGET_KERNEL_ARCH := arm64
TARGET_KERNEL_HEADER_ARCH := arm64

# Android 16 renamed BOARD_BOOTIMG_HEADER_VERSION -> BOARD_BOOT_HEADER_VERSION
# (the old name has 0 references anywhere in android-16.0.0_r1 build/make and
# 0 in OrangeFox fox_16.0/orangefox.mk, which reads the new name and warns
# "Defaulting to v1" when it is empty). Header v1 is correct for cepheus: it is
# a 2019 non-A/B device with no vendor_boot partition, so v3/v4 is not an option.
BOARD_BOOT_HEADER_VERSION := 1
BOARD_INCLUDE_RECOVERY_DTBO := true
BOARD_MKBOOTIMG_ARGS := --ramdisk_offset $(BOARD_RAMDISK_OFFSET) --tags_offset $(BOARD_KERNEL_TAGS_OFFSET) --header_version $(BOARD_BOOT_HEADER_VERSION)

# Prebuilt Kernel (4.14.336-openela; gzip-only ramdisk support - do NOT
# enable LZ4/LZMA ramdisk compression, sm8150 defconfig has CONFIG_RD_LZ4 unset)
TARGET_PREBUILT_KERNEL := device/xiaomi/cepheus/prebuilt/Image.gz-dtb
BOARD_PREBUILT_DTBOIMAGE := device/xiaomi/cepheus/prebuilt/dtbo.img

# Fstab and flags
BOARD_HAS_LARGE_FILESYSTEM := true
TARGET_RECOVERY_FSTAB := device/xiaomi/cepheus/recovery/root/system/etc/recovery.fstab

# Build workarounds
TARGET_SUPPORTS_64_BIT_APPS := true
BUILD_BROKEN_DUP_RULES := true
BUILD_BROKEN_ELF_PREBUILT_PRODUCT_COPY_FILES := true
BUILD_BROKEN_MISSING_REQUIRED_MODULES := true

# Avb
BOARD_AVB_ENABLE := true
BOARD_AVB_MAKE_VBMETA_IMAGE_ARGS += --flags 3
# NOTE: no BOARD_AVB_ROLLBACK_INDEX here. It used to be derived from
# PLATFORM_SECURITY_PATCH_TIMESTAMP, which Android 16 forbids a device tree
# from setting (see version_util.mk); leaving it unset keeps the same
# rollback behaviour the 12.1 build had for the recovery partition.
BOARD_AVB_RECOVERY_KEY_PATH := external/avb/test/data/testkey_rsa4096.pem
BOARD_AVB_RECOVERY_ALGORITHM := SHA256_RSA4096
BOARD_AVB_RECOVERY_ROLLBACK_INDEX := 1
BOARD_AVB_RECOVERY_ROLLBACK_INDEX_LOCATION := 1

# Partitions
BOARD_FLASH_BLOCK_SIZE := 262144 # (BOARD_KERNEL_PAGESIZE * 64)
BOARD_BOOTIMAGE_PARTITION_SIZE := 134217728
BOARD_DTBOIMG_PARTITION_SIZE := 33554432
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 67108864
BOARD_CACHEIMAGE_PARTITION_SIZE := 268435456

# super (QTI dynamic partitions) - cepheus 64 GiB-class layout.
# system + vendor + cust must add up to BOARD_SUPER_PARTITION_SIZE exactly;
# the workflow hard-asserts sum == 6442450944 before building.
BOARD_SUPER_PARTITION_SIZE := 6442450944
BOARD_QTI_DYNAMIC_PARTITIONS_SIZE := 6438256640 # (BOARD_SUPER_PARTITION_SIZE - 4MiB)
BOARD_SUPER_PARTITION_BLOCK_DEVICES := system vendor cust
BOARD_SUPER_PARTITION_SYSTEM_DEVICE_SIZE := 3758096384
BOARD_SUPER_PARTITION_VENDOR_DEVICE_SIZE := 1610612736
BOARD_SUPER_PARTITION_CUST_DEVICE_SIZE := 1073741824
BOARD_SUPER_PARTITION_METADATA_DEVICE := system
BOARD_SUPER_PARTITION_GROUPS := qti_dynamic_partitions
BOARD_QTI_DYNAMIC_PARTITIONS_PARTITION_LIST := product system system_ext odm vendor

BOARD_CUSTIMAGE_PARTITION_SIZE := 1073741824
BOARD_CUSTIMAGE_FILE_SYSTEM_TYPE := ext4
TARGET_COPY_OUT_CUST := cust

# FS type
BOARD_PRODUCTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEMIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_SYSTEM_EXTIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_VENDORIMAGE_FILE_SYSTEM_TYPE := erofs
BOARD_ODMIMAGE_FILE_SYSTEM_TYPE := erofs

BOARD_CACHEIMAGE_FILE_SYSTEM_TYPE := ext4
BOARD_USERDATAIMAGE_FILE_SYSTEM_TYPE := f2fs
BOARD_USES_METADATA_PARTITION := true
TARGET_USERIMAGES_USE_F2FS := true

TARGET_COPY_OUT_ODM := odm
TARGET_COPY_OUT_PRODUCT := product
TARGET_COPY_OUT_SYSTEM_EXT := system_ext
TARGET_COPY_OUT_VENDOR := vendor

BOARD_ROOT_EXTRA_FOLDERS := bluetooth dsp firmware persist
BOARD_SUPPRESS_SECURE_ERASE := true

# Properties
TARGET_SYSTEM_PROP += device/xiaomi/cepheus/system.prop

# Recovery
BOARD_HAS_LARGE_FILESYSTEM := true
TARGET_RECOVERY_PIXEL_FORMAT := RGBX_8888
LC_ALL := C

# TWRP specific build flags
TW_THEME := portrait_hdpi
RECOVERY_SDCARD_ON_DATA := true
TARGET_RECOVERY_QCOM_RTC_FIX := true
TW_EXCLUDE_DEFAULT_USB_INIT := true
TW_EXTRA_LANGUAGES := true
TW_USE_TOOLBOX := true
TW_INCLUDE_RESETPROP := true
TW_INCLUDE_LIBRESETPROP := true
TW_INPUT_BLACKLIST := "hbtp_vm"
TW_BRIGHTNESS_PATH := "/sys/class/backlight/panel0-backlight/brightness"
TW_MAX_BRIGHTNESS := 2047
TW_DEFAULT_BRIGHTNESS := 1200
TW_Y_OFFSET := 80
TW_H_OFFSET := -80
TWRP_INCLUDE_LOGCAT := true
TARGET_USES_LOGD := true
TARGET_USES_MKE2FS := true
TW_NO_SCREEN_BLANK := true
TW_EXCLUDE_APEX := true
TW_PREPARE_DATA_MEDIA_EARLY := true
TW_INCLUDE_FASTBOOTD := true
TW_USE_HEALTH_SERVICES_FOR_BATTERY := true

# ---- 64 MiB budget: dropped vs the 12.1 tree ----
# TW_INCLUDE_NTFS_3G  : ntfs-3g + fuse (approx 2.2 MB in ramdisk)
# TW_INCLUDE_PYTHON   : CPython runtime (approx 5-7 MB in ramdisk)
# TW_INCLUDE_REPACKTOOLS re-enabled only if space allows after first build;
# kept OFF here to stay under BOARD_RECOVERYIMAGE_PARTITION_SIZE.
# Note: ramdisk is gzip only on this kernel, so compression tricks cannot help.

# ---- OrangeFox 16.0 build switches (new OF_ namespace) ----
# UI / maintainer settings live in fox_cepheus.mk (all OF_* names verified
# present in fox_16.0/orangefox.mk).
FOX_VANILLA_BUILD := 1
OF_DISABLE_MIUI_SPECIFIC_FEATURES := 1
OF_DISABLE_OTA_MENU := 1

# crypto / decryption: cepheus ships HIDL keymaster@4.0 + gatekeeper@1.0
# binaries in prebuilt/, so pin the keymaster version used by prepdecrypt.sh
# instead of relying on runtime auto-detection (a wrong pick silently breaks
# /data decryption, and there is no second chance on a user's device).
# (OF_USE_MAGISKBOOT is already forced to 1 by fox_16.0/orangefox.mk.)
OF_DEFAULT_KEYMASTER_VERSION := 4.0
TW_FORCE_KEYMASTER_VER := true
