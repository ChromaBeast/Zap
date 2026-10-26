#!/usr/bin/env python3
"""Detect available GitHub Actions runners (self-hosted vs cloud fallback)."""
import json
import os
import platform
import urllib.request


def main():
    preference = os.environ.get("PREFERENCE", "auto").strip().lower()
    token = os.environ.get("GH_TOKEN") or os.environ.get("GITHUB_TOKEN") or ""
    repo = os.environ.get("GITHUB_REPOSITORY", "ChromaBeast/Zap")
    current_os = platform.system().lower()

    # Host fallback if running on self-hosted
    has_mac = (current_os == "darwin")
    has_win = (current_os == "windows")

    if preference == "github-hosted":
        has_mac = False
        has_win = False
    elif preference == "self-hosted":
        has_mac = True
        has_win = True
    elif token:
        try:
            req = urllib.request.Request(
                f"https://api.github.com/repos/{repo}/actions/runners",
                headers={
                    "Authorization": f"Bearer {token}",
                    "Accept": "application/vnd.github+json",
                    "X-GitHub-Api-Version": "2022-11-28",
                },
            )
            with urllib.request.urlopen(req, timeout=10) as resp:
                data = json.load(resp)
            runners = data.get("runners", [])
            has_mac = any(
                r.get("status") == "online"
                and (
                    "macos" in (r.get("os") or "").lower()
                    or any("macos" in l.get("name", "").lower() for l in r.get("labels", []))
                )
                for r in runners
            )
            has_win = any(
                r.get("status") == "online"
                and (
                    "windows" in (r.get("os") or "").lower()
                    or any("windows" in l.get("name", "").lower() for l in r.get("labels", []))
                )
                for r in runners
            )
        except Exception as e:
            print(f"Warning: GitHub API runner query failed ({e}); falling back to host status.")

    macos_runner = '["self-hosted", "macOS"]' if has_mac else '["macos-latest"]'
    windows_runner = '["self-hosted", "Windows"]' if has_win else '["windows-latest"]'
    android_runner = '["self-hosted", "macOS"]' if has_mac else '["ubuntu-latest"]'

    outputs = {
        "macos_runner": macos_runner,
        "windows_runner": windows_runner,
        "android_runner": android_runner,
        "has_windows": "true" if has_win else "false",
        "has_macos": "true" if has_mac else "false",
    }

    github_output = os.environ.get("GITHUB_OUTPUT")
    if github_output:
        with open(github_output, "a", encoding="utf-8") as f:
            for key, val in outputs.items():
                f.write(f"{key}={val}\n")

    print("Runner Detection Summary:")
    for k, v in outputs.items():
        print(f"  {k}: {v}")


if __name__ == "__main__":
    main()
