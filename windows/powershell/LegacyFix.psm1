# LegacyFix.psm1 — core diagnose/fix functions for Windows 7+ (PowerShell 2.0 compatible).
# Catalog source: ../xp-legacy/catalog.json (shared with the XP track — single JSON built
# from data/software/*.yaml by scripts/build_xp_catalog.py, so both tracks read one file).

$script:CatalogPath = Join-Path $PSScriptRoot "..\xp-legacy\catalog.json"

function Get-JsonSerializer {
    Add-Type -AssemblyName System.Web.Extensions
    New-Object System.Web.Script.Serialization.JavaScriptSerializer
}

function Get-Catalog {
    if (-not (Test-Path $script:CatalogPath)) {
        throw "Catalog not found at $script:CatalogPath — run scripts\build_xp_catalog.py first."
    }
    $json = Get-Content -Path $script:CatalogPath -Raw
    $serializer = Get-JsonSerializer
    $serializer.MaxJsonLength = 50MB
    return $serializer.DeserializeObject($json)
}

function Get-CatalogEntry {
    param([Parameter(Mandatory=$true)][string]$Id)
    $catalog = Get-Catalog
    if (-not $catalog.ContainsKey($Id)) {
        throw "No catalog entry with id '$Id'"
    }
    return $catalog[$Id]
}

function Confirm-Action {
    param([Parameter(Mandatory=$true)][string]$Message)
    Write-Host ""
    Write-Host $Message -ForegroundColor Yellow
    $response = Read-Host "Proceed? [y/N]"
    return ($response -eq "y" -or $response -eq "Y")
}

function Test-Dependency {
    param([Parameter(Mandatory=$true)][string]$DependencyName)
    $uninstallPaths = @(
        "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
        "HKLM:\SOFTWARE\Wow6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*"
    )
    foreach ($path in $uninstallPaths) {
        $hit = Get-ItemProperty -Path $path -ErrorAction SilentlyContinue |
            Where-Object { $_.DisplayName -and $_.DisplayName -like "*$DependencyName*" }
        if ($hit) { return $true }
    }
    return $false
}

function Test-CompatFlags {
    param(
        [Parameter(Mandatory=$true)][string]$ExePath,
        [Parameter(Mandatory=$true)][string]$LayerValue
    )
    $key = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
    $current = (Get-ItemProperty -Path $key -Name $ExePath -ErrorAction SilentlyContinue).$ExePath
    if (-not $current) { return $false }
    foreach ($token in $LayerValue -split "\s+") {
        if ($current -notmatch [regex]::Escape($token)) { return $false }
    }
    return $true
}

function Test-DriverSignature {
    param([Parameter(Mandatory=$true)][string]$DeviceNameLike)
    $drivers = Get-WmiObject Win32_PnPSignedDriver -ErrorAction SilentlyContinue |
        Where-Object { $_.DeviceName -like "*$DeviceNameLike*" }
    if (-not $drivers) { return $null }
    return $drivers | Select-Object DeviceName, DriverVersion, IsSigned
}

function Invoke-InstallDependency {
    param($FixDetail)
    $msg = "Install dependency: $($FixDetail.dependency_name)`nFrom: $($FixDetail.download_url)`nArgs: $($FixDetail.install_args)"
    if (-not (Confirm-Action -Message $msg)) { Write-Host "Skipped."; return }

    $tempFile = Join-Path $env:TEMP ([System.IO.Path]::GetFileName($FixDetail.download_url))
    Write-Host "Downloading..."
    (New-Object System.Net.WebClient).DownloadFile($FixDetail.download_url, $tempFile)
    Write-Host "Running installer..."
    Start-Process -FilePath $tempFile -ArgumentList $FixDetail.install_args -Wait
    Write-Host "Done." -ForegroundColor Green
}

function Invoke-SetCompatFlag {
    param([Parameter(Mandatory=$true)][string]$ExePath, $FixDetail)
    $msg = "Set compatibility flags for:`n  $ExePath`nTo:`n  $($FixDetail.layer_value)"
    if (-not (Confirm-Action -Message $msg)) { Write-Host "Skipped."; return }

    $key = "HKCU:\Software\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
    if (-not (Test-Path $key)) { New-Item -Path $key -Force | Out-Null }
    New-ItemProperty -Path $key -Name $ExePath -Value $FixDetail.layer_value -PropertyType String -Force | Out-Null
    Write-Host "Done." -ForegroundColor Green
}

function Invoke-ReinstallDriver {
    param($FixDetail)
    Write-Host ""
    Write-Host "Driver fix notes:" -ForegroundColor Cyan
    Write-Host $FixDetail.notes
    if ($FixDetail.test_signing_required) {
        Write-Host ""
        Write-Host "This driver needs test-signing enforcement temporarily relaxed:" -ForegroundColor Yellow
        Write-Host "  1. Open an elevated command prompt"
        Write-Host "  2. bcdedit /set testsigning on"
        Write-Host "  3. Reboot"
        Write-Host "  4. Install the driver"
        Write-Host "  5. bcdedit /set testsigning off"
        Write-Host "  6. Reboot again"
        if (-not (Confirm-Action -Message "Confirm you understand this before continuing manually.")) {
            Write-Host "Skipped."; return
        }
    }
    Write-Host "Run the driver installer manually, then re-run diagnose to confirm the fix." -ForegroundColor Cyan
}

function Invoke-RefetchInstaller {
    param($Entry, $FixDetail)
    $msg = "Re-download installer for $($Entry.name) from:`n  $($Entry.download_url)"
    if (-not (Confirm-Action -Message $msg)) { Write-Host "Skipped."; return }

    $tempFile = Join-Path $env:TEMP ([System.IO.Path]::GetFileName($Entry.download_url))
    (New-Object System.Net.WebClient).DownloadFile($Entry.download_url, $tempFile)

    if ($FixDetail.verify_checksum -and $Entry.checksum_sha256) {
        $hash = (Get-FileHash -Path $tempFile -Algorithm SHA256).Hash.ToLower()
        if ($hash -ne $Entry.checksum_sha256.ToLower()) {
            Write-Host "Checksum mismatch! Expected $($Entry.checksum_sha256), got $hash" -ForegroundColor Red
            return
        }
        Write-Host "Checksum verified." -ForegroundColor Green
    }
    Write-Host "Downloaded to $tempFile" -ForegroundColor Green
}

function Invoke-UseAlternative {
    param($FixDetail)
    $alt = Get-CatalogEntry -Id $FixDetail.alternative_id
    Write-Host ""
    Write-Host "Suggested alternative: $($alt.name)" -ForegroundColor Cyan
    Write-Host "  $($alt.description)"
    Write-Host "  Homepage: $($alt.homepage_url)"
}

function Invoke-Fix {
    param(
        [Parameter(Mandatory=$true)]$Entry,
        [Parameter(Mandatory=$true)]$Issue,
        [string]$ExePath
    )
    switch ($Issue.fix_type) {
        "install-dependency" { Invoke-InstallDependency -FixDetail $Issue.fix_detail }
        "set-compat-flag" {
            if (-not $ExePath) { $ExePath = Read-Host "Full path to the executable to apply the compat flag to" }
            Invoke-SetCompatFlag -ExePath $ExePath -FixDetail $Issue.fix_detail
        }
        "reinstall-driver" { Invoke-ReinstallDriver -FixDetail $Issue.fix_detail }
        "refetch-installer" { Invoke-RefetchInstaller -Entry $Entry -FixDetail $Issue.fix_detail }
        "use-alternative" { Invoke-UseAlternative -FixDetail $Issue.fix_detail }
        default { throw "Unknown fix_type: $($Issue.fix_type)" }
    }
}

Export-ModuleMember -Function Get-Catalog, Get-CatalogEntry, Confirm-Action, Test-Dependency, Test-CompatFlags, Test-DriverSignature, Invoke-Fix
