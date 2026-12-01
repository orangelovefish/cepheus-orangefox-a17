#
# Copyright 2022 The Android Open Source Project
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

# --- Android 16 port notes ----------------------------------------------
# product/gsi_keys.mk no longer exists in android-16.0.0_r1 (404 upstream).
# developer_gsi_keys.mk still exists and supersedes it.
# PRODUCT_TARGET_VNDK_VERSION is gone from the A16 build system (VNDK is
# deprecated in favour of PRODUCT_PRODUCT_VNDK_VERSION), so it is dropped.
# ------------------------------------------------------------------------

# Configure base.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/base.mk)

# Configure core_64_bit_only.mk
$(call inherit-product, $(SRC_TARGET_DIR)/product/core_64_bit_only.mk)

# Configure gsi keys (gsi_keys.mk is removed on A16; developer_gsi_keys.mk
# is self-contained and keeps the same effect for recovery builds)
$(call inherit-product, $(SRC_TARGET_DIR)/product/developer_gsi_keys.mk)

# Project ID Quota
$(call inherit-product, $(SRC_TARGET_DIR)/product/emulated_storage.mk)

# API
PRODUCT_SHIPPING_API_LEVEL := 28

# Qcom decryption (device/qcom/twrp-common, fox_16.0)
PRODUCT_PACKAGES += \
    qcom_decrypt \
    qcom_decrypt_fbe

# fastbootd
PRODUCT_PACKAGES += \
    android.hardware.fastboot@1.0-impl-mock \
    android.hardware.fastboot@1.0-impl-mock.recovery \
    fastbootd

# Crypto
TW_INCLUDE_CRYPTO := true
TW_INCLUDE_CRYPTO_FBE := true
TW_INCLUDE_FBE_METADATA_DECRYPT := true
BOARD_USES_QCOM_FBE_DECRYPTION := true
BOARD_USES_METADATA_PARTITION := true

# Platform
# Android 16 forbids a device tree from setting PLATFORM_SECURITY_PATCH,
# PLATFORM_VERSION or PLATFORM_VERSION_LAST_STABLE: build/make/core/
# version_util.mk hard-errors on the security patch and marks the version
# read-only, so the 12.1 tree's "date far in the future" trick is dropped
# entirely and the bp2a release config drives every version value.
# A recovery image does not need them anyway: it carries no rollback index
# and AVB here is resolved against the installed vbmeta, not rebuilt.

# Recovery
TARGET_RECOVERY_DEVICE_MODULES += libion

# Vibrator
TW_SUPPORT_INPUT_AIDL_HAPTICS := true

RECOVERY_LIBRARY_SOURCE_FILES += \
    $(TARGET_OUT_SHARED_LIBRARIES)/libion.so