# Device Tree for Samsung Galaxy S5 Active (SC-02G / kltedcmactive) — LineageOS-UL 19.1

NTT docomo **Samsung Galaxy S5 Active (`SC-02G` / `SM-G870D` / `kltedcmactive`)** 向けの **LineageOS-UL 19.1 (Android 12L / 12.1)** デバイスツリーです。

> **重要 / Legal Notice**
> このリポジトリおよび関連リポジトリには**プロプライエタリバイナリ（vendor blob）は一切含まれていません**。
> ビルドには、ご自身で所有する実機または公式ファームウェア（`SC02GOMU2CQK4`）から抽出したファイルを使用してください。

---

## Specifications
- **Device**: Samsung Galaxy S5 Active (NTT docomo SC-02G)
- **SoC**: Qualcomm Snapdragon 801 (MSM8974PRO-AC)
- **RAM / Storage**: 2 GB LPDDR3 / 16 GB eMMC 5.0
- **Display**: 1080 x 1920, 5.1" Super AMOLED
- **Physical Keys**: Home, Back, AppSwitch/Menu + Side Active Key (`BUTTON_1`)
- **Target ROM**: [LineageOS-UL](https://github.com/LineageOS-UL/android) `lineage-19.1` (Android 12.1 / 12L)

## Related Repositories (`lineage-19.1` branch)
- **Device tree**: `https://github.com/manat414-dev-jp/android_device_samsung_kltedcmactive` (`lineage-19.1`)
- **Common tree**: `https://github.com/manat414-dev-jp/android_device_samsung_msm8974-common` (`lineage-19.1`, forked from `Khalvat-M/device_samsung_msm8974-common` `12.1`)
- **Kernel**: `https://github.com/manat414-dev-jp/kernel_samsung_msm8974` (`lineage-19.1-sc02g`, forked from `Khalvat-M/kernel_samsung_msm8974` `12.1`, defconfig: `lineage_kltedcmactive_defconfig`)

---

## Build Instructions

### 1. Sync LineageOS-UL 19.1 + local manifest
```bash
mkdir -p ~/android/lineage-ul-19.1 && cd ~/android/lineage-ul-19.1
repo init -u https://github.com/LineageOS-UL/android.git -b lineage-19.1 --depth=1

mkdir -p .repo/local_manifests
curl -fsSL https://raw.githubusercontent.com/manat414-dev-jp/android_device_samsung_kltedcmactive/lineage-19.1/local_manifests/sc02g.xml \
  -o .repo/local_manifests/sc02g.xml

repo sync -c --no-clone-bundle --no-tags -j$(nproc)
```

### 2. Extract proprietary blobs locally (REQUIRED)
公式ファームウェア（`SC02GOMU2CQK4`）または実機から、`vendor/samsung/kltedcmactive` と `vendor/samsung/msm8974-common` をローカル生成してください。
```bash
cd device/samsung/kltedcmactive
./extract-files.sh /path/to/extracted_sc02g_dump_or_adb
./setup-makefiles.sh
```
※SC-02G の `libacdbloader.so` は `/system/etc/acdbdata/MTP/*.acdb` を参照します（`kltedcmactive.mk` がローカル抽出済み `vendor/samsung/kltedcmactive/proprietary/vendor/etc/acdbdata/*.acdb` をビルド時に配置します）。

### 3. Apply LineageOS-UL source patches
```bash
cd ~/android/lineage-ul-19.1
git -C frameworks/base apply device/samsung/kltedcmactive/patches/frameworks_base.patch
git -C packages/apps/LineageParts apply device/samsung/kltedcmactive/patches/packages_apps_LineageParts.patch
git -C system/netd apply device/samsung/kltedcmactive/patches/system_netd.patch
git -C system/core apply device/samsung/kltedcmactive/patches/system_core.patch
```

Patch summary:
- `frameworks_base.patch`:
  - `CollapsedStatusBarFragment`: `getContext() == null` NPE guard
  - `PackageManagerService`: `matchVerifiers()` null-array guard (fixes `system_server` soft reboot on APK installs), `DEBUG_VERIFY` guard, microG `generateFakeSignature()` flag gating + `IllegalArgumentException` guard
- `packages_apps_LineageParts.patch`:
  - `ChargingControlSettings`: catches `RuntimeException` when `HealthInterfaceService` is unavailable
- `system_netd.patch`:
  - `RouteController`: `flushStaleRoutes()` on `Init()` to avoid stale netd-owned route tables after soft reboot
- `system_core.patch`:
  - `init.zygote32.rc`: `onrestart restart vendor.wifi_hal_legacy` and `onrestart stop wpa_supplicant`

### 4. Build
```bash
cd ~/android/lineage-ul-19.1
source build/envsetup.sh
lunch lineage_kltedcmactive-userdebug
mka bacon
```

---

## Key SC-02G Fixes Included (up to v8)
- **Speaker / Audio**: `es705` enabled, Audience DSP & `mixer_paths.xml`, `gpio@d300` (`gpio-445`) `qcom,pull = <0>` for `sec_jack` (`h2w=0` speaker default), removed unsupported `compressed_offload` & `VOICE_REC_HEADSET_MIC`
- **RIL / Baseband (`SC02GOMU2CQK4`)**: `libshim_secril` (`pthread_mutexattr_settype` init shim), `rild=22` SDK override, `ro.use_data_netmgrd=false` / `ro.vendor.use_data_netmgrd=false`, `vendor.netmgrd` disabled
- **Camera**: `CameraWrapper.cpp` ABI adaptation (8B/12B `CameraMetadata`)
- **Wi-Fi (`bcmdhd`)**: preserves `nvram_net.txt_murata` across driver re-opens/resets instead of reverting to `nvram_net.txt`
- **Memory & Stability**: 1 GB LZ4 zram, `enable_adaptive_lmk=0`, `vmpressure_file_min=46080`, `dex2oat` default swap re-enabled & threads lowered to `2`, CPU wakeup IPI fix (`platsmp.c`), `CONFIG_KERNEL_XZ=y`, `CONFIG_DEFAULT_DEADLINE=y`
- **Navigation**: on-screen navbar enabled (`config_showNavigationBar=true`, `qemu.hw.mainkeys=0`), `gpio-keys.kl` updated (`WAKE`, `BUTTON_1`)

## Known Limitations / Notes
- **SELinux**: currently `androidboot.selinux=permissive` in `BoardConfig.mk`
- **Headphone jack detection**: on units with a floating `gpio-445` pin, `h2w` defaults to speaker (`0`)
- **Non-eBPF kernel (3.4)**: `TrafficController::updateUidOwnerMap()` may log harmless `ENOSYS (-38)` `NetworkPolicy` WTF entries; do **not** enable `CONFIG_NETFILTER_XT_MATCH_OWNER` because `CONFIG_NETFILTER_XT_MATCH_QTAGUID` depends on `XT_MATCH_OWNER=n` and already provides `-m owner` rev 1
- **ADB auth**: this repo intentionally does **not** patch `vendor/lineage` `ro.adb.secure=0` (keep `ro.adb.secure=1` for normal use)
