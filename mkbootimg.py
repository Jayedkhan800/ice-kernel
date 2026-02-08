#!/usr/bin/env python3
"""
Android Boot Image Creator
Creates boot images for Android devices
"""

import struct
import sys
import os
from pathlib import Path

BOOT_MAGIC = b'ANDROID!'
BOOT_MAGIC_SIZE = 8
BOOT_NAME_SIZE = 16
BOOT_ARGS_SIZE = 512

class BootImage:
    def __init__(self, kernel, ramdisk, cmdline='', base=0x40078000, header_version=2):
        self.kernel = kernel
        self.ramdisk = ramdisk
        self.cmdline = cmdline
        self.base = base
        self.header_version = header_version
        self.kernel_offset = 0x00008000
        self.ramdisk_offset = 0x07c08000
        self.tags_offset = 0x07c00000
        self.page_size = 4096
        self.os_version = 12  # Android 12
        self.os_patch_level = 0  # Date: 2024-01
        
    def pad_to_page(self, data):
        """Pad data to page size"""
        page_size = self.page_size
        padding = (page_size - (len(data) % page_size)) % page_size
        return data + (b'\x00' * padding)
    
    def create(self, output_file):
        """Create boot image"""
        with open(self.kernel, 'rb') as f:
            kernel_data = f.read()
        with open(self.ramdisk, 'rb') as f:
            ramdisk_data = f.read()
        
        kernel_size = len(kernel_data)
        ramdisk_size = len(ramdisk_data)
        
        # Pad kernel and ramdisk
        kernel_padded = self.pad_to_page(kernel_data)
        ramdisk_padded = self.pad_to_page(ramdisk_data)
        
        # Create boot header
        header = struct.pack('<8s', BOOT_MAGIC)
        header += struct.pack('<I', kernel_size)
        header += struct.pack('<I', self.kernel_offset)
        header += struct.pack('<I', ramdisk_size)
        header += struct.pack('<I', self.ramdisk_offset)
        header += struct.pack('<I', 0)  # second_size
        header += struct.pack('<I', self.tags_offset)
        header += struct.pack('<I', self.page_size)
        header += struct.pack('<I', self.header_version)
        header += struct.pack('<I', self.os_version)
        header += struct.pack('<I', self.os_patch_level)
        header += BOOT_NAME_SIZE * b'\x00'  # boot_name (empty)
        
        # Pad boot header to page size
        header = self.pad_to_page(header)
        
        # Combine all parts
        boot_image = header + kernel_padded + ramdisk_padded
        
        with open(output_file, 'wb') as f:
            f.write(boot_image)
        
        return len(boot_image)

if __name__ == '__main__':
    if len(sys.argv) < 4:
        print(f"Usage: {sys.argv[0]} <kernel> <ramdisk> <output>")
        sys.exit(1)
    
    kernel_file = sys.argv[1]
    ramdisk_file = sys.argv[2]
    output_file = sys.argv[3]
    
    if not os.path.exists(kernel_file):
        print(f"Error: kernel file not found: {kernel_file}")
        sys.exit(1)
    
    if not os.path.exists(ramdisk_file):
        print(f"Error: ramdisk file not found: {ramdisk_file}")
        sys.exit(1)
    
    try:
        boot_img = BootImage(kernel_file, ramdisk_file)
        size = boot_img.create(output_file)
        print(f"✓ Boot image created: {output_file}")
        print(f"  Size: {size:,} bytes ({size/1024/1024:.1f} MB)")
    except Exception as e:
        print(f"Error: {e}")
        sys.exit(1)
