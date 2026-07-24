# legacy-fix

A curated catalog of legitimate, no-longer-supported Windows XP/7-era
software and drivers, plus scripts that diagnose common problems on the old
machine itself and propose a fix — installing a missing dependency, setting a
compatibility flag, walking through a driver-signing workaround, re-fetching
a broken installer, or suggesting an actively maintained alternative.

**This repo hosts no pirated or cracked software.** Every catalog entry links
to a legally defensible source — the vendor's own legacy download page,
a freeware/open-source release, Internet Archive, or a vendor's discontinued
free-release page — and states that basis in a `legal_basis` field. See
[CONTRIBUTING.md](CONTRIBUTING.md) for the entry format.

Every script action **asks for confirmation before installing or changing
anything**. Nothing runs silently.

## Which track do I use?

- **Windows 7 or later**: [`windows/powershell/`](windows/powershell/README.md)
- **Windows XP**: [`windows/xp-legacy/`](windows/xp-legacy/README.md) (no PowerShell needed)

## Catalog

<!-- CATALOG:START -->
| Name | Category | OS | Legal basis | Homepage |
|---|---|---|---|---|
| 7-Zip 4.65 | software | winxp, win7 | open-source | [link](https://www.7-zip.org/) |
| Realtek High Definition Audio Driver (legacy XP/Win7 build) | driver | winxp, win7 | vendor-discontinued-free-release | [link](https://www.realtek.com/en/component/zoo/category/pc-audio-codecs-high-definition-audio-codecs-software) |
| VLC Media Player 2.2.8 | software | winxp, win7 | open-source | [link](https://www.videolan.org/vlc/) |
<!-- CATALOG:END -->

Regenerate this table after editing `data/software/*.yaml`:

```
pip install -r requirements.txt
python scripts/build_readme.py
python scripts/build_xp_catalog.py
```

## Repo layout

```
data/software/*.yaml       catalog entries (source of truth)
schema/entry.schema.json   JSON Schema for entries
scripts/                   validation, README/catalog generation, link checking
windows/powershell/        Win7+ diagnose/fix track
windows/xp-legacy/         XP diagnose/fix track
.github/workflows/         PR validation + weekly link-health check
```

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) — every new entry needs a stated
`legal_basis` and `license_note`, reviewed on every PR.
