"""Shared catalog-loading helpers used by validate.py, build_readme.py, check_links.py, build_xp_catalog.py."""
import pathlib
import sys

import yaml

REPO_ROOT = pathlib.Path(__file__).resolve().parent.parent
DATA_DIR = REPO_ROOT / "data" / "software"
SCHEMA_PATH = REPO_ROOT / "schema" / "entry.schema.json"


def load_entries():
    entries = []
    for path in sorted(DATA_DIR.glob("*.yaml")):
        with path.open(encoding="utf-8") as f:
            data = yaml.safe_load(f)
        if data is None:
            print(f"error: {path} is empty", file=sys.stderr)
            sys.exit(1)
        expected_id = path.stem
        if data.get("id") != expected_id:
            print(
                f"error: {path} has id '{data.get('id')}', expected '{expected_id}' to match filename",
                file=sys.stderr,
            )
            sys.exit(1)
        entries.append((path, data))
    return entries
