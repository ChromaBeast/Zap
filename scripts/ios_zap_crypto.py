"""Build the Rust crypto library (native/zap_crypto) as a static library for iOS.

Run by the Runner target's "Build zap_crypto" phase, before Sources, so the
linker can `-force_load` it into the app binary. Dart then finds the zap_*
symbols with `DynamicLibrary.process()` (lib/shared/native/zap_crypto_library.dart).

Mirrors scripts/macos_zap_crypto.py: without cargo or a rustup target the app
still builds, with an empty placeholder archive, and transfers fall back to
the Dart cipher pool. With ZAP_REQUIRE_NATIVE_CRYPTO=1 that fails the build.
"""
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile

ROOT = Path(__file__).resolve().parents[1]
CRATE = ROOT / 'native' / 'zap_crypto'
LIB_NAME = 'libzap_crypto.a'
# (Xcode PLATFORM_NAME, Xcode arch) -> Rust target triple.
TRIPLES = {
    ('iphoneos', 'arm64'): 'aarch64-apple-ios',
    ('iphonesimulator', 'arm64'): 'aarch64-apple-ios-sim',
    ('iphonesimulator', 'x86_64'): 'x86_64-apple-ios',
}
# Xcode exports these for the iOS SDK; cargo build scripts compile for the
# macOS host and fail to link if they inherit them.
XCODE_ENV_TO_DROP = ('SDKROOT', 'LIBRARY_PATH', 'CPATH', 'LD', 'CC', 'CXX',
                     'CFLAGS', 'LDFLAGS', 'MACOSX_DEPLOYMENT_TARGET')


def required():
    return os.environ.get('ZAP_REQUIRE_NATIVE_CRYPTO') == '1'


def warn_or_fail(reason):
    if required():
        raise SystemExit(f'error: zap_crypto: {reason} (ZAP_REQUIRE_NATIVE_CRYPTO=1)')
    print(f'warning: zap_crypto: {reason}; transfers will use the slower Dart '
          'AES-GCM pool.', file=sys.stderr, flush=True)


def find_tool(name):
    home = os.environ.get('CARGO_HOME') or str(Path.home() / '.cargo')
    return shutil.which(name) or shutil.which(name, path=f'{home}/bin')


def write_placeholder(out):
    """An archive with one empty object per arch, so `-force_load` still links."""
    with tempfile.TemporaryDirectory() as tmp:
        src = Path(tmp) / 'zap_crypto_placeholder.c'
        obj = Path(tmp) / 'zap_crypto_placeholder.o'
        src.write_text('static int zap_crypto_placeholder __attribute__((unused));\n')
        cmd = ['xcrun', 'clang', '-c', str(src), '-o', str(obj)]
        for arch in os.environ.get('ARCHS', 'arm64').split():
            cmd += ['-arch', arch]
        if os.environ.get('SDKROOT'):
            cmd += ['-isysroot', os.environ['SDKROOT']]
        subprocess.run(cmd, check=True)
        out.unlink(missing_ok=True)
        subprocess.run(['xcrun', 'libtool', '-static', '-o', str(out), str(obj)], check=True)


def main():
    platform = os.environ.get('PLATFORM_NAME', 'iphoneos')
    archs = os.environ.get('ARCHS', 'arm64').split()
    out_dir = Path(os.environ.get('BUILT_PRODUCTS_DIR', ROOT / 'build' / 'ios')) / 'zap_crypto'
    out_dir.mkdir(parents=True, exist_ok=True)
    out = out_dir / LIB_NAME

    cargo, rustup = find_tool('cargo'), find_tool('rustup')
    if cargo is None or rustup is None:
        warn_or_fail('cargo/rustup not found')
        return write_placeholder(out)
    installed = subprocess.run([rustup, 'target', 'list', '--installed'],
                               capture_output=True, text=True).stdout.split()

    env = {k: v for k, v in os.environ.items() if k not in XCODE_ENV_TO_DROP}
    env['PATH'] = f'{Path(cargo).parent}:{env.get("PATH", "")}'
    target_dir = Path(os.environ.get('ZAP_CRYPTO_TARGET_DIR', ROOT / 'build' / 'zap_crypto_ios'))
    built = []
    for arch in archs:
        triple = TRIPLES.get((platform, arch))
        if triple is None:
            warn_or_fail(f'no Rust target for {platform}/{arch}')
            return write_placeholder(out)
        if triple not in installed:
            warn_or_fail(f'rustup target {triple} is not installed '
                         f'(rustup target add {triple})')
            return write_placeholder(out)
        print(f'Building zap_crypto for {triple}...', flush=True)
        subprocess.run([cargo, 'build', '--release', '--locked', '--lib',
                        '--manifest-path', str(CRATE / 'Cargo.toml'),
                        '--target', triple, '--target-dir', str(target_dir)],
                       check=True, env=env)
        built.append(target_dir / triple / 'release' / LIB_NAME)

    if len(built) == 1:
        shutil.copyfile(built[0], out)
    else:
        subprocess.run(['xcrun', 'lipo', '-create', *map(str, built), '-output', str(out)],
                       check=True)
    print(f'zap_crypto: {out}', flush=True)


if __name__ == '__main__':
    main()
