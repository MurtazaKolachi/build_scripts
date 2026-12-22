#!/bin/bash

# =============================
#   PenguinOS Build Script
#   Variants: Vanilla/Gapps
# =============================

set -e

# --- Remove old local manifests ---
rm -rf .repo/local_manifests
rm -rf .repo/manifests
rm -rf .repo/manifest.xml

# --- Remove replaced/extra repos before sync (avoids sync failures on re-runs) ---
rm -rf packages/resources/devicesettings \
       vendor/aospa \
       device/qcom/common \
       system/core \
       packages/modules/Connectivity \
       hardware/interfaces

# --- Init ROM repo ---
repo init --depth=1 -u https://github.com/Project-PenguinOS/manifest.git -b celerity --git-lfs

# --- Sync ROM ---
#/opt/crave/resync.sh && \
repo sync -c -j$(nproc --all) --force-sync --no-clone-bundle --no-tags --optimized-fetch --prune

# --- Clone Device Trees ---
rm -rf device/xiaomi
git clone https://github.com/MurtazaKolachi/device_xiaomi_apollo -b penguin device/xiaomi/apollo
git clone https://github.com/MurtazaKolachi/device_xiaomi_camera -b main device/xiaomi/camera

# --- Clone Vendor Trees ---
rm -rf vendor/xiaomi
git clone https://github.com/MurtazaKolachi/vendor_xiaomi_apollo -b penguin vendor/xiaomi/apollo
git clone https://gitlab.com/MurtazaKolachi/vendor_xiaomi_camera -b penguin vendor/xiaomi/camera

# --- Clone Kernel Tree ---
rm -rf kernel/xiaomi
git clone --recurse-submodules https://github.com/MurtazaKolachi/kernel_xiaomi_apollo -b penguin kernel/xiaomi/apollo

# --- Clone Hardware & QCOM Trees ---
rm -rf hardware/xiaomi
git clone https://github.com/MurtazaKolachi/android_hardware_xiaomi -b penguin hardware/xiaomi

rm -rf hardware/dolby
git clone https://github.com/Mi-Apollo/lunaris2_hardware_dolby -b 17 hardware/dolby

rm -rf hardware/qcom-caf/sm8250
git clone --depth=1 https://github.com/MurtazaKolachi/android_hardware_qcom_audio -b penguin hardware/qcom-caf/sm8250/audio
git clone --depth=1 https://github.com/LineageOS/android_hardware_qcom_display -b lineage-24.0-caf-sm8250 hardware/qcom-caf/sm8250/display

rm -rf vendor/qcom/opensource/display
git clone --depth=1 https://github.com/MurtazaKolachi/android_vendor_qcom_opensource_display -b penguin vendor/qcom/opensource/display

rm -rf bootable/deprecated-ota
git clone --depth=1 https://github.com/MurtazaKolachi/android_bootable_deprecated-ota -b penguin bootable/deprecated-ota

# --- Device Settings ---
rm -rf packages/resources/devicesettings
git clone https://github.com/Mi-Apollo/android_packages_resources_devicesettings -b lineage-24.0 packages/resources/devicesettings

# --- Forked PenguinOS / AOSP Repos (apollo & kernel 4.19 fixes) ---
rm -rf vendor/aospa
git clone --depth=1 https://github.com/MurtazaKolachi/android_vendor_aospa -b penguin vendor/aospa

rm -rf device/qcom/common
git clone --depth=1 https://github.com/MurtazaKolachi/device_qcom_common -b penguin device/qcom/common

rm -rf system/core
git clone --depth=1 https://github.com/MurtazaKolachi/system_core -b penguin system/core

rm -rf packages/modules/Connectivity
git clone --depth=1 https://github.com/MurtazaKolachi/packages_modules_Connectivity -b penguin packages/modules/Connectivity

rm -rf hardware/interfaces
git clone --depth=1 https://github.com/MurtazaKolachi/hardware_interfaces -b penguin hardware/interfaces

# --- Private Keys ---
rm -rf vendor/aospa-priv/keys
git clone https://github.com/MurtazaKolachi/keys -b main vendor/aospa-priv/keys
sed -i 's|vendor/lineage-priv/keys|vendor/aospa-priv/keys|g' vendor/aospa-priv/keys/keys.mk

# Remove output directories to be on safer side
rm -rf out/target/product/vanilla
rm -rf out/target/product/gapps

# =============================
#  Build: Vanilla & Gapps
# =============================

# --- Vanilla Build ---
echo "===== Starting Vanilla Build ====="
rm -f out/build_date.txt out/soong/build_date.txt
./rom-build.sh -l -t user -i apollo

echo "===== Handling Vanilla Output ====="
mv out/target/product/apollo out/target/product/vanilla

# --- Gapps Build ---
echo "===== Starting Gapps Build ====="
rm -f out/build_date.txt out/soong/build_date.txt
./rom-build.sh -g -t user -i apollo

echo "===== Handling Gapps Output ====="
mv out/target/product/apollo out/target/product/gapps

echo "===== Build completed successfully! ====="
