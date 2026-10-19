"""Create an Ed25519-signed desktop update feed using OpenSSL (no pip setup)."""
import argparse
import base64
import hashlib
import json
import os
from pathlib import Path
import re
import subprocess
import tempfile


def openssl(*args):
    return subprocess.run(["openssl", *map(str, args)], check=True,
                          stdout=subprocess.PIPE, stderr=subprocess.PIPE).stdout


def public_key(private_key):
    der = openssl("pkey", "-in", private_key, "-pubout", "-outform", "DER")
    prefix = bytes.fromhex("302a300506032b6570032100")
    if not der.startswith(prefix) or len(der) != len(prefix) + 32:
        raise ValueError("Expected an Ed25519 signing key")
    return base64.b64encode(der[len(prefix):]).decode("ascii")


def keygen(args):
    private = Path(args.private_key).expanduser()
    public = Path(args.public_key_file)
    if private.exists() or public.exists():
        raise ValueError("Refusing to replace an existing update signing key")
    private.parent.mkdir(parents=True, exist_ok=True)
    # Create with restrictive permissions before OpenSSL writes private material.
    descriptor = os.open(private, os.O_CREAT | os.O_EXCL | os.O_WRONLY, 0o600)
    os.close(descriptor)
    openssl("genpkey", "-algorithm", "ED25519", "-out", private)
    public.parent.mkdir(parents=True, exist_ok=True)
    public.write_text(public_key(private) + "\n", encoding="ascii")
    print(f"Private key saved outside source control: {private}")
    print(f"Public verification key: {public}")


def manifest(args):
    if not re.fullmatch(r"\d+\.\d+\.\d+\+\d+", args.version):
        raise ValueError("Use a stable version including its build number")
    if not re.fullmatch(r"[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+", args.repository):
        raise ValueError("Invalid release repository")
    expected_tag = "v" + args.version.split("+")[0]
    if args.tag != expected_tag:
        raise ValueError("Release tag does not match the application version")
    expected_key = Path(args.public_key_file).read_text(encoding="ascii").strip()
    if public_key(args.private_key) != expected_key:
        raise ValueError("Signing key does not match the key embedded in the app")
    installer = Path(args.installer)
    platform = getattr(args, 'platform', 'windows-x64')
    extension = {'windows-x64': '.exe', 'macos-universal': '.zip'}.get(platform)
    if extension is None or installer.suffix.lower() != extension:
        raise ValueError('Installer extension does not match the update platform')
    size = installer.stat().st_size
    if not 0 < size <= 1024 * 1024 * 1024:
        raise ValueError("Installer must be between 1 byte and 1 GiB")
    digest = hashlib.sha256()
    with installer.open("rb") as source:
        for chunk in iter(lambda: source.read(1024 * 1024), b""):
            digest.update(chunk)
    notes = Path(args.notes_file).read_text(encoding="utf-8") if args.notes_file else ""
    if len(notes) > 16000:
        raise ValueError("Release notes are too long")
    payload = json.dumps({
        "version": args.version,
        "platform": platform,
        "url": f"https://github.com/{args.repository}/releases/download/"
               f"{args.tag}/{installer.name}",
        "sha256": digest.hexdigest(),
        "size": size,
        "notes": notes,
    }, separators=(",", ":"), ensure_ascii=False).encode("utf-8")
    with tempfile.TemporaryDirectory(prefix="zap-sign-") as directory:
        source = Path(directory) / "payload.json"
        source.write_bytes(payload)
        signature = openssl("pkeyutl", "-sign", "-rawin", "-inkey",
                            args.private_key, "-in", source)
    envelope = {"schema": 1, "payload": base64.b64encode(payload).decode("ascii"),
                "signature": base64.b64encode(signature).decode("ascii")}
    Path(args.output).write_text(json.dumps(envelope) + "\n", encoding="utf-8")
    print(f"Signed update feed: {args.output}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    commands = parser.add_subparsers(dest="command", required=True)
    generate = commands.add_parser("keygen")
    generate.add_argument("--private-key", required=True)
    generate.add_argument("--public-key-file", required=True)
    generate.set_defaults(run=keygen)
    sign = commands.add_parser("manifest")
    for name in ["private-key", "public-key-file", "installer", "version",
                 "repository", "tag", "output"]:
        sign.add_argument("--" + name, required=True)
    sign.add_argument("--notes-file")
    sign.add_argument("--platform", choices=['windows-x64', 'macos-universal'],
                      default='windows-x64')
    sign.set_defaults(run=manifest)
    args = parser.parse_args()
    args.run(args)


if __name__ == "__main__":
    main()
