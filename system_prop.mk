# Radio
PRODUCT_PROPERTY_OVERRIDES += \
    persist.radio.aosp_usr_pref_sel=true \
    persist.sys.fflag.override.settings_provider_model=false \
    persist.vendor.radio.aosp_usr_pref_sel=true \
    rild.libpath=/vendor/lib/libsec-ril.so \
    ro.use_data_netmgrd=false

# Enable on-screen navigation bar by default
PRODUCT_PROPERTY_OVERRIDES += \
    qemu.hw.mainkeys=0

# Early USB ADB for boot debugging
PRODUCT_PROPERTY_OVERRIDES += \
    persist.sys.usb.config=mtp,adb
