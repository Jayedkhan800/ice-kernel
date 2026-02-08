# Boot Image - Xiaomi Redmi A1

## Files Created

- **boot.img** - Android boot image (currently with stub kernel - **see notes below**)
- **ramdisk.cpio.gz** - Minimal ramdisk with init script
- **mkbootimg.py** - Boot image creator tool
- **create_boot_image.sh** - Automated boot image creator script
- **flash_boot.sh** - Device flashing script

## ⚠️ IMPORTANT: Stub Kernel Warning

The current `boot.img` contains a **stub/placeholder kernel**, not a real compiled kernel. This is because the full kernel build encountered missing vendor-specific headers.

### To Create a Valid Boot Image with Real Kernel:

1. **Compile the kernel successfully**:
   ```bash
   cd /home/ja/dtgen
   make ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- LLVM=1 LLVM_IAS=1 O=out -j4
   ```

2. **Once kernel is built at `out/arch/arm64/boot/Image`**, recreate the boot image:
   ```bash
   python3 mkbootimg.py out/arch/arm64/boot/Image ramdisk.cpio.gz boot.img
   ```

   Or use the script:
   ```bash
   ./create_boot_image.sh out/arch/arm64/boot/Image ramdisk.cpio.gz boot.img
   ```

## Boot Image Details

| Parameter | Value |
|-----------|-------|
| Base Address | 0x40078000 |
| Kernel Offset | 0x00008000 |
| Ramdisk Offset | 0x07c08000 |
| Tags Offset | 0x07c00000 |
| Page Size | 4096 |
| Header Version | 2 |
| OS Version | Android 12 |

## How to Flash

### Method 1: Using Flash Script (Recommended)
```bash
chmod +x flash_boot.sh
./flash_boot.sh boot.img
```

### Method 2: Manual fastboot

1. **Enter Fastboot Mode**:
   - Power off device
   - Hold: Volume Down + Power until you see "FASTBOOT" mode
   - Device should now be in fastboot mode

2. **Flash Boot Image**:
   ```bash
   fastboot flash boot boot.img
   fastboot reboot
   ```

3. **Test Boot (without flashing)**:
   ```bash
   fastboot boot boot.img
   ```

### Method 3: Using ADB (from Android system)
```bash
adb reboot bootloader
adb wait-for-device
fastboot flash boot boot.img
fastboot reboot
```

## Ramdisk Content

The minimal ramdisk includes:
- Basic directory structure (`/dev`, `/proc`, `/sys`, `/etc`, `/bin`, `/sbin`)
- Minimal `init` script that:
  - Mounts essential filesystems
  - Loads kernel modules
  - Drops to shell

## Customizing Boot Image

### Edit Ramdisk:
```bash
# Extract ramdisk
mkdir ramdisk_extracted
cd ramdisk_extracted
gunzip -c ../ramdisk.cpio.gz | cpio -i

# Make changes...

# Recreate ramdisk
find . | cpio -H newc -o | gzip > ../ramdisk.cpio.gz
```

### Rebuild Boot Image:
```bash
python3 mkbootimg.py out/arch/arm64/boot/Image ramdisk.cpio.gz boot.img
```

## Troubleshooting

### Device Not Found in Fastboot
- Ensure USB debugging is ON in developer options
- Try different USB port
- Install Android USB drivers (Windows): https://developer.android.com/studio/run/oem-usb

### Flash Failed
- Check device is in fastboot mode: `fastboot devices`
- Ensure boot image file exists: `ls -lh boot.img`
- Try: `fastboot erase boot && fastboot flash boot boot.img`

### Boot Loops
- Device will loop boot with stub kernel
- Press Volume Down to enter recovery
- Restore original boot image via recovery or ADB

## Building Proper Kernel

See [BUILD_GUIDE.md](BUILD_GUIDE.md) for complete kernel compilation instructions.

### Quick kernel build:
```bash
cd /home/ja/dtgen
export ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- LLVM=1 LLVM_IAS=1

# Configure
make O=out defconfig

# Build (this may take 15-30 minutes)
make O=out -j$(nproc)

# Extract kernel
ls -lh out/arch/arm64/boot/Image
```

## Device Specifications - Xiaomi Redmi A1

- **SoC**: MediaTek Helio G25 (MT6765)
-** Architecture**: ARM64 (Cortex-A53)
- **RAM**: 3GB/4GB LPDDR4X
- **Storage**: 32GB/64GB eMMC
- **Display**: 6.5" HD+ (720x1600) 
- **Battery**: 5000 mAh
- **Camera**: 13MP main, 5MP front
- **OS**: Android 11/12

## Files Structure

```
/home/ja/dtgen/
├── boot.img                    ← Android boot image
├── ramdisk.cpio.gz            ← Ramdisk image
├── ramdisk_tmp/               ← Ramdisk source
│   └── init                   ← Init script
├── mkbootimg.py               ← Boot image creator (Python)
├── create_boot_image.sh       ← Boot image creator (bash)
├── flash_boot.sh              ← Flash script
├── out/                       ← Kernel build output
│   └── arch/arm64/boot/Image  ← Compiled kernel (will be here)
└── BUILD_GUIDE.md             ← Full build instructions
```

## Additional Resources

- Android Boot Image Format: https://android.googlesource.com/platform/bootable/recovery
- Fastboot Protocol: https://android.googlesource.com/platform/system/core
- Kernel Build: https://www.kernel.org/doc/html/latest/kbuild/
- MediaTek Kernels: https://github.com/MediaTek-Labs

---

**Note**: This boot image contains a stub kernel for demonstration. Replace with a real compiled kernel following the instructions above for a fully functional boot image.
