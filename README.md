# Redmi Note 10 (camellia) TWRP NVT Touch Fix

## 问题
TWRP 中 NVT (Novatek NT36672C) 触摸屏无法使用。

## 原因分析
1. `prebuilt/camellia.dtb` 中 touch 节点为空（只有 compatible + phandle，无 GPIO/SPI 属性）
2. TWRP prebuilt kernel 大概率未编译 `CONFIG_TOUCHSCREEN_NT36672C=y`

## 修复内容
- `prebuilt/camellia.dtb` — 已修复，包含完整的 NVT 触摸节点（reset-gpio, irq-gpio, spi 配置, MP criteria 数据）

## 还需要做
用官方内核源码重新编译 kernel，替换 prebuilt/kernel：

```bash
# 克隆官方内核
git clone --depth=1 -b camellian-t-oss https://github.com/MiCode/Xiaomi_Kernel_OpenSource.git
cd Xiaomi_Kernel_OpenSource

# 编译
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu-
make camellian_defconfig
make -j$(nproc)

# 替换 prebuilt
cp arch/arm64/boot/Image.gz <twrp>/prebuilt/kernel
cp arch/arm64/boot/dts/mediatek/camellia.dtb <twrp>/prebuilt/camellia.dtb

# 验证 NVT 驱动
strings <twrp>/prebuilt/kernel | grep "novatek,NVT-ts-spi"

# 编译 TWRP
mka recoveryimage
```

或直接运行 `./build_twrp_kernel.sh` 一键编译。
