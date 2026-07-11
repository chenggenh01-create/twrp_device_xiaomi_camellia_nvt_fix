# Changes

## prebuilt/camellia.dtb
- **Before**: touch 节点为空壳 (compatible + phandle only)
- **After**: 完整的 NVT 触摸节点，包含:
  - `compatible = "novatek,NVT-ts-spi"`
  - `reg = <0x00 0x00>`
  - `status = "ok"`
  - `spi-max-frequency = <0x927c00>` (9.6MHz)
  - `novatek,reset-gpio = <&pio 15 0x00>`
  - `novatek,irq-gpio = <&pio 14 0x2001>`
  - `novatek,swrst-n8-addr = <0x03F0FE>`
  - `novatek,spi-rd-fast-addr = <0x03F310>`
  - `novatek,mp-support-dt`
  - 完整的 MP criteria 数据 (594E, 5949, 594C, 5958)
