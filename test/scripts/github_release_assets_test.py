import io
import json
import sys
import tempfile
import unittest
import urllib.error
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts"))
import github_release_assets as gra  # noqa: E402


class _Response(io.BytesIO):
    def __enter__(self):
        return self

    def __exit__(self, *exc):
        return False


class FakeGitHub:
    """Records requests and answers like the releases API."""

    def __init__(self, existing=None, fail_uploads=0):
        self.calls = []
        self.existing = existing or []
        self.fail_uploads = fail_uploads

    def __call__(self, req, timeout=None):
        self.calls.append((req.get_method(), req.full_url, req.data))
        if req.get_method() == "GET":
            return _Response(json.dumps(self.existing).encode())
        if req.get_method() == "DELETE":
            return _Response(b"")
        if self.fail_uploads:
            self.fail_uploads -= 1
            raise urllib.error.HTTPError(req.full_url, 502, "Bad Gateway", {},
                                         io.BytesIO(b"busy"))
        name = req.full_url.split("name=")[1]
        return _Response(json.dumps({"name": name}).encode())


class UploadTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.addCleanup(self.dir.cleanup)
        self.file = Path(self.dir.name) / "Zap-windows-x64-Setup.exe"
        self.file.write_bytes(b"installer")
        sleep = mock.patch.object(gra.time, "sleep")
        sleep.start()
        self.addCleanup(sleep.stop)

    def test_uploads_to_the_release_with_the_file_name(self):
        fake = FakeGitHub()
        names = gra.upload("o/r", "7", [self.file], "t", opener=fake)
        self.assertEqual(names, ["Zap-windows-x64-Setup.exe"])
        method, url, data = fake.calls[-1]
        self.assertEqual(method, "POST")
        self.assertTrue(url.startswith(
            "https://uploads.github.com/repos/o/r/releases/7/assets?"))
        self.assertIn("name=Zap-windows-x64-Setup.exe", url)
        self.assertEqual(data, b"installer")

    def test_replaces_a_same_named_asset_from_a_rerun(self):
        fake = FakeGitHub(existing=[{"name": "Zap-windows-x64-Setup.exe", "id": 42}])
        gra.upload("o/r", "7", [self.file], "t", opener=fake)
        methods = [(m, u) for m, u, _ in fake.calls]
        self.assertIn(("DELETE",
                       "https://api.github.com/repos/o/r/releases/assets/42"),
                      methods)
        self.assertEqual(methods[-1][0], "POST")

    def test_retries_transient_server_errors(self):
        fake = FakeGitHub(fail_uploads=2)
        gra.upload("o/r", "7", [self.file], "t", opener=fake)
        self.assertEqual([m for m, _, _ in fake.calls].count("POST"), 3)

    def test_gives_up_after_repeated_failures(self):
        fake = FakeGitHub(fail_uploads=5)
        with self.assertRaises(RuntimeError):
            gra.upload("o/r", "7", [self.file], "t", opener=fake)

    def test_refuses_missing_files_before_touching_the_release(self):
        fake = FakeGitHub()
        with self.assertRaises(FileNotFoundError):
            gra.upload("o/r", "7", [Path(self.dir.name) / "nope.exe"], "t",
                       opener=fake)
        self.assertEqual(fake.calls, [])

    def test_main_requires_a_token(self):
        with mock.patch.dict(gra.os.environ, {"GH_TOKEN": ""}):
            self.assertEqual(
                gra.main(["upload", "--repository", "o/r", "--release-id", "1",
                          str(self.file)]), 1)


if __name__ == "__main__":
    unittest.main()
