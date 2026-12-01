"""Build and embed the universal Rust crypto library (native/zap_crypto) on macOS.

Mirrors windows/zap_crypto.cmake: without cargo the app still builds and
transfers fall back to the Dart cipher with a warning. With
ZAP_REQUIRE_NATIVE_CRYPTO=1 (release CI) a missing toolchain fails the build.
"""
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
CRATE = ROOT / 'native' / 'zap_crypto'
TARGET_DIR = ROOT / 'build' / 'zap_crypto'
TRIPLES = ('aarch64-apple-darwin', 'x86_64-apple-darwin')
LIB_NAME = 'libzap_crypto.dylib'
MIN_MACOS = '12.0'
# Symbols the Dart bindings (lib/shared/native/zap_crypto_library.dart) look up.
REQUIRED_SYMBOLS = ('_zap_aesgcm_new', '_zap_aesgcm_seal_frame',
                    '_zap_aesgcm_open_detached', '_zap_sha256_new',
                    '_zap_sha256_finish', '_zap_buffer_alloc')


def required():
    return os.environ.get('ZAP_REQUIRE_NATIVE_CRYPTO') == '1'


def find_cargo():
    home = os.environ.get('CARGO_HOME') or str(Path.home() / '.cargo')
    return shutil.which('cargo') or shutil.which('cargo', path=f'{home}/bin')


def run(*args, env=None):
    subprocess.run(list(map(str, args)), check=True, env=env)


def verify(dylib):
    """Fails unless [dylib] is universal and exports the zap_* symbols."""
    archs = subprocess.check_output(['/usr/bin/lipo', '-archs', str(dylib)], text=True).split()
    if not {'arm64', 'x86_64'}.issubset(archs):
        raise SystemExit(f'{dylib} is not universal (found: {archs})')
    for arch in ('arm64', 'x86_64'):
        symbols = subprocess.check_output(
            ['/usr/bin/nm', '-arch', arch, '-gU', str(dylib)], text=True)
        missing = [name for name in REQUIRED_SYMBOLS if f' T {name}' not in symbols]
        if missing:
            raise SystemExit(f'{dylib} ({arch}) lacks symbols: {missing}')


def build_universal():
    """Returns the universal dylib, or None (with a warning) when cargo is absent."""
    cargo = find_cargo()
    if cargo is None:
        if required():
            raise SystemExit('ZAP_REQUIRE_NATIVE_CRYPTO=1 but cargo was not found; install Rust.')
        print('warning: cargo not found: building without zap_crypto; transfers will '
              'use the slower Dart AES-GCM pool.', file=sys.stderr, flush=True)
        return None
    print('Building zap_crypto (Rust, universal)...', flush=True)
    env = {**os.environ, 'MACOSX_DEPLOYMENT_TARGET': MIN_MACOS}
    slices = []
    for triple in TRIPLES:
        run(cargo, 'build', '--release', '--locked', '--target', triple,
            '--manifest-path', CRATE / 'Cargo.toml', '--target-dir', TARGET_DIR, env=env)
        slices.append(TARGET_DIR / triple / 'release' / LIB_NAME)
    output = TARGET_DIR / 'universal' / LIB_NAME
    output.parent.mkdir(parents=True, exist_ok=True)
    output.unlink(missing_ok=True)
    run('/usr/bin/lipo', '-create', *slices, '-output', output)
    # A relative id lets the app (and the updater's staged copy) move freely.
    run('/usr/bin/install_name_tool', '-id', f'@rpath/{LIB_NAME}', output)
    run('/usr/bin/codesign', '--force', '--sign', '-', output)
    verify(output)
    return output


def embed(app, dylib):
    """Copies [dylib] into Zap.app/Contents/Frameworks and ad-hoc signs it.

    The caller re-seals the app afterwards so the bundle signature covers it.
    """
    frameworks = Path(app) / 'Contents' / 'Frameworks'
    frameworks.mkdir(parents=True, exist_ok=True)
    target = frameworks / LIB_NAME
    shutil.copy2(dylib, target)
    run('/usr/bin/codesign', '--force', '--sign', '-', target)
    verify(target)
    print(f'Embedded {LIB_NAME} (universal) in {frameworks}', flush=True)


if __name__ == '__main__':
    # `python3 scripts/macos_zap_crypto.py [app]`: build, verify, optionally embed.
    built = build_universal()
    if built and len(sys.argv) > 1:
        embed(sys.argv[1], built)
