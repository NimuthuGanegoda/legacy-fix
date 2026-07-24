# Run-Diagnose.ps1 — interactive entry point for the Win7+ track.
# Usage: powershell -ExecutionPolicy Bypass -File Run-Diagnose.ps1

Import-Module (Join-Path $PSScriptRoot "LegacyFix.psm1") -Force

$catalog = Get-Catalog
$ids = @($catalog.Keys | Sort-Object)

Write-Host "legacy-fix — installed software/driver diagnose" -ForegroundColor Cyan
Write-Host ""
for ($i = 0; $i -lt $ids.Count; $i++) {
    $entry = $catalog[$ids[$i]]
    Write-Host ("[{0}] {1} ({2})" -f $i, $entry.name, $entry.category)
}

$choice = Read-Host "`nPick a number"
$selectedId = $ids[[int]$choice]
$entry = $catalog[$selectedId]

$issues = @($entry.known_issues)
if ($issues.Count -eq 0) {
    Write-Host "No known issues recorded for $($entry.name)." -ForegroundColor Yellow
    return
}

Write-Host "`nKnown issues for $($entry.name):" -ForegroundColor Cyan
for ($i = 0; $i -lt $issues.Count; $i++) {
    Write-Host ("[{0}] {1}" -f $i, $issues[$i].symptom)
}

$issueChoice = Read-Host "`nWhich symptom matches? (number)"
$issue = $issues[[int]$issueChoice]

Write-Host "`nProposed fix type: $($issue.fix_type)" -ForegroundColor Cyan
Invoke-Fix -Entry $entry -Issue $issue
