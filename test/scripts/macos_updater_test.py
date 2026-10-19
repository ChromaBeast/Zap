"""Exercise real macOS bundle validation, replacement and rollback in a sandbox."""
from pathlib import Path
import plistlib
import subprocess
import sys
import tempfile
import unittest

ROOT = Path(__file__).parents[2]


@unittest.skipUnless(sys.platform == 'darwin', 'requires native macOS tools')
class MacUpdaterTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory(prefix='zap-helper-test-')
        self.addCleanup(self.temp.cleanup)
        self.root = Path(self.temp.name)
        self.target = self.root / 'Applications with spaces' / 'Zap.app'
        self.work = self.root / 'staging'
        self.staged = self.work / 'Zap.app'
        for app, version in [(self.target, '1.0.0'), (self.staged, '1.1.0')]:
            contents = app / 'Contents'
            (contents / 'MacOS').mkdir(parents=True)
            (contents / 'Info.plist').write_bytes(plistlib.dumps({
                'CFBundleIdentifier': 'com.sheersh.zap',
                'CFBundleExecutable': 'Zap', 'CFBundlePackageType': 'APPL',
                'CFBundleShortVersionString': version, 'CFBundleVersion': '2'}))
            source = self.root / 'main.c'
            source.write_text('int main(void) { return 0; }')
            subprocess.run(['clang', str(source), '-o', str(contents / 'MacOS/Zap')], check=True)
            subprocess.run(['codesign', '--force', '--sign', '-', str(app)],
                           check=True, capture_output=True)
        # Replace only launch for these test fixtures; production always uses /usr/bin/open.
        helper = (ROOT / 'macos/Runner/zap-macos-updater.sh').read_text()
        self.helper = self.root / 'helper.sh'
        self.launch = self.root / 'launch'
        self.launch.write_text('#!/bin/sh\nexit 0\n')
        self.launch.chmod(0o700)
        self.helper.write_text(helper.replace('/usr/bin/open', '"' + str(self.launch) + '"'))

    def run_helper(self):
        return subprocess.run(['/bin/sh', str(self.helper), str(self.staged),
                               str(self.target), '2147483647'], capture_output=True)

    def version(self):
        return plistlib.loads((self.target / 'Contents/Info.plist').read_bytes())['CFBundleShortVersionString']

    def test_replaces_bundle_and_removes_staging(self):
        result = self.run_helper()
        self.assertEqual(result.returncode, 0, result.stderr.decode())
        self.assertEqual(self.version(), '1.1.0')
        self.assertFalse(self.work.exists())
        self.assertEqual(list(self.target.parent.iterdir()), [self.target])

    def test_restores_original_when_relaunch_fails(self):
        self.launch.write_text('#!/bin/sh\nexit 1\n')
        result = self.run_helper()
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.version(), '1.0.0')
        self.assertEqual(list(self.target.parent.iterdir()), [self.target])

    def test_rejects_corrupt_bundle_without_replacing_original(self):
        with (self.staged / 'Contents/MacOS/Zap').open('ab') as executable:
            executable.write(b'tampered')
        result = self.run_helper()
        self.assertNotEqual(result.returncode, 0)
        self.assertEqual(self.version(), '1.0.0')
        self.assertEqual(list(self.target.parent.iterdir()), [self.target])


if __name__ == '__main__':
    unittest.main()
