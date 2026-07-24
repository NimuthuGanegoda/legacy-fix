# Windows 7+ track

Requires PowerShell 2.0+ (built into Windows 7) and .NET Framework 3.5 SP1
(for JSON parsing via `System.Web.Extensions`, also present by default on
Windows 7). No extra installs needed.

## Usage

1. Clone or download this repo onto the machine with the problem.
2. Run `scripts/build_xp_catalog.py` once (on any machine with Python) to
   generate `windows/xp-legacy/catalog.json` from the latest `data/software/*.yaml`
   — or just use the copy already committed to the repo.
3. On the Windows 7 machine, open PowerShell and run:

   ```powershell
   cd path\to\legacy-fix\windows\powershell
   powershell -ExecutionPolicy Bypass -File Run-Diagnose.ps1
   ```

4. Pick the affected software/driver, then the matching symptom. Every
   registry write, download, and install is shown to you and asks for
   confirmation before it happens — nothing runs silently.

## What it does NOT do

- Never installs anything without an explicit y/N confirmation for that
  specific action.
- Never permanently disables Windows driver-signature enforcement — the
  test-signing workaround (for `reinstall-driver` fixes) is shown as manual
  steps you run yourself, including turning enforcement back on afterward.
- Never downloads or distributes the target software itself unless the
  catalog entry's own `download_url` (a vetted, legal source — see
  `legal_basis` in each entry) is used for `refetch-installer`.
