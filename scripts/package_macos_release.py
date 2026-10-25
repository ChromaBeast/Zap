"""Package Zap.app as a DMG for users and a ZIP for verified updates."""
import argparse
from pathlib import Path
import plistlib
import subprocess
import tempfile


def run(*args):
    subprocess.run(list(map(str, args)), check=True)


def package(app, output, identity='-', notary_profile=None, universal=True):
    app = Path(app).resolve()
    output = Path(output).resolve()
    if app.name != 'Zap.app' or not app.is_dir():
        raise ValueError('Expected the built Zap.app bundle')
    info = plistlib.loads((app / 'Contents/Info.plist').read_bytes())
    if info.get('CFBundleIdentifier') != 'com.sheersh.zap':
        raise ValueError('Unexpected app bundle identifier')
    binary = app / 'Contents/MacOS' / info['CFBundleExecutable']
    if universal:
        binaries = [binary]
        for framework in (app / 'Contents/Frameworks').rglob('*.framework'):
            # Standard macOS framework symlinks resolve to its versioned binary.
            framework_binary = framework / framework.stem
            if framework_binary.is_file():
                binaries.append(framework_binary)
        for executable in binaries:
            architectures = subprocess.check_output(
                ['/usr/bin/lipo', '-archs', str(executable)], text=True)
            if not {'arm64', 'x86_64'}.issubset(architectures.split()):
                raise ValueError(f'Public universal releases require Apple Silicon and Intel: {executable}')
    output.mkdir(parents=True, exist_ok=True)
    archive = output / 'Zap-macos-universal.zip'
    dmg = output / 'Zap-macos-universal.dmg'
    if identity != '-':
        run('/usr/bin/codesign', '--force', '--deep', '--options', 'runtime',
            '--preserve-metadata=entitlements', '--timestamp', '--sign', identity, app)
    run('/usr/bin/codesign', '--verify', '--deep', '--strict', app)
    # Compiling/opening a window does not prove Firebase can persist credentials.
    # Refuse a distributable package when this app's secure Keychain is broken.
    run(binary, '--zap-self-check')

    def zip_app():
        archive.unlink(missing_ok=True)
        run('/usr/bin/ditto', '-c', '-k', '--sequesterRsrc', '--keepParent', app, archive)

    zip_app()
    if notary_profile:
        if identity == '-':
            raise ValueError('Notarization requires Developer ID signing')
        run('xcrun', 'notarytool', 'submit', archive, '--keychain-profile',
            notary_profile, '--wait')
        run('xcrun', 'stapler', 'staple', app)
        zip_app()
    with tempfile.TemporaryDirectory(prefix='zap-dmg-') as temporary:
        staging = Path(temporary) / 'Zap'
        staging.mkdir()
        run('/usr/bin/ditto', app, staging / 'Zap.app')
        (staging / 'Applications').symlink_to('/Applications')
        (staging / 'Install Zap.txt').write_text(
            '=== How to Install and Run Zap on macOS ===\n\n'
            '1. DRAG Zap.app into the Applications shortcut.\n'
            '   IMPORTANT: Do not run Zap directly from this disk image, or macOS\n'
            '   will ask for your password on every single launch.\n\n'
            '2. FIRST LAUNCH (Gatekeeper Approval):\n'
            '   If macOS warns that Zap cannot be opened because it is from an\n'
            '   unidentified developer:\n'
            '   - Right-click Zap.app in Applications -> select Open -> click Open.\n'
            '   - Or open System Settings > Privacy & Security and click "Open Anyway".\n\n'
            '3. KEYCHAIN ACCESS (Session Storage):\n'
            '   When macOS asks for your password to store login session credentials:\n'
            '   - Enter your Mac account password and click "ALWAYS ALLOW" (NOT just "Allow").\n'
            '   - Clicking "Always Allow" authorizes Zap permanently so you are\n'
            '     never prompted again on subsequent launches.\n', encoding='utf-8')
        dmg.unlink(missing_ok=True)
        run('/usr/bin/hdiutil', 'create', '-volname', 'Zap', '-srcfolder', staging,
            '-format', 'UDZO', '-ov', dmg)
    if notary_profile:
        run('xcrun', 'notarytool', 'submit', dmg, '--keychain-profile', notary_profile, '--wait')
        run('xcrun', 'stapler', 'staple', dmg)
    print(f'DMG: {dmg}')
    print(f'Update archive: {archive}')
    return dmg, archive


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--app', default='build/macos/Build/Products/Release/Zap.app')
    parser.add_argument('--output', default='artifacts')
    parser.add_argument('--signing-identity', default='-')
    parser.add_argument('--notary-profile')
    args = parser.parse_args()
    package(args.app, args.output, args.signing_identity, args.notary_profile)
