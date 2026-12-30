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

COMMON_PATH := device/samsung/msm8974-common

# Soong
PRODUCT_SOONG_NAMESPACES += $(LOCAL_PATH)

# Languages
$(call inherit-product, $(SRC_TARGET_DIR)/product/languages_full.mk)

# Overlays
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay
DEVICE_PACKAGE_OVERLAYS += $(LOCAL_PATH)/overlay-lineage

# Audio
PRODUCT_COPY_FILES += \
    $(COMMON_PATH)/audio/klte/audio_platform_info.xml:$(TARGET_COPY_OUT_VENDOR)/etc/audio_platform_info.xml \
    $(LOCAL_PATH)/audio/mixer_paths.xml:$(TARGET_COPY_OUT_VENDOR)/etc/mixer_paths.xml

# SC-02G libacdbloader.so reads hw_platform ("MTP") and loads /etc/acdbdata/MTP/*.acdb
PRODUCT_COPY_FILES += \
    vendor/samsung/kltedcmactive/proprietary/vendor/etc/acdbdata/Bluetooth_cal.acdb:$(TARGET_COPY_OUT_SYSTEM)/etc/acdbdata/MTP/Bluetooth_cal.acdb \
    vendor/samsung/kltedcmactive/proprietary/vendor/etc/acdbdata/General_cal.acdb:$(TARGET_COPY_OUT_SYSTEM)/etc/acdbdata/MTP/General_cal.acdb \
    vendor/samsung/kltedcmactive/proprietary/vendor/etc/acdbdata/Global_cal.acdb:$(TARGET_COPY_OUT_SYSTEM)/etc/acdbdata/MTP/Global_cal.acdb \
    vendor/samsung/kltedcmactive/proprietary/vendor/etc/acdbdata/Handset_cal.acdb:$(TARGET_COPY_OUT_SYSTEM)/etc/acdbdata/MTP/Handset_cal.acdb \
    vendor/samsung/kltedcmactive/proprietary/vendor/etc/acdbdata/Hdmi_cal.acdb:$(TARGET_COPY_OUT_SYSTEM)/etc/acdbdata/MTP/Hdmi_cal.acdb \
    vendor/samsung/kltedcmactive/proprietary/vendor/etc/acdbdata/Headset_cal.acdb:$(TARGET_COPY_OUT_SYSTEM)/etc/acdbdata/MTP/Headset_cal.acdb \
    vendor/samsung/kltedcmactive/proprietary/vendor/etc/acdbdata/Speaker_cal.acdb:$(TARGET_COPY_OUT_SYSTEM)/etc/acdbdata/MTP/Speaker_cal.acdb

# Display Device Config
PRODUCT_COPY_FILES += \
    $(COMMON_PATH)/configs/displayconfig/klte/display_id_0.xml:$(TARGET_COPY_OUT_VENDOR)/etc/displayconfig/display_id_0.xml

# Keylayouts (Active specific: 3 physical buttons + Active key)
PRODUCT_COPY_FILES += \
    $(LOCAL_PATH)/keylayout/gpio-keys.kl:$(TARGET_COPY_OUT_VENDOR)/usr/keylayout/gpio-keys.kl

# RIL Shim for SC-02G libsec-ril.so
PRODUCT_PACKAGES += \
    libshim_secril

# Vendor Blobs (SC-02G proprietary)
$(call inherit-product, vendor/samsung/kltedcmactive/kltedcmactive-vendor.mk)

# msm8974-common
$(call inherit-product, device/samsung/msm8974-common/common.mk)

# System Properties
$(call inherit-product, device/samsung/kltedcmactive/system_prop.mk)

# Common Vendor Blobs
$(call inherit-product, vendor/samsung/msm8974-common/msm8974-common-vendor.mk)
