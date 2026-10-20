"""Guard the macOS SDK adapter against silent upstream changes or partial patches."""
import hashlib
import importlib.util
from pathlib import Path
import tempfile
import unittest

SPEC = importlib.util.spec_from_file_location(
    'macos_keychain_compat', Path(__file__).parents[2] / 'scripts/macos_keychain_compat.py')
compat = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(compat)


class MacKeychainCompatTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        self.path = Path(self.temp.name) / 'Storage.swift'
        self.source = 'prefix\n' + compat.AUTH_ORIGINAL + '\nsuffix\n'
        self.path.write_bytes(self.source.encode('utf-8'))
        self.digest = hashlib.sha256(self.source.encode()).hexdigest()

    def patch(self):
        compat.checked_patch(self.path, self.digest, compat.AUTH_ORIGINAL,
                             compat.AUTH_REPLACEMENT, 1)

    def test_patch_is_idempotent_and_keeps_other_platforms_protected(self):
        self.patch()
        first = self.path.read_bytes()
        self.patch()
        self.assertEqual(self.path.read_bytes(), first)
        self.assertIn('#if os(macOS)', first.decode())
        self.assertIn('#else\n' + compat.AUTH_ORIGINAL, first.decode())

    def test_changed_sdk_is_rejected_without_writing(self):
        self.path.write_bytes((self.source + 'upstream edit').encode('utf-8'))
        before = self.path.read_bytes()
        with self.assertRaises(ValueError):
            self.patch()
        self.assertEqual(self.path.read_bytes(), before)

    def test_partial_or_modified_patch_is_rejected(self):
        self.patch()
        self.path.write_bytes(self.path.read_bytes().replace(b'#else', b'#elseif os(iOS)'))
        with self.assertRaises(ValueError):
            self.patch()

    def test_line_ending_changes_are_rejected_without_writing(self):
        self.path.write_bytes(self.source.replace('\n', '\r\n').encode('utf-8'))
        before = self.path.read_bytes()
        with self.assertRaises(ValueError):
            self.patch()
        self.assertEqual(self.path.read_bytes(), before)

    def test_wrong_number_of_call_sites_is_rejected(self):
        with self.assertRaises(ValueError):
            compat.checked_patch(self.path, self.digest, compat.AUTH_ORIGINAL,
                                 compat.AUTH_REPLACEMENT, 2)


if __name__ == '__main__':
    unittest.main()
