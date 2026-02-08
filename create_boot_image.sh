#!/bin/bash
# Boot image creator for Xiaomi Redmi A1
# This script creates an Android boot image from kernel and ramdisk

set -e

KERNEL="${1:-./out/arch/arm64/boot/Image}"
RAMDISK="${2:-./ramdisk.cpio.gz}"
OUTPUT="${3:-./boot.img}"

# Boot image parameters for Redmi A1
BASE=0x40078000
KERNEL_OFFSET=0x00008000
RAMDISK_OFFSET=0x07c08000
TAGS_OFFSET=0x07c00000
PAGE_SIZE=4096
HEADER_VERSION=2
OS_VERSION=12
OS_PATCH_LEVEL=2024-01

# Check for mkbootimg
if ! command -v mkbootimg &> /dev/null; then
    echo "Error: mkbootimg not found. Install with:"
    echo "  apt install android-sdk-build-tools"
    exit 1
fi

# Validate inputs
if [ ! -f "$KERNEL" ]; then
    echo "Error: Kernel not found at $KERNEL"
    exit 1
fi

if [ ! -f "$RAMDISK" ]; then
    echo "Error: Ramdisk not found at $RAMDISK"
    exit 1
fi

echo "Creating boot image..."
echo "  Kernel: $KERNEL"
echo "  Ramdisk: $RAMDISK"
echo "  Output: $OUTPUT"
echo "  Base: 0x$(printf '%x' $BASE)"
echo "  Kernel Offset: 0x$(printf '%x' $KERNEL_OFFSET)"
echo "  Ramdisk Offset: 0x$(printf '%x' $RAMDISK_OFFSET)"

# Create boot image
mkbootimg \
    --kernel "$KERNEL" \
    --ramdisk "$RAMDISK" \
    --base $BASE \
    --kernel_offset $KERNEL_OFFSET \
    --ramdisk_offset $RAMDISK_OFFSET \
    --tags_offset $TAGS_OFFSET \
    --page_size $PAGE_SIZE \
    --header_version $HEADER_VERSION \
    --os_version $OS_VERSION \
    --os_patch_level $OS_PATCH_LEVEL \
    -o "$OUTPUT"

SIZE=$(ls -lh "$OUTPUT" | awk '{print $5}')
echo ""
echo "✓ Boot image created: $OUTPUT ($SIZE)"
echo ""
echo "To flash:"
echo "  fastboot flash boot $OUTPUT"
echo "  fastboot reboot"
