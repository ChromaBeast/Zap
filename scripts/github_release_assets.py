"""Upload files to a GitHub release (draft or published) without the gh CLI.

Desktop build jobs use this to put their installers and update feeds straight
onto the draft release, instead of staging them as workflow artifacts (which
count against the account's shared Actions storage quota).

Standard library only, so it runs on the Windows and macOS runners as-is.
Reads the token from GH_TOKEN.

    python scripts/github_release_assets.py upload \
        --repository OWNER/REPO --release-id 123 FILE [FILE ...]
"""
import argparse
import json
import os
from pathlib import Path
import sys
import time
import urllib.error
import urllib.parse
import urllib.request

API = "https://api.github.com"
UPLOADS = "https://uploads.github.com"
RETRIES = 3


def _request(method, url, token, data=None, content_type=None, opener=None):
    headers = {
        "Accept": "application/vnd.github+json",
        "Authorization": f"Bearer {token}",
        "X-GitHub-Api-Version": "2022-11-28",
        "User-Agent": "zap-release-upload",
    }
    if content_type:
        headers["Content-Type"] = content_type
    req = urllib.request.Request(url, data=data, method=method, headers=headers)
    open_url = opener or urllib.request.urlopen
    for attempt in range(1, RETRIES + 1):
        try:
            with open_url(req, timeout=600) as resp:
                body = resp.read()
                return json.loads(body) if body else None
        except urllib.error.HTTPError as error:
            # 5xx is transient on uploads.github.com; anything else is final.
            if error.code < 500 or attempt == RETRIES:
                detail = error.read().decode("utf-8", "replace")[:500]
                error.close()
                raise RuntimeError(f"{method} {url} failed: {error.code} {detail}")
            error.close()
        except urllib.error.URLError:
            if attempt == RETRIES:
                raise
        time.sleep(2 * attempt)
    raise AssertionError("unreachable")


def existing_assets(repository, release_id, token, opener=None):
    """Name -> asset id for every asset already on the release."""
    assets, page = {}, 1
    while True:
        url = (f"{API}/repos/{repository}/releases/{release_id}/assets"
               f"?per_page=100&page={page}")
        batch = _request("GET", url, token, opener=opener) or []
        for asset in batch:
            assets[asset["name"]] = asset["id"]
        if len(batch) < 100:
            return assets
        page += 1


def upload(repository, release_id, files, token, opener=None):
    """Uploads each file, replacing any same-named asset (a re-run)."""
    paths = [Path(f) for f in files]
    missing = [str(p) for p in paths if not p.is_file()]
    if missing:
        raise FileNotFoundError(f"Not found: {', '.join(missing)}")
    current = existing_assets(repository, release_id, token, opener)
    uploaded = []
    for path in paths:
        if path.name in current:
            _request("DELETE",
                     f"{API}/repos/{repository}/releases/assets/{current[path.name]}",
                     token, opener=opener)
        query = urllib.parse.urlencode({"name": path.name})
        asset = _request(
            "POST",
            f"{UPLOADS}/repos/{repository}/releases/{release_id}/assets?{query}",
            token, data=path.read_bytes(),
            content_type="application/octet-stream", opener=opener)
        uploaded.append(asset["name"])
        print(f"Uploaded {asset['name']} ({path.stat().st_size} bytes)")
    return uploaded


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    sub = parser.add_subparsers(dest="command", required=True)
    up = sub.add_parser("upload", help="Upload files to a release")
    up.add_argument("--repository", required=True)
    up.add_argument("--release-id", required=True)
    up.add_argument("files", nargs="+")
    args = parser.parse_args(argv)
    token = os.environ.get("GH_TOKEN", "")
    if not token:
        print("GH_TOKEN is required.", file=sys.stderr)
        return 1
    upload(args.repository, args.release_id, args.files, token)
    return 0


if __name__ == "__main__":
    sys.exit(main())
