"""Verify the exact signed artifacts produced by the Windows release job."""
import base64
import hashlib
import importlib.util
import json
from pathlib import Path
import tempfile
from types import SimpleNamespace
import unittest

SPEC = importlib.util.spec_from_file_location(
    "windows_release", Path(__file__).parents[2] / "scripts/windows_release.py")
release = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(release)


class WindowsReleaseTest(unittest.TestCase):
    def setUp(self):
        self.temp = tempfile.TemporaryDirectory()
        self.addCleanup(self.temp.cleanup)
        root = Path(self.temp.name)
        self.private = root / "private.pem"
        self.public = root / "public.txt"
        release.keygen(SimpleNamespace(private_key=str(self.private),
                                       public_key_file=str(self.public)))
        self.installer = root / "Zap-windows-x64-Setup.exe"
        self.installer.write_bytes(b"test installer bytes")
        self.args = SimpleNamespace(private_key=str(self.private),
            public_key_file=str(self.public), installer=str(self.installer),
            version="1.2.0+3", repository="ChromaBeast/Zap-releases",
            tag="v1.2.0", output=str(root / "windows-update.json"), notes_file=None)

    def test_feed_signature_and_installer_digest(self):
        release.manifest(self.args)
        envelope = json.loads(Path(self.args.output).read_text())
        payload = base64.b64decode(envelope["payload"])
        data = json.loads(payload)
        self.assertEqual(data["sha256"], hashlib.sha256(self.installer.read_bytes()).hexdigest())
        self.assertEqual(data["version"], "1.2.0+3")
        root = self.installer.parent
        public_der = root / "public.der"
        public_der.write_bytes(bytes.fromhex("302a300506032b6570032100") +
                               base64.b64decode(self.public.read_text()))
        source, signature = root / "payload", root / "signature"
        source.write_bytes(payload)
        signature.write_bytes(base64.b64decode(envelope["signature"]))
        release.openssl("pkeyutl", "-verify", "-rawin", "-pubin", "-keyform", "DER",
                        "-inkey", public_der, "-sigfile", signature, "-in", source)

    def test_mac_archive_has_separate_platform_and_url(self):
        self.args.platform = "macos-universal"
        archive = self.installer.with_name("Zap-macos-universal.zip")
        archive.write_bytes(b"zip test")
        self.args.installer = str(archive)
        release.manifest(self.args)
        envelope = json.loads(Path(self.args.output).read_text())
        data = json.loads(base64.b64decode(envelope["payload"]))
        self.assertEqual(data["platform"], "macos-universal")
        self.assertTrue(data["url"].endswith("/Zap-macos-universal.zip"))

    def test_mac_rejects_exe(self):
        self.args.platform = "macos-universal"
        with self.assertRaises(ValueError):
            release.manifest(self.args)

    def test_tag_mismatch_is_rejected(self):
        self.args.tag = "v9.9.9"
        with self.assertRaises(ValueError):
            release.manifest(self.args)

    def test_different_signing_key_is_rejected(self):
        self.public.write_text(base64.b64encode(bytes(32)).decode())
        with self.assertRaises(ValueError):
            release.manifest(self.args)

    def test_keygen_refuses_to_replace_a_live_key(self):
        with self.assertRaises(ValueError):
            release.keygen(SimpleNamespace(private_key=str(self.private),
                                           public_key_file=str(self.public)))


if __name__ == "__main__":
    unittest.main()
