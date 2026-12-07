# join-and-verify.ps1
# Rejoins FIRMWARE_SIAP_FLASH_SEA-272_oemK4.zip.001/.002/.003, checks every
# SHA-256 hash, then extracts the flash-ready folder and verifies each file.
#
# Usage: put this script, SHA256SUMS-release.txt and all .zip.00x parts in one
# folder, then right-click the script > "Run with PowerShell", or run:
#   powershell -ExecutionPolicy Bypass -File .\join-and-verify.ps1

$ErrorActionPreference = 'Stop'
$here = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $here
$name = 'FIRMWARE_SIAP_FLASH_SEA-272_oemK4'
$zip  = Join-Path $here "$name.zip"

function Read-Sums($path) {
    $map = @{}
    foreach ($line in Get-Content $path) {
        if ($line -match '^([0-9a-f]{64})\s+\*?(.+)$') { $map[$Matches[2].Trim()] = $Matches[1] }
    }
    return $map
}

function Test-Hash($file, $expected) {
    $actual = (Get-FileHash -Algorithm SHA256 -LiteralPath $file).Hash.ToLower()
    if ($actual -ne $expected) { throw "HASH MISMATCH: $file`n  expected $expected`n  actual   $actual" }
}

$sumsFile = Join-Path $here 'SHA256SUMS-release.txt'
if (-not (Test-Path $sumsFile)) { throw "SHA256SUMS-release.txt not found next to this script." }
$sums = Read-Sums $sumsFile

$parts = Get-ChildItem -LiteralPath $here -Filter "$name.zip.0*" | Sort-Object Name
if ($parts.Count -eq 0) { throw "No $name.zip.0xx parts found in $here" }
$expectedParts = @($sums.Keys | Where-Object { $_ -like "$name.zip.0*" }).Count
if ($parts.Count -ne $expectedParts) { throw "Found $($parts.Count) parts, expected $expectedParts. Download all parts." }

Write-Host "[1/4] Checking $($parts.Count) downloaded parts..."
foreach ($p in $parts) { Test-Hash $p.FullName $sums[$p.Name]; Write-Host "      OK  $($p.Name)" }

Write-Host "[2/4] Joining parts into $name.zip ..."
$out = [System.IO.File]::Create($zip)
try {
    foreach ($p in $parts) {
        $in = [System.IO.File]::OpenRead($p.FullName)
        try { $in.CopyTo($out, 8MB) } finally { $in.Dispose() }
    }
} finally { $out.Dispose() }
Test-Hash $zip $sums["$name.zip"]
Write-Host "      OK  $name.zip"

Write-Host "[3/4] Extracting..."
$dest = Join-Path $here $name
if (Test-Path $dest) { throw "Folder $dest already exists. Remove or rename it first." }
Add-Type -AssemblyName System.IO.Compression.FileSystem
[System.IO.Compression.ZipFile]::ExtractToDirectory($zip, $here)

Write-Host "[4/4] Verifying extracted firmware files..."
$inner = Read-Sums (Join-Path $dest 'SHA256SUMS.txt')
$n = 0
foreach ($rel in $inner.Keys) {
    Test-Hash (Join-Path $dest ($rel -replace '/', '\')) $inner[$rel]
    $n++
}
Write-Host "      OK  $n files match SHA256SUMS.txt"

Remove-Item -LiteralPath $zip
Write-Host ""
Write-Host "Done. Flash-ready folder: $dest"
Write-Host "You can delete the .zip.00x parts now. Read README.md before flashing."
