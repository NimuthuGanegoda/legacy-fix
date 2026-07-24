# Windows XP track

Uses only what ships on XP by default: VBScript (WSH), `Scripting.FileSystemObject`,
`MSXML2.XMLHTTP`, `ADODB.Stream`, and batch. No PowerShell, no installs required.

## Usage

1. Copy this repo (or at least the `windows/xp-legacy/` folder, which needs
   `catalog.dat` alongside it) onto the XP machine.
2. Open a command prompt in `windows\xp-legacy\` and run:

   ```
   cscript //nologo diagnose.vbs
   ```

3. Pick the affected software/driver, then the matching symptom. This writes
   `selected_fix.dat` (a small, git-ignored hand-off file) but does not touch
   the system.
4. Run:

   ```
   fix.bat
   ```

   It re-displays exactly what's about to happen and asks `[y/N]` before any
   download, install, or registry write.

## Driver signing on XP — different from Win7

Windows XP does not have the Vista+/Win7 `bcdedit /set testsigning` mechanism.
Signature enforcement on XP is a **Driver Signing** setting under
*Control Panel → System → Hardware → Driver Signing* (Ignore / Warn / Block).
`fix.bat`'s `reinstall-driver` branch prints XP-specific instructions rather
than reusing the Win7 test-signing steps.

## What it does NOT do

Same guarantees as the [Win7+ track](../powershell/README.md#what-it-does-not-do):
no silent installs, no permanent disabling of driver-signature enforcement,
no distribution of software outside each catalog entry's own vetted
`download_url`.
