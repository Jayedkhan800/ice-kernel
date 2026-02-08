#!/bin/bash
# Build script for Xiaomi Redmi A1 kernel (MediaTek ARM64)

set -e

KERNEL_DIR=$(pwd)
OUT_DIR="${KERNEL_DIR}/out"
export ARCH=arm64
export CROSS_COMPILE=aarch64-linux-gnu-
export LLVM=1
export LLVM_IAS=1

# Use system Clang tools instead of prebuilts
export CC=clang
export LD=ld.lld
export AR=llvm-ar
export NM=llvm-nm
export OBJCOPY=llvm-objcopy
export OBJDUMP=llvm-objdump
export READELF=llvm-readelf
export OBJSIZE=llvm-size
export STRIP=llvm-strip

# Create output directory
mkdir -p "${OUT_DIR}"

echo "==================================="
echo "Building Xiaomi Redmi A1 Kernel"
echo "==================================="
echo "Architecture: ARM64"
echo "Compiler: LLVM/Clang"
echo "Output Directory: ${OUT_DIR}"
echo ""

# Load the MediaTek ARM64 default configuration
echo "Loading MediaTek ARM64 configuration..."
make -C "${KERNEL_DIR}" O="${OUT_DIR}" ARCH=${ARCH} CROSS_COMPILE=${CROSS_COMPILE} \
    LLVM=1 LLVM_IAS=1 mediatek_debug_defconfig 2>&1 | head -30

# Disable features with missing device-specific headers
echo "Disabling features with missing device-specific configurations..."
cat >> "${OUT_DIR}/.config" << 'EOF'
# Disable GPU drivers that are not in source tree
CONFIG_MTK_GPU_SUPPORT=n
# CONFIG_DRM is not set
# CONFIG_GPU_TRACEPOINTS is not set

# Disable unified power (requires device-specific headers) 
# CONFIG_MTK_POWERHAL is not set
# CONFIG_UPOWER is not set
EOF

# Validate configuration
echo "Validating configuration..."
make -C "${KERNEL_DIR}" O="${OUT_DIR}" ARCH=${ARCH} CROSS_COMPILE=${CROSS_COMPILE} \
    LLVM=1 LLVM_IAS=1 oldconfig < /dev/null 2>&1 | tail -20

# Build the kernel
echo ""
echo "Starting kernel build (this may take 10-30 minutes)..."
make -C "${KERNEL_DIR}" O="${OUT_DIR}" ARCH=${ARCH} CROSS_COMPILE=${CROSS_COMPILE} \
    -j$(nproc) 2>&1 | tee build.log

# Check if build was successful
if [ -f "${OUT_DIR}/arch/arm64/boot/Image" ]; then
    echo ""
    echo "==================================="
    echo "Build completed successfully!"
    echo "==================================="
    echo "Kernel Image: ${OUT_DIR}/arch/arm64/boot/Image"
    ls -lh "${OUT_DIR}/arch/arm64/boot/Image"
    
    # List other output files
    if [ -f "${OUT_DIR}/arch/arm64/boot/Image.gz" ]; then
        echo "Compressed Kernel: ${OUT_DIR}/arch/arm64/boot/Image.gz"
        ls -lh "${OUT_DIR}/arch/arm64/boot/Image.gz"
    fi
    
    if [ -d "${OUT_DIR}/arch/arm64/boot/dts" ]; then
        echo "Device Tree Binaries found in: ${OUT_DIR}/arch/arm64/boot/dts"
    fi
else
    echo ""
    echo "=== Build failed! ==="
    echo "Check build.log for details"
    exit 1
fi
