# Xiaomi Redmi A1 Kernel Build Guide

## Summary
This is a Xiaomi Redmi A1 Android kernel for MediaTek ARM64 (Cortex-A53) processor. The kernel source has dependencies on:
- MediaTek device-specific power management (UPower)
- MediaTek platform-specific IOMMU headers  
- Device-specific touchscreen and sensor drivers
- Vendor-specific sound and graphics drivers

## Prerequisites
- **Architecture**: ARM64 (aarch64)
- **Compiler**: Clang 14+ with LLVM
- **Cross-compile**: `aarch64-linux-gnu-*` toolchain

## Build Instructions

### Option 1: Full Build (If you have vendor files)
If you have the complete MediaTek/Xiaomi device trees and platform headers, use:

```bash
cd /home/ja/dtgen
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
export LLVM=1
export LLVM_IAS=1
export O=out

# Load default configuration
make mediatek_debug_defconfig

# Build
make -j$(nproc)

# Build output will be in: out/arch/arm64/boot/Image
```

### Option 2: Minimal Build (Recommended for ROM development)
For a minimal working build without vendor-specific drivers:

```bash
cd /home/ja/dtgen
mkdir -p out
cd out

# Generate minimal config
cat > .config << 'EOF'
CONFIG_ARCH_ARM64=y
CONFIG_ARCH_MEDIATEK=y
CONFIG_EXPERT=y
CONFIG_FRAME_POINTER=y
CONFIG_KALLSYMS=y

# Disable problematic features
# CONFIG_DEBUG_LOCK_ALLOC is not set
# CONFIG_LOCKDEP is not set
# CONFIG_PROVE_LOCKING is not set
# CONFIG_MTK_GPU_SUPPORT is not set
# CONFIG_DRM is not set
# CONFIG_ENERGY_MODEL is not set
# CONFIG_SCHED_ENERGY_AWARE is not set
# CONFIG_MTK_IOMMU_V2 is not set
# CONFIG_MTK_IOMMU_EXT is not set
# CONFIG_IOMMU_DMA is not set
# CONFIG_SND_SOC_MEDIATEK is not set
EOF

make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- LLVM=1 LLVM_IAS=1 oldconfig

# Build
make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- LLVM=1 LLVM_IAS=1 -j4
```

## Output Files
After successful build:
- **Kernel Image**: `out/arch/arm64/boot/Image`
- **Kernel (gzip)**: `out/arch/arm64/boot/Image.gz` (if available)
- **Device Trees**: `out/arch/arm64/boot/dts/*.dtb`
- **Modules**: `out/lib/modules/` (if CONFIG_MODULES enabled)

## Flashing to Device

### Create boot image with mkbootimg:
```bash
mkbootimg --kernel out/arch/arm64/boot/Image \
          --base 0x40078000 \
          --kernel_offset 0x00008000 \
          --ramdisk_offset 0x07c08000 \
          --tags_offset 0x07c00000 \
          --page_size 4096 \
          --ramdisk ramdisk.cpio.gz \
          --output boot.img
```

### Flash to device:
```bash
fastboot flash boot boot.img
fastboot reboot
```

## Build Configuration Options

### Important Mediatek Configs
- `CONFIG_ARCH_MEDIATEK=y` - Enable MediaTek architecture support
- `CONFIG_IRQ_DOM_STATE=y` - Domain state support
- `CONFIG_MTK_SCHED_EXTENSION=y` - MediaTek scheduler extensions
- `CONFIG_MTK_CMDQ=y` - Command queue module
- `CONFIG_BUILD_ARM64_DT_OVERLAY=y` - Device tree overlay support

### Debugging Configs
- `CONFIG_DEBUG_INFO=y` - Include dwarf debug info (slow build!)
- `CONFIG_FRAME_POINTER=y` - Frame pointers for stack traces
- `CONFIG_KALLSYMS=y` - Kernel symbol information
- `CONFIG_PRINTK_TIME=y` - Add timestamps to kernel messages

## Troubleshooting

###  Missing Header Files
If you see errors like `fatal error: 'mach/xxx.h' file not found`:
- These are device-specific headers not in the open-source tree
- Either disable the modules (CONFIG_XXX=n) or obtain from Xiaomi/vendor

### Scheduler Compilation Errors  
If you see `CONFIG_SCHED_ENERGY_AWARE` or `perf_order_domains` errors:
- Disable: `CONFIG_SCHED_ENERGY_AWARE=n`
- Disable: `CONFIG_ENERGY_MODEL=n`

### Build fails looking for vendor headers
If building with GPU, IOMMU, sound drivers:
- These require vendor-supplied headers not in the open kernel tree
- Consider building with `CONFIG_MODULES=n` and disabling non-critical subsystems

## Performance Notes
- Build time: 15-20 minutes on modern CPU with j4 jobs
- Build size: ~2-3GB for out directory
- Kernel size: ~10-15MB compressed, ~40+ MB uncompressed

## Additional Resources
- Linux Kernel Build: https://www.kernel.org/doc/html/latest/kbuild/
- Android Boot Image: https://source.android.com/docs/core/architecture/bootloader
- MediaTek Kernel: https://github.com/MediaTek-Labs/linux-kernel
