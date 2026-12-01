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
	# Build identity (fox_16.0/orangefox.mk consumes all three).
	export FOX_VARIANT=Legacy
	export FOX_BUILD_TYPE=Unofficial
	export FOX_MAINTAINER_PATCH_VERSION=2

	# fox_16.0 builds bash from external/bash unconditionally: FOX_USE_BASH_SHELL
	# has 0 references in fox_16.0/orangefox.mk, as do FOX_ASH_IS_BASH,
	# FOX_USE_DATE_BINARY, FOX_USE_TAR_BINARY, FOX_USE_ZIP_BINARY,
	# FOX_USE_SED_BINARY, FOX_USE_XZ_UTILS, FOX_USE_BUSYBOX_BINARY,
	# FOX_USE_TWRP_RECOVERY_IMAGE_BUILDER, FOX_DELETE_AROMAFM and
	# FOX_USE_FSCK_EROFS_BINARY. They are dead flags on 16.0 and were removed.

	# Still live on 16.0 (verified reference counts in orangefox.mk):
	export FOX_USE_LZ4_BINARY=1
	export FOX_ENABLE_APP_MANAGER=1
	export FOX_DELETE_MAGISK_ADDON=1

	# NOTE: FOX_ENABLE_KERNELSU_NEXT_SUPPORT is deliberately absent, not
	# commented out. cepheus is a non-VAB device with a 4.14 kernel and
	# orangefox.mk hard-errors on that combination. SukiSU is flashed
	# externally on this device; no in-recovery payload is wanted.

	# NOTE: nano is built from sources by default on 16.0 and vim/htop come in
	# via vendor/twrp/config/packages.mk. FOX_USE_NANO_EDITOR would be a hard
	# error ("is obsolete"); FOX_EXCLUDE_NANO_EDITOR stays unset so nano is kept.

	if [ -z "$FOX_BUILD_DEVICE" -a -z "$BASH_SOURCE" ]; then
		echo "I: This script requires bash. Not processing the $FDEVICE $(basename $0)"
	fi
fi

# The lunch target is declared in AndroidProducts.mk (COMMON_LUNCH_CHOICES =
# twrp_cepheus-bp2a-eng). add_lunch_combo() is a no-op on Android 16 -- it only
# prints "add_lunch_combo is obsolete. Use COMMON_LUNCH_CHOICES" -- so it must
# not be used here.
#
