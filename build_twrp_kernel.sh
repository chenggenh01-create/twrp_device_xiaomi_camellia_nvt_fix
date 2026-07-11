#!/bin/bash
set -e

# ============================================
# Redmi Note 10 (camellia) TWRP NVT Touch Fix
# Build kernel from official source with NVT driver
# ============================================

KERNEL_URL="https://github.com/MiCode/Xiaomi_Kernel_OpenSource.git"
KERNEL_BRANCH="camellian-t-oss"
DEFCONFIG="camellian_defconfig"
TWRP_DEVICE_DIR="twrp_device_xiaomi_camellia"

echo "=== Step 1: Clone official kernel source ==="
if [ ! -d "kernel_src" ]; then
    git clone --depth=1 -b ${KERNEL_BRANCH} ${KERNEL_URL} kernel_src
fi
cd kernel_src

echo "=== Step 2: Verify NVT driver is in defconfig ==="
grep -q "CONFIG_TOUCHSCREEN_NT36672C=y" arch/arm64/configs/${DEFCONFIG} && \
    echo "OK: CONFIG_TOUCHSCREEN_NT36672C=y found" || \
    echo "WARN: NT36672C not enabled, adding it..."
grep -q "CONFIG_TOUCHSCREEN_NT36672C=y" arch/arm64/configs/${DEFCONFIG} || \
    echo "CONFIG_TOUCHSCREEN_NT36672C=y" >> arch/arm64/configs/${DEFCONFIG}

echo "=== Step 3: Set up cross-compiler ==="
# Adjust this to your toolchain path
export ARCH=arm64
export SUBARCH=arm64
if command -v aarch64-linux-gnu-gcc &>/dev/null; then
    export CROSS_COMPILE=aarch64-linux-gnu-
elif command -v aarch64-linux-android-gcc &>/dev/null; then
    export CROSS_COMPILE=aarch64-linux-android-
else
    echo "ERROR: No aarch64 cross-compiler found!"
    echo "Install with: apt install gcc-aarch64-linux-gnu"
    exit 1
fi

echo "=== Step 4: Build kernel ==="
make ${DEFCONFIG}
make -j$(nproc)

echo "=== Step 5: Copy outputs ==="
TWRP_DIR="../${TWRP_DEVICE_DIR}/prebuilt"
if [ -d "${TWRP_DIR}" ]; then
    cp arch/arm64/boot/Image.gz ${TWRP_DIR}/kernel
    cp arch/arm64/boot/dts/mediatek/camellia.dtb ${TWRP_DIR}/camellia.dtb
    echo "Copied kernel and DTB to ${TWRP_DIR}/"
else
    echo "TWRP device dir not found at ${TWRP_DIR}"
    echo "Manually copy:"
    echo "  arch/arm64/boot/Image.gz -> <twrp>/prebuilt/kernel"
    echo "  arch/arm64/boot/dts/mediatek/camellia.dtb -> <twrp>/prebuilt/camellia.dtb"
fi

echo "=== Step 6: Verify NVT driver in built kernel ==="
strings arch/arm64/boot/Image.gz | grep -q "novatek,NVT-ts-spi" && \
    echo "OK: NVT driver compiled into kernel" || \
    echo "WARN: NVT driver string not found in kernel"

echo ""
echo "=== DONE ==="
echo "Build your TWRP with: mka recoveryimage"
