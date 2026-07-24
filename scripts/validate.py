#!/usr/bin/env python3
"""Schema-validate every entry in data/software/*.yaml, plus cross-entry checks
(id/filename match is done in _catalog.load_entries; here: alternative_id refs exist)."""
import sys

import jsonschema

from _catalog import DATA_DIR, SCHEMA_PATH, load_entries


def main():
    import json

    with SCHEMA_PATH.open(encoding="utf-8") as f:
        schema = json.load(f)

    entries = load_entries()
    ids = {data["id"] for _, data in entries}
    errors = []

    validator = jsonschema.Draft7Validator(schema)
    for path, data in entries:
        for err in validator.iter_errors(data):
            errors.append(f"{path.relative_to(DATA_DIR.parent.parent)}: {err.message} (at {'/'.join(str(p) for p in err.path)})")

        for issue in data.get("known_issues", []):
            if issue["fix_type"] == "use-alternative":
                alt_id = issue["fix_detail"]["alternative_id"]
                if alt_id not in ids:
                    errors.append(
                        f"{path.relative_to(DATA_DIR.parent.parent)}: alternative_id '{alt_id}' does not match any entry id"
                    )

    if errors:
        print(f"FAILED — {len(errors)} error(s):", file=sys.stderr)
        for e in errors:
            print(f"  - {e}", file=sys.stderr)
        sys.exit(1)

    print(f"OK — {len(entries)} entries validated.")


if __name__ == "__main__":
    main()
