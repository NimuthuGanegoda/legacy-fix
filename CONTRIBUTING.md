# Contributing

## Adding a catalog entry

1. Create `data/software/<id>.yaml` (`<id>` = lowercase, hyphenated, matches
   the file name — see `schema/entry.schema.json` for the full field list).
2. Required fields: `id`, `name`, `publisher`, `description`, `category`
   (`software` or `driver`), `os_support`, `legal_basis`, `homepage_url`,
   `download_url`, `license_note`, `last_verified`.
3. `legal_basis` must be one of:
   - `official-legacy-page` — vendor's own site still links the old build
   - `freeware` — genuinely free to redistribute/use, stated by the publisher
   - `open-source` — OSI-approved license
   - `internet-archive` — hosted on archive.org under their terms
   - `vendor-discontinued-free-release` — vendor discontinued it but
     published it free (e.g. legacy driver pages)
4. `license_note` must explain **why** the `legal_basis` applies to this
   specific `download_url` — not just restate the enum value. Reviewers check
   this against the actual link before merging.
5. Optionally add `known_issues` — see existing entries in `data/software/`
   for the shape of each `fix_type` (`install-dependency`, `set-compat-flag`,
   `reinstall-driver`, `refetch-installer`, `use-alternative`).
6. Run before opening a PR:

   ```
   pip install -r requirements.txt
   python scripts/validate.py
   python scripts/build_readme.py
   python scripts/build_xp_catalog.py
   ```

   Commit the regenerated `README.md`, `windows/xp-legacy/catalog.json`, and
   `windows/xp-legacy/catalog.dat` along with your entry — CI fails the PR if
   they're out of date.

## What won't be merged

- Entries whose `download_url` points at a scene-repack/cracked-installer
  site (DODI, FitGirl, etc.) or any site republishing copyrighted software
  without a documented legal basis.
- `license_note` that just restates the schema enum without pointing to
  actual evidence (an official page, license text, archive.org terms).
- `known_issues` fixes that disable security features permanently rather
  than walking through the documented, reversible workaround.
