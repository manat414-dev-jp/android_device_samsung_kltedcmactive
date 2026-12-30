#
# Copyright (C) 2014-2016 The CyanogenMod Project
# Copyright (C) 2017-2026 The LineageOS Project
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

# inherit from common
include device/samsung/msm8974-common/BoardConfig.mk

DEVICE_PATH := device/samsung/kltedcmactive

# Audio (SC-02G has Audience ES705 DSP)
BOARD_USES_ES705 := true

# Bluetooth
BOARD_BLUETOOTH_BDROID_BUILDCFG_INCLUDE_DIR := $(DEVICE_PATH)/bluetooth
BOARD_CUSTOM_BT_CONFIG := $(DEVICE_PATH)/bluetooth/vnd_kltedcmactive.txt
BOARD_HAVE_SAMSUNG_BLUETOOTH := true

# Build Fingerprint (SC-02G Stock 6.0.1 Marshmallow)
BUILD_FINGERPRINT := samsung/kltedcmactive/kltedcmactive:6.0.1/MMB29M/SC02GOMU2CQK4:user/release-keys

# Kernel
TARGET_KERNEL_CONFIG := lineage_kltedcmactive_defconfig
BOARD_MKBOOTIMG_ARGS += --second_offset 0x00f00000

# Kernel Command Line
BOARD_KERNEL_CMDLINE := console=null androidboot.hardware=qcom androidboot.bootdevice=msm_sdcc.1 androidboot.selinux=permissive user_debug=23 msm_rtb.filter=0x37 ehci-hcd.park=3

# Init
TARGET_INIT_VENDOR_LIB := //$(DEVICE_PATH):libinit_kltedcmactive
TARGET_RECOVERY_DEVICE_MODULES := libinit_kltedcmactive

# Legacy BLOB Support (SC-02G SecRIL)
TARGET_LD_SHIM_LIBS += \
    /vendor/lib/libsec-ril.so|libshim_secril.so

# Manifests
DEVICE_MANIFEST_FILE += $(DEVICE_PATH)/manifest.xml

# OTA Assert
TARGET_OTA_ASSERT_DEVICE := kltedcmactive,SC-02G,sc02g,klteactive,kltedcm,klte

# Partition Sizes (Extracted from KACTIVE_JPN_DCM.pit)
BOARD_BOOTIMAGE_PARTITION_SIZE := 13631488
BOARD_RECOVERYIMAGE_PARTITION_SIZE := 23068672
BOARD_SYSTEMIMAGE_PARTITION_SIZE := 2726297600
BOARD_CACHEIMAGE_PARTITION_SIZE := 209715200
BOARD_USERDATAIMAGE_PARTITION_SIZE := 12507380736

# Inherit from proprietary vendor setups
-include vendor/samsung/kltedcmactive/BoardConfigVendor.mk
-include vendor/samsung/msm8974-common/BoardConfigVendor.mk
