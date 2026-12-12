#
#	This file is part of the OrangeFox Recovery Project
# 	Copyright (C) 2023-2026 The OrangeFox Recovery Project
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

# Custom build info
OF_MAINTAINER := JoKeRLeE

# screen settings
OF_SCREEN_H := 2340
OF_STATUS_H := 80
OF_STATUS_INDENT_LEFT := 60
OF_STATUS_INDENT_RIGHT := 60
OF_HIDE_NOTCH := 1
OF_CLOCK_POS := 1

# Others settings
OF_QUICK_BACKUP_LIST := /boot;/data;
OF_ENABLE_LPTOOLS := 1
OF_NO_SPLASH_CHANGE := 1
OF_NO_TREBLE_COMPATIBILITY_CHECK := 1
OF_NO_ADDITIONAL_MIUI_PROPS_CHECK := 1
OF_FIX_OTA_UPDATE_MANUAL_FLASH_ERROR := 1

# Flashlight Enabler
OF_FLASHLIGHT_ENABLE :=1
OF_FL_PATH1 := /sys/class/leds/led:torch_0
OF_FL_PATH2 :=/sys/class/leds/led:switch_0

# all partition tools 
OF_ENABLE_ALL_PARTITION_TOOLS := 1

# ----- data format stuff -----
# ensure that /sdcard is bind-unmounted before f2fs data repair or format
OF_UNBIND_SDCARD_F2FS := 1

# Do not re-mount /data after the DE key has been installed: on fscrypt v2 + wrapped keys
# a second mount drops the key and the data comes back as ciphertext. This is the flag
# amiami5's cepheus tree sets for exactly this ROM family.
OF_FIX_DECRYPTION_ON_DATA_MEDIA := 1

# Never auto-patch the encrypted device on boot (no forced decrypt prompt / no auto-format).
OF_DONT_PATCH_ENCRYPTED_DEVICE := 1

# automatically wipe /metadata after data format
OF_WIPE_METADATA_AFTER_DATAFORMAT := 1

# avoid MTP issues after data format (Experimental)
OF_BIND_MOUNT_SDCARD_ON_FORMAT := 1

# add dmctl
OF_USE_DMCTL := 1

# add frp (Experimental)
OF_ENABLE_FRP_ADDON := 1
