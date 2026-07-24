#!/usr/bin/env python3
"""Flatten data/software/*.yaml into two generated files under windows/xp-legacy/:

- catalog.json — used by the Win7+ PowerShell track (parsed via
  System.Web.Script.Serialization.JavaScriptSerializer, no eval involved).
- catalog.dat  — used by the XP track's diagnose.vbs. Plain XP has no safe
  JSON parser without resorting to eval() tricks (MSScriptControl), so XP
  gets a simple line-based key=value format instead — trivial and safe to
  parse with plain VBScript string splitting.

Run this any time data/software/*.yaml changes (same as build_readme.py for
the README table).
"""
import json
import sys

from _catalog import REPO_ROOT, load_entries

JSON_OUTPUT_PATH = REPO_ROOT / "windows" / "xp-legacy" / "catalog.json"
DAT_OUTPUT_PATH = REPO_ROOT / "windows" / "xp-legacy" / "catalog.dat"


def flatten(value):
    """Collapse a value to a single line — .dat is a line-based format, so
    multi-line YAML block scalars (e.g. driver fix notes) must not introduce
    stray lines the VBScript line parser would misread as bogus keys."""
    return " ".join(str(value).split())


def render_dat(entries):
    lines = []
    for _, data in entries:
        lines.append("[ENTRY]")
        for key in ("id", "name", "category", "homepage_url", "download_url"):
            lines.append(f"{key}={flatten(data[key])}")
        for issue in data.get("known_issues", []):
            lines.append("[ISSUE]")
            lines.append(f"symptom={flatten(issue['symptom'])}")
            lines.append(f"fix_type={flatten(issue['fix_type'])}")
            for key, value in issue["fix_detail"].items():
                lines.append(f"{key}={flatten(value)}")
        lines.append("[/ENTRY]")
    return "\n".join(lines) + "\n"


def main():
    check_only = "--check" in sys.argv
    entries = load_entries()

    catalog = {data["id"]: data for _, data in entries}
    new_json = json.dumps(catalog, indent=2, sort_keys=True) + "\n"
    new_dat = render_dat(entries)

    if check_only:
        old_json = JSON_OUTPUT_PATH.read_text(encoding="utf-8") if JSON_OUTPUT_PATH.exists() else ""
        old_dat = DAT_OUTPUT_PATH.read_text(encoding="utf-8") if DAT_OUTPUT_PATH.exists() else ""
        failed = False
        if old_json != new_json:
            print("FAILED — windows/xp-legacy/catalog.json is out of date.", file=sys.stderr)
            failed = True
        if old_dat != new_dat:
            print("FAILED — windows/xp-legacy/catalog.dat is out of date.", file=sys.stderr)
            failed = True
        if failed:
            print("Run scripts/build_xp_catalog.py.", file=sys.stderr)
            sys.exit(1)
        print("OK — catalog.json and catalog.dat are up to date.")
        return

    JSON_OUTPUT_PATH.write_text(new_json, encoding="utf-8")
    DAT_OUTPUT_PATH.write_text(new_dat, encoding="utf-8")
    print(f"OK — catalog.json and catalog.dat regenerated with {len(catalog)} entries.")


if __name__ == "__main__":
    main()
