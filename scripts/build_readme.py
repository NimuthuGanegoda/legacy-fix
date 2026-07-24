#!/usr/bin/env python3
"""Regenerate the catalog table in README.md from data/software/*.yaml.

Run with --check to verify README.md is up to date without writing (used in CI
to fail a PR that edited catalog data but didn't regenerate the README).
"""
import sys

from _catalog import REPO_ROOT, load_entries

START = "<!-- CATALOG:START -->"
END = "<!-- CATALOG:END -->"


def render_table(entries):
    lines = [
        "| Name | Category | OS | Legal basis | Homepage |",
        "|---|---|---|---|---|",
    ]
    for _, data in sorted(entries, key=lambda pair: pair[1]["name"].lower()):
        os_list = ", ".join(data["os_support"])
        lines.append(
            f"| {data['name']} | {data['category']} | {os_list} | {data['legal_basis']} | [link]({data['homepage_url']}) |"
        )
    return "\n".join(lines)


def main():
    check_only = "--check" in sys.argv
    readme_path = REPO_ROOT / "README.md"
    text = readme_path.read_text(encoding="utf-8")

    if START not in text or END not in text:
        print(f"error: README.md missing {START}/{END} markers", file=sys.stderr)
        sys.exit(1)

    entries = load_entries()
    table = render_table(entries)

    before, rest = text.split(START, 1)
    _, after = rest.split(END, 1)
    new_text = f"{before}{START}\n{table}\n{END}{after}"

    if check_only:
        if new_text != text:
            print("FAILED — README.md catalog table is out of date. Run scripts/build_readme.py.", file=sys.stderr)
            sys.exit(1)
        print("OK — README.md catalog table is up to date.")
        return

    readme_path.write_text(new_text, encoding="utf-8")
    print(f"OK — README.md regenerated with {len(entries)} entries.")


if __name__ == "__main__":
    main()
