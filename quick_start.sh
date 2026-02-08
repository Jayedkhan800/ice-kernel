#!/bin/bash
# Quick Start Guide for Xiaomi Redmi A1 Kernel Build & Boot Image

set -e

echo "========================================="
echo "Xiaomi Redmi A1 - Kernel Build Quick Start"
echo "========================================="
echo ""

# Check prerequisites
echo "✓ Checking prerequisites..."
if ! command -v aarch64-linux-gnu-gcc &> /dev/null; then
    echo "✗ Cross-compiler not found. Install with:"
    echo "  sudo apt-get install gcc-aarch64-linux-gnu g++-aarch64-linux-gnu"
    exit 1
fi

if ! command -v clang &> /dev/null; then
    echo "✗ LLVM/Clang not found. Install with:"
    echo "  sudo apt-get install clang llvm"
    exit 1
fi

echo "✓ Prerequisites OK"
echo ""

# Menu
echo "Select action:"
echo "  1) Build Kernel (full - may take 20-30 minutes)"
echo "  2) Create Boot Image (requires compiled kernel)"
echo "  3) Flash Boot Image to Device (requires fastboot mode)"
echo "  4) View Build Status"
echo "  5) View Documentation"
echo "  6) Exit"
echo ""
read -p "Enter choice [1-6]: " choice

case $choice in
    1)
        echo ""
        echo "Starting kernel build..."
        echo "This will take 15-30 minutes depending on your system"
        echo ""
        cd /home/ja/dtgen
        export ARCH=arm64
        export CROSS_COMPILE=aarch64-linux-gnu-
        export LLVM=1
        export LLVM_IAS=1
        
        # Load config if exists, otherwise create
        if [ ! -f out/.config ]; then
            echo "Creating default configuration..."
            make O=out mediatek_debug_defconfig
        fi
        
        echo "Building kernel..."
        make O=out -j$(nproc)
        
        if [ -f out/arch/arm64/boot/Image ]; then
            echo ""
            echo "✓ Kernel build successful!"
            echo "  Kernel: out/arch/arm64/boot/Image"
            echo ""
            read -p "Create boot image now? (y/n): " reply
            if [[ $reply =~ ^[Yy]$ ]]; then
                python3 mkbootimg.py out/arch/arm64/boot/Image ramdisk.cpio.gz boot.img
                echo "✓ Boot image created: boot.img"
                ls -lh boot.img
            fi
        else
            echo "✗ Kernel build failed. Check errors above."
            exit 1
        fi
        ;;
    2)
        echo ""
        if [ ! -f out/arch/arm64/boot/Image ]; then
            echo "✗ Kernel not found at out/arch/arm64/boot/Image"
            echo "Please build kernel first (option 1)"
            exit 1
        fi
        
        echo "Creating boot image..."
        python3 mkbootimg.py out/arch/arm64/boot/Image ramdisk.cpio.gz boot.img
        echo "✓ Boot image created: boot.img"
        ls -lh boot.img
        echo ""
        read -p "Ready to flash? Put device in fastboot mode and press Enter..."
        bash flash_boot.sh boot.img
        ;;
    3)
        echo ""
        if [ ! -f boot.img ]; then
            echo "✗ boot.img not found"
            echo "Please create boot image first (option 2)"
            exit 1
        fi
        
        echo "Preparing to flash boot image..."
        echo "Device must be in fastboot mode:"
        echo "  1. Power off device"
        echo "  2. Hold Volume Down + Power"
        echo "  3. Wait for 'FASTBOOT' text"
        echo ""
        read -p "Is device in fastboot mode? (y/n): " reply
        if [[ $reply =~ ^[Yy]$ ]]; then
            bash flash_boot.sh boot.img
        fi
        ;;
    4)
        echo ""
        echo "Checking build status..."
        if [ -f out/.config ]; then
            echo "✓ Kernel configuration exists"
            echo "  File: out/.config"
        else
            echo "✗ No kernel configuration"
        fi
        
        if [ -f out/arch/arm64/boot/Image ]; then
            echo "✓ Kernel binary exists"
            ls -lh out/arch/arm64/boot/Image
        else
            echo "✗ Kernel not yet built"
        fi
        
        if [ -f ramdisk.cpio.gz ]; then
            echo "✓ Ramdisk exists"
            ls -lh ramdisk.cpio.gz
        else
            echo "✗ No ramdisk"
        fi
        
        if [ -f boot.img ]; then
            echo "✓ Boot image exists"
            ls -lh boot.img
        else
            echo "✗ No boot image"
        fi
        echo ""
        ;;
    5)
        echo ""
        echo "Available Documentation:"
        echo "  1) BOOT_IMAGE.md     - Boot image creation & flashing guide"
        echo "  2) BUILD_GUIDE.md    - Full kernel compilation guide"
        echo "  3) README            - Project overview"
        echo ""
        read -p "View which file? [1-3]: " doc_choice
        case $doc_choice in
            1) less BOOT_IMAGE.md ;;
            2) less BUILD_GUIDE.md ;;
            3) less README ;;
            *) echo "Invalid choice" ;;
        esac
        ;;
    6)
        echo "Exiting..."
        exit 0
        ;;
    *)
        echo "Invalid choice"
        exit 1
        ;;
esac

echo ""
echo "========================================="
echo "Done!"
echo "========================================="
