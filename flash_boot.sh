#!/bin/bash
# Flash boot image to Xiaomi Redmi A1
# Usage: ./flash_boot.sh [boot_image]

BOOT_IMAGE="${1:-./boot.img}"

if [ ! -f "$BOOT_IMAGE" ]; then
    echo "Error: Boot image not found: $BOOT_IMAGE"
    exit 1
fi

echo "Xiaomi Redmi A1 Boot Image Flasher"
echo "===================================="
echo ""
echo "Boot image: $BOOT_IMAGE"
SIZE=$(ls -lh "$BOOT_IMAGE" | awk '{print $5}')
echo "Size: $SIZE"
echo ""

# Check for adb/fastboot
if ! command -v fastboot &> /dev/null; then
    echo "Error: fastboot not found"
    echo "Install with: apt install android-tools-adb android-tools-fastboot"
    exit 1
fi

echo "Make sure your device is in fastboot mode:"  
echo "  1. Power off the device"
echo "  2. Hold Volume Down + Power"
echo "  3. Select 'Fastboot' mode"
echo ""
echo "Waiting for device..."

# Wait for device in fastboot
timeout=30
while [ $timeout -gt 0 ]; do
    if fastboot devices | grep -q .; then
        echo "✓ Device found in fastboot mode"
        break
    fi
    echo -n "."
    sleep 1
    ((timeout--))
done

if [ $timeout -eq 0 ]; then
    echo ""
    echo "Error: Device not found in fastboot mode"
    exit 1
fi

echo ""
echo "Device details:"
fastboot getvar all 2>&1 | grep -E "product|serial|bootloader"

echo ""
echo "Flashing boot image..."
fastboot flash boot "$BOOT_IMAGE"

if [ $? -eq 0 ]; then
    echo ""
    echo "✓ Boot image flashed successfully!"
    echo ""
    echo "Options:"
    echo "  a) Reboot device:     fastboot reboot"
    echo "  b) Boot without flash: fastboot boot $BOOT_IMAGE"
    echo "  c)  Keep in fastboot:  Press Ctrl+C"
else
    echo ""
    echo "✗ Flash failed"
    exit 1
fi
