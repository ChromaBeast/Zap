"""Build Zap for macOS using the encrypted login Keychain compatibility path."""
import argparse
from collections import deque
from pathlib import Path
import subprocess
from macos_keychain_compat import apply
import macos_zap_crypto


def run(command):
    process = subprocess.Popen(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    recent = deque(maxlen=60)
    for line in process.stdout:
        recent.append(line.rstrip())
        if 'error:' in line.lower() or 'BUILD SUCCEEDED' in line or 'Built ' in line:
            print(line.rstrip(), flush=True)
    if process.wait():
        print('\n'.join(recent), flush=True)
        raise SystemExit(process.returncode)


def build(package_cache, defines, debug=False, arch=None):
    configuration = 'Debug' if debug else 'Release'
    cache = Path(package_cache).expanduser().resolve()
    crypto = macos_zap_crypto.build_universal()
    print(f'Configuring macOS {configuration.lower()}...', flush=True)
    run(['flutter', 'build', 'macos', '--config-only', '--debug' if debug else '--release', '--no-pub', *defines])
    options = ['-workspace', 'macos/Runner.xcworkspace', '-scheme', 'Runner',
               '-configuration', configuration, '-clonedSourcePackagesDirPath', str(cache)]
    print('Resolving the pinned Swift packages...', flush=True)
    run(['xcodebuild', '-resolvePackageDependencies', *options, '-quiet'])
    apply(cache / 'checkouts')
    print('Building with macOS login-Keychain compatibility...', flush=True)
    # Release builds are universal; --arch builds one slice (for CI checks
    # that do not ship). The zap_crypto dylib stays universal either way.
    arch_settings = [f'ARCHS={arch}', 'ONLY_ACTIVE_ARCH=YES'] if arch else []
    run(['xcodebuild', 'build', *options, '-derivedDataPath', 'build/macos',
         '-disableAutomaticPackageResolution', '-skipPackageUpdates',
         'ZAP_KEYCHAIN_BACKEND=login', *arch_settings, '-quiet'])
    binary = Path(f'build/macos/Build/Products/{configuration}/Zap.app/Contents/MacOS/Zap').resolve()
    # Incremental Flutter builds can replace App.framework after Xcode decides
    # the outer bundle's CodeSign step is up to date. Refresh only the app seal
    # (also covering the embedded zap_crypto dylib);
    # deep verification still rejects a damaged nested framework.
    app = binary.parents[2]
    if crypto:
        macos_zap_crypto.embed(app, crypto)
    run(['/usr/bin/codesign', '--force', '--sign', '-',
         '--preserve-metadata=entitlements', str(app)])
    run(['/usr/bin/codesign', '--verify', '--deep', '--strict', str(app)])
    run([str(binary), '--zap-self-check'])
    print('Native app build, file entitlement and Keychain self-check passed.', flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--debug', action='store_true', help='Build an attachable Mac debug app')
    parser.add_argument('--package-cache', default='~/Library/Caches/Zap/macos-packages')
    parser.add_argument('--arch', choices=['arm64', 'x86_64'],
                        help='Build only this architecture instead of a universal app')
    args, defines = parser.parse_known_args()
    if any(not value.startswith('--dart-define=') for value in defines):
        parser.error('Additional arguments must be --dart-define=NAME=value')
    build(args.package_cache, defines, debug=args.debug, arch=args.arch)
