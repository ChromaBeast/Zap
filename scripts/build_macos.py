"""Build a free macOS release using the encrypted login Keychain compatibility path."""
import argparse
from collections import deque
from pathlib import Path
import subprocess
from macos_keychain_compat import apply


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


def build(package_cache, defines):
    cache = Path(package_cache).expanduser().resolve()
    print('Configuring macOS release...', flush=True)
    run(['flutter', 'build', 'macos', '--config-only', '--release', '--no-pub', *defines])
    options = ['-workspace', 'macos/Runner.xcworkspace', '-scheme', 'Runner',
               '-configuration', 'Release', '-clonedSourcePackagesDirPath', str(cache)]
    print('Resolving the pinned Swift packages...', flush=True)
    run(['xcodebuild', '-resolvePackageDependencies', *options, '-quiet'])
    apply(cache / 'checkouts')
    print('Building with macOS login-Keychain compatibility...', flush=True)
    run(['xcodebuild', 'build', *options, '-derivedDataPath', 'build/macos',
         '-disableAutomaticPackageResolution', '-skipPackageUpdates',
         'ZAP_KEYCHAIN_BACKEND=login', '-quiet'])
    binary = Path('build/macos/Build/Products/Release/Zap.app/Contents/MacOS/Zap').resolve()
    run([str(binary), '--zap-check-keychain'])
    print('Native app build and Keychain self-check passed.', flush=True)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--package-cache', default='~/Library/Caches/Zap/macos-packages')
    args, defines = parser.parse_known_args()
    if any(not value.startswith('--dart-define=') for value in defines):
        parser.error('Additional arguments must be --dart-define=NAME=value')
    build(args.package_cache, defines)
