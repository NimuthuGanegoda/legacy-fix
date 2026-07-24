#!/usr/bin/env python3
"""Weekly link-health check (invoked by .github/workflows/link-check.yml).

Checks homepage_url and download_url for every entry, plus any
install-dependency download_url inside known_issues. Never edits catalog
files — just prints a report; the workflow turns a non-empty report into a
tracking GitHub Issue for a human to review and fix.
"""
import sys

import requests

from _catalog import load_entries

TIMEOUT = 15
HEADERS = {"User-Agent": "legacy-fix-link-check/1.0 (+https://github.com/)"}


def check_url(url):
    try:
        resp = requests.head(url, timeout=TIMEOUT, allow_redirects=True, headers=HEADERS)
        if resp.status_code >= 400 or resp.status_code == 405:
            resp = requests.get(url, timeout=TIMEOUT, allow_redirects=True, headers=HEADERS, stream=True)
        if resp.status_code >= 400:
            return False, f"HTTP {resp.status_code}"
        return True, "OK"
    except requests.RequestException as e:
        return False, str(e)


def main():
    entries = load_entries()
    dead = []

    for path, data in entries:
        for field in ("homepage_url", "download_url"):
            url = data[field]
            ok, detail = check_url(url)
            if not ok:
                dead.append(f"{data['id']} — {field}: {url} ({detail})")

        for issue in data.get("known_issues", []):
            fd = issue.get("fix_detail", {})
            url = fd.get("download_url")
            if url:
                ok, detail = check_url(url)
                if not ok:
                    dead.append(f"{data['id']} — known_issue dependency: {url} ({detail})")

    if dead:
        print("DEAD LINKS FOUND:")
        for line in dead:
            print(f"- {line}")
        sys.exit(1)

    print(f"OK — all links healthy across {len(entries)} entries.")


if __name__ == "__main__":
    main()
