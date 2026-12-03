#
#	This file is part of the OrangeFox Recovery Project
# 	Copyright (C) 2021-2026 The OrangeFox Recovery Project
#
#	OrangeFox is free software: you can redistribute it and/or modify
#	it under the terms of the GNU General Public License as published by
#	the Free Software Foundation, either version 3 of the License, or
#	any later version.
#
#	OrangeFox is distributed in the hope that it will be useful,
#	but WITHOUT ANY WARRANTY; without even the implied warranty of
#	MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#	GNU General Public License for more details.
#
# 	This software is released under GPL version 3 or any later version.
#	See <http://www.gnu.org/licenses/>.
#
# 	Please maintain this if you use this script or any part of it
#

FDEVICE="cepheus"
#set -o xtrace

fox_get_target_device() {
local chkdev=$(echo "$BASH_SOURCE" | grep $FDEVICE)
   if [ -n "$chkdev" ]; then
      FOX_BUILD_DEVICE="$FDEVICE"
   else
      chkdev=$(set | grep BASH_ARGV | grep $FDEVICE)
      [ -n "$chkdev" ] && FOX_BUILD_DEVICE="$FDEVICE"
   fi
}

if [ -z "$1" -a -z "$FOX_BUILD_DEVICE" ]; then
   fox_get_target_device
fi

if [ "$1" = "$FDEVICE" -o "$FOX_BUILD_DEVICE" = "$FDEVICE" ]; then
	# Build identity (fox_14.1/orangefox.mk consumes all three).
	export FOX_VARIANT=Legacy
	export FOX_BUILD_TYPE=Unofficial
	export FOX_MAINTAINER_PATCH_VERSION=2

	# Only flags that fox_14.1/orangefox.mk actually consumes. Verified reference
	# counts against the real fox_14.1 file: FOX_USE_BASH_SHELL=0, FOX_ASH_IS_BASH=0,
	# FOX_USE_ZSTD_BINARY=0, FOX_USE_DATE_BINARY=0, FOX_USE_TAR_BINARY=0,
	# FOX_USE_ZIP_BINARY=0, FOX_USE_SED_BINARY=0, FOX_USE_XZ_UTILS=0,
	# FOX_USE_TWRP_RECOVERY_IMAGE_BUILDER=0, FOX_DELETE_AROMAFM=0,
	# FOX_USE_FSCK_EROFS_BINARY=0, FOX_USE_BUSYBOX_BINARY=0.
	# They were dropped rather than carried over from the 12.1 tree: on 14.1 they
	# are dead flags, and a dead flag that looks alive is worse than no flag.
	export FOX_USE_LZ4_BINARY=1
	export FOX_ENABLE_APP_MANAGER=1
	export FOX_DELETE_MAGISK_ADDON=1

	# FOX_VANILLA_BUILD / OF_DISABLE_MIUI_SPECIFIC_FEATURES / OF_DISABLE_OTA_MENU
	# live in BoardConfig.mk so they cannot drift with the shell environment.

	# NOTE: FOX_ENABLE_KERNELSU_NEXT_SUPPORT is deliberately absent, not commented.
	# fox_14.1/orangefox.mk:837-840 hard-errors when it is 1 on a non-Virtual_AB
	# device ("only valid for Virtual_AB devices with a GKI 5.x or 6.x kernel").
	# cepheus is non-A/B on a 4.14 kernel; SukiSU is flashed externally.

	if [ -z "$FOX_BUILD_DEVICE" -a -z "$BASH_SOURCE" ]; then
		echo "I: This script requires bash. Not processing the $FDEVICE $(basename $0)"
	fi
fi
#
