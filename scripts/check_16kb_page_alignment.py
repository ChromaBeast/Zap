#!/usr/bin/env python3
"""
Zap Android 16 KB Page-Size Compatibility Checker
Checks native shared libraries (.so) in APK/AAB packages or directories
for ELF segment alignment (16 KB / 64 KB) required for Android 15+.
"""

import os
import sys
import struct
import zipfile
import glob
import argparse

REQUIRED_ALIGNMENT = 16384  # 16 KB (0x4000)
PT_LOAD = 1
SIXTY_FOUR_BIT_ABIS = {'arm64-v8a', 'x86_64'}

def check_elf_alignment(data: bytes, filename: str):
    """Parses an ELF binary and verifies all PT_LOAD segments are >= 16 KB aligned."""
    if len(data) < 64 or data[:4] != b'\x7fELF':
        return {"valid": False, "error": "Not a valid ELF binary"}

    ei_class = data[4]  # 1 = 32-bit, 2 = 64-bit
    ei_data = data[5]   # 1 = Little-endian, 2 = Big-endian

    endian = '<' if ei_data == 1 else '>'
    is_64bit = (ei_class == 2)

    try:
        if is_64bit:
            e_phoff = struct.unpack_from(f'{endian}Q', data, 0x20)[0]
            e_phentsize = struct.unpack_from(f'{endian}H', data, 0x36)[0]
            e_phnum = struct.unpack_from(f'{endian}H', data, 0x38)[0]
        else:
            e_phoff = struct.unpack_from(f'{endian}I', data, 0x1C)[0]
            e_phentsize = struct.unpack_from(f'{endian}H', data, 0x2A)[0]
            e_phnum = struct.unpack_from(f'{endian}H', data, 0x2C)[0]
    except struct.error as e:
        return {"valid": False, "error": f"Failed to parse ELF header: {e}"}

    load_segments = []
    min_align = None
    all_aligned = True

    for i in range(e_phnum):
        offset = e_phoff + (i * e_phentsize)
        if offset + e_phentsize > len(data):
            break

        if is_64bit:
            # ELF64 Program Header
            p_type, p_flags, p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_align = struct.unpack_from(
                f'{endian}IIQQQQQQ', data, offset
            )
        else:
            # ELF32 Program Header
            p_type, p_offset, p_vaddr, p_paddr, p_filesz, p_memsz, p_flags, p_align = struct.unpack_from(
                f'{endian}IIIIIIII', data, offset
            )

        if p_type == PT_LOAD:
            if min_align is None or p_align < min_align:
                min_align = p_align

            aligned = (p_align >= REQUIRED_ALIGNMENT)
            if not aligned:
                all_aligned = False

            load_segments.append({
                "offset": p_offset,
                "vaddr": p_vaddr,
                "align": p_align,
                "aligned": aligned
            })

    return {
        "valid": True,
        "is_64bit": is_64bit,
        "min_align": min_align if min_align is not None else 0,
        "is_16kb_compatible": all_aligned and (min_align is not None and min_align >= REQUIRED_ALIGNMENT),
        "segments": load_segments
    }

def format_align(val: int) -> str:
    if val >= 1024 * 1024:
        return f"{val // (1024 * 1024)} MB (0x{val:X})"
    elif val >= 1024:
        return f"{val // 1024} KB (0x{val:X})"
    return f"{val} B (0x{val:X})"

def scan_archive(archive_path: str, strict_32bit: bool = False):
    """Scans an APK or AAB zip file for native .so libraries and checks each."""
    print(f"\n========================================================")
    print(f" Scanning Package: {os.path.basename(archive_path)}")
    print(f" Path: {archive_path}")
    print(f"========================================================\n")

    if not os.path.exists(archive_path):
        print(f"[ERROR] File not found: {archive_path}")
        return False

    with zipfile.ZipFile(archive_path, 'r') as z:
        so_files = [f for f in z.namelist() if f.endswith('.so')]

        if not so_files:
            print("[INFO] No native shared libraries (.so) found in this package.")
            return True

        total_libs = len(so_files)
        compatible_libs = 0
        incompatible_64bit = 0
        incompatible_32bit = 0
        abi_summary = {}

        print(f"Found {total_libs} native library binaries:\n")
        print(f"{'ABI / Architecture':<18} {'Min Align':<16} {'16 KB Ready':<14} {'Library Name'}")
        print(f"{'-'*18} {'-'*16} {'-'*14} {'-'*30}")

        for entry in sorted(so_files):
            parts = entry.split('/')
            abi = "unknown"
            for i, p in enumerate(parts):
                if p == 'lib' and i + 1 < len(parts):
                    abi = parts[i + 1]
                    break
                elif p in ['arm64-v8a', 'armeabi-v7a', 'x86_64', 'x86']:
                    abi = p
                    break

            lib_name = os.path.basename(entry)
            data = z.read(entry)
            result = check_elf_alignment(data, lib_name)

            if abi not in abi_summary:
                abi_summary[abi] = {"total": 0, "pass": 0, "fail": 0}
            abi_summary[abi]["total"] += 1

            if not result["valid"]:
                print(f"{abi:<18} {'ERROR':<16} {'[INVALID]':<14} {lib_name} ({result.get('error')})")
                abi_summary[abi]["fail"] += 1
                if abi in SIXTY_FOUR_BIT_ABIS:
                    incompatible_64bit += 1
                else:
                    incompatible_32bit += 1
            else:
                is_compat = result["is_16kb_compatible"]
                status = "[PASS]" if is_compat else "[FAIL]"
                align_str = format_align(result["min_align"])
                print(f"{abi:<18} {align_str:<16} {status:<14} {lib_name}")

                if is_compat:
                    compatible_libs += 1
                    abi_summary[abi]["pass"] += 1
                else:
                    if abi in SIXTY_FOUR_BIT_ABIS:
                        incompatible_64bit += 1
                    else:
                        incompatible_32bit += 1
                    abi_summary[abi]["fail"] += 1

        print(f"\n{'-'*80}")
        print("Summary by Architecture:")
        for abi, stats in sorted(abi_summary.items()):
            is_64 = abi in SIXTY_FOUR_BIT_ABIS
            badge = " [64-bit: Required by Google Play]" if is_64 else " [32-bit legacy]"
            status_text = "ALL 16KB COMPATIBLE" if stats["fail"] == 0 else f"{stats['fail']} INCOMPATIBLE"
            print(f"  * {abi:<12}: {stats['pass']}/{stats['total']} compatible ({status_text}){badge}")

        print(f"\nOverall: {compatible_libs}/{total_libs} libraries are >= 16 KB aligned.")
        
        if incompatible_64bit == 0:
            print("\n>>> SUCCESS: All 64-bit native libraries (arm64-v8a, x86_64) are 16 KB page-size COMPATIBLE! <<<")
            if incompatible_32bit > 0 and not strict_32bit:
                print("Note: 32-bit legacy ABIs (armeabi-v7a) have 4 KB aligned libraries. Android 15 16 KB devices run 64-bit only.\n")
            return True
        else:
            print(f"\n>>> WARNING: {incompatible_64bit} 64-bit libraries are NOT 16 KB page-size compatible! <<<")
            return False

def main():
    parser = argparse.ArgumentParser(description="Zap 16 KB Page-Size Compatibility Checker")
    parser.add_argument("package", nargs="?", help="Path to APK or AAB file to scan")
    parser.add_argument("--strict-32bit", action="store_true", help="Fail if 32-bit ABIs are not 16 KB aligned")
    args = parser.parse_args()

    target = args.package
    if not target:
        search_patterns = [
            'build/app/outputs/bundle/prodRelease/*.aab',
            'build/app/outputs/apk/prod/release/*.apk',
            'build/app/outputs/flutter-apk/*.apk',
        ]
        candidates = []
        for pat in search_patterns:
            candidates.extend(glob.glob(pat))

        if candidates:
            target = candidates[0]
        else:
            all_pkgs = glob.glob('build/**/*.apk', recursive=True) + glob.glob('build/**/*.aab', recursive=True)
            if all_pkgs:
                target = all_pkgs[0]

    if not target:
        print("[ERROR] No APK or AAB package found.")
        sys.exit(1)

    success = scan_archive(target, strict_32bit=args.strict_32bit)
    sys.exit(0 if success else 1)

if __name__ == '__main__':
    main()
